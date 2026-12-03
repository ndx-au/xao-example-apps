<?php

declare(strict_types=1);

namespace XaoSite;

use Xao\Cache\PageCache;
use Xao\DomDoc;
use Xao\Http\Response;
use Xao\Xslt\Transformer;

final class SiteApp
{
    public function handle(string $method, string $uri, array $query = []): Response
    {
        if ($method !== 'GET' && $method !== 'HEAD') {
            return new Response(405, 'text/plain', "Method not allowed\n", ['Allow' => 'GET, HEAD']);
        }
        $path = rawurldecode(explode('?', $uri, 2)[0]);
        if (str_contains($path, "\0") || str_contains($path, '\\') || in_array('..', explode('/', $path), true)) {
            return new Response(403, 'text/plain', "Forbidden\n");
        }
        if ($path !== '/' && $path !== '/xml/example') {
            return new Response(404, 'text/plain', "Page not found\n");
        }
        $base = dirname(__DIR__);
        $view = $query['theme'] ?? 'atlas';
        $views = ['atlas', 'folio', 'console', 'reader', 'handbook'];
        if (!in_array($view, $views, true)) {
            return new Response(400, 'text/plain', "Unknown reading view\n");
        }

        $docs = getenv('XAO_DOCS_URL') ?: 'https://docs.xao.ndx.au';
        if ($path === '/' && !preg_match('~^https?://[a-zA-Z0-9.-]+(:[0-9]+)?/?$~D', $docs)) {
            return new Response(500, 'text/plain', "Invalid documentation origin\n");
        }
        $xml = $path === '/xml/example';
        $key = $xml ? 'example.xml' : "html/$view/$docs";
        $cache = PageCache::forApp($base);
        $body = $cache->remember($key, function () use ($base, $xml, $view, $views, $docs): string {
            return $this->render($base, $xml, $view, $views, $docs);
        });
        return new Response(200, $xml ? 'application/xml; charset=utf-8' : 'text/html; charset=utf-8', $body);
    }

    private function render(string $base, bool $xml, string $view, array $views, string $docs): string
    {
        $source = file_get_contents($base . '/content/example.md');
        $parsed = new DomDoc(phc_markdown_to_dom($source, ['unsafe_html' => false]));
        $example = new DomDoc('example');
        $example->ndAppendToRoot('markdown', $source);
        $example->ndImportNode($parsed->getRoot());
        if ($xml) {
            return $example->toXml();
        }

        $doc = new DomDoc('official');
        $doc->ndAppendToRoot('links', null, [
            'docs' => rtrim($docs, '/') . '/doc/index',
            'start' => rtrim($docs, '/') . '/doc/getting-started',
            'source' => 'https://github.com/ndx-au/Xao',
        ]);
        $markdown = file_get_contents($base . '/content/home.md');
        $intro = new DomDoc(phc_markdown_to_dom($markdown, ['unsafe_html' => false]));
        $doc->ndImportNode($intro->getRoot());
        $doc->ndImportNode($example->getRoot());
        $doc->ndAppendToRoot('example-xml', $parsed->toXml());
        $reading = $doc->ndAppendToRoot('reading', null, ['current' => $view]);
        foreach ($views as $id) {
            $doc->ndAppendToNode($reading, 'view', ucfirst($id), ['id' => $id]);
        }
        return Transformer::createDefault($base . '/themes')->transform($doc, 'home.xsl');
    }
}
