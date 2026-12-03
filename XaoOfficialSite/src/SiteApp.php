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
        if ($source === false) {
            throw new \RuntimeException('Missing example content');
        }
        $parsed = new DomDoc(phc_markdown_to_dom($source, ['unsafe_html' => false]));
        $example = new DomDoc('example');
        $example->ndAppendToRoot('markdown', $source);
        $example->ndImportNode($parsed->getRoot());
        if ($xml) {
            return $example->toXml();
        }

        $markdown = file_get_contents($base . '/content/home.md');
        if ($markdown === false) {
            throw new \RuntimeException('Missing homepage content');
        }

        $doc = new DomDoc('official');
        $meta = HomeDocument::populate($doc, $markdown);
        $sourceUrl = ($meta['source_url'] ?? '') !== '' ? $meta['source_url'] : 'https://github.com/ndx-au/Xao';
        $doc->ndAppendToRoot('links', null, [
            'docs' => rtrim($docs, '/') . '/doc/index',
            'start' => rtrim($docs, '/') . '/doc/getting-started',
            'source' => $sourceUrl,
        ]);
        $doc->ndImportNode($example->getRoot());
        $xmlString = $parsed->toXml();
        $doc->ndAppendToRoot('example-xml', $xmlString);
        $this->appendXmlTokens($doc, $xmlString);
        $reading = $doc->ndAppendToRoot('reading', null, ['current' => $view]);
        foreach ($views as $id) {
            $doc->ndAppendToNode($reading, 'view', ucfirst($id), ['id' => $id]);
        }

        return Transformer::createDefault($base . '/themes')->transform($doc, 'home.xsl');
    }

    /**
     * Split serialized CommonMark XML into structured <token> nodes so XSLT can
     * syntax-highlight and visually indent tags via CSS without inserting extra
     * whitespace text nodes into the <code> text content.
     */
    private function appendXmlTokens(DomDoc $doc, string $rawXml): void
    {
        $container = $doc->ndAppendToRoot('example-xml-tokens');
        $parts = preg_split('/(<[^>]+>)/', trim($rawXml), -1, PREG_SPLIT_DELIM_CAPTURE | PREG_SPLIT_NO_EMPTY);
        if ($parts === false) {
            return;
        }

        $depth = 0;
        $dom = $doc->getDocument();
        $appendToken = static function (string $text, string $kind, int $level, bool $break) use ($doc, $dom, $container): void {
            $token = $doc->ndAppendToNode($container, 'token', null, [
                'kind' => $kind,
                'level' => (string) $level,
                'break' => $break ? '1' : '0',
                'xml:space' => 'preserve',
            ]);
            $token->appendChild($dom->createTextNode($text));
        };

        foreach ($parts as $part) {
            if (str_starts_with($part, '<?')) {
                $appendToken($part, 'prolog', 0, true);
                continue;
            }
            if (str_starts_with($part, '</')) {
                $tagName = strtolower(trim(substr($part, 2, -1)));
                $isBlock = in_array($tagName, ['document', 'paragraph', 'heading', 'list', 'item', 'block_quote'], true);
                if ($isBlock) {
                    $depth = max(0, $depth - 1);
                }
                $appendToken($part, $isBlock ? 'block' : 'inline-tag', $isBlock ? $depth : 0, $isBlock);
                continue;
            }
            if (str_starts_with($part, '<')) {
                $spacePos = strcspn($part, " \t\r\n>");
                $tagName = strtolower(substr($part, 1, $spacePos - 1));
                $isSelfClosing = str_ends_with($part, '/>');
                $isBlock = in_array($tagName, ['document', 'paragraph', 'heading', 'list', 'item', 'block_quote'], true);
                $appendToken($part, $isBlock ? 'block' : 'inline-tag', $isBlock ? $depth : 0, $isBlock);
                if ($isBlock && !$isSelfClosing) {
                    $depth++;
                }
                continue;
            }
            if ($depth === 0 && trim($part) === '') {
                continue;
            }
            $appendToken($part, 'text', 0, false);
        }
    }
}
