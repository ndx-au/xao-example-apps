<?php

declare(strict_types=1);

namespace XaoSite;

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
        if ($path !== '/') {
            return new Response(404, 'text/plain', "Page not found\n");
        }
        $base = dirname(__DIR__);
        $docs = getenv('XAO_DOCS_URL') ?: 'https://docs.xao.ndx.au';
        if (!preg_match('~^https?://[a-zA-Z0-9.-]+(:[0-9]+)?/?$~D', $docs)) {
            return new Response(500, 'text/plain', "Invalid documentation origin\n");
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
        $html = Transformer::createDefault($base . '/themes')->transform($doc, 'home.xsl');
        return new Response(200, 'text/html; charset=utf-8', $html);
    }
}
