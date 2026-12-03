<?php

declare(strict_types=1);

namespace XaoDocs;

use Xao\Cache\PageCache;
use Xao\DomDoc;
use Xao\Exceptions\InvalidSlugException;
use Xao\Exceptions\TransformException;
use Xao\Exceptions\XaoException;
use Xao\Http\Response;
use Xao\Runtime;
use Xao\Xslt\PhcNativeXsltDriver;
use Xao\Xslt\Transformer;

/**
 * Stateless, worker-mode-safe flat-file Markdown + XSLT 3.0 documentation CMS.
 *
 * Each cache miss builds a unified <xao-docs> XML conglomeration document
 * (site metadata, theme registry, grouped navigation, page metadata, and
 * CommonMark XML 1.0 body) and transforms it via the active XSLT 3.0 theme.
 */
final class DocsApp
{
    private const NO_STORE = ['Cache-Control' => 'no-store'];

    private ContentRepository $content;
    private ThemeRegistry $themes;
    private Transformer $transformer;

    public function __construct(
        ContentRepository $content,
        ThemeRegistry $themes,
        Transformer $transformer,
        private ?PageCache $cache = null
    ) {
        $this->content = $content;
        $this->themes = $themes;
        $this->transformer = $transformer;
    }

    /**
     * @param array<string, mixed> $query
     */
    public function handle(string $method, string $requestUri, array $query = []): Response
    {
        $upperMethod = strtoupper(trim($method));
        if ($upperMethod !== 'GET' && $upperMethod !== 'HEAD') {
            return new Response(405, 'text/plain; charset=utf-8', "Method Not Allowed\n", self::NO_STORE);
        }

        $pathOnly = $requestUri;
        $qPos = strpos($pathOnly, '?');
        if ($qPos !== false) {
            $pathOnly = substr($pathOnly, 0, $qPos);
        }

        $decodedPath = rawurldecode($pathOnly);
        if (str_contains($decodedPath, "\0") || str_contains($decodedPath, '\\')) {
            return $this->renderError(403, 'PATH_TRAVERSAL', 'Invalid path characters.', $this->themes->resolve(null));
        }
        foreach (explode('/', $decodedPath) as $seg) {
            if ($seg === '..') {
                return $this->renderError(403, 'PATH_TRAVERSAL', 'Path traversal is not permitted.', $this->themes->resolve(null));
            }
        }

        $normalized = '/' . trim($decodedPath, '/');
        if ($normalized === '//') {
            $normalized = '/';
        }

        if ($normalized === '/health') {
            $payload = json_encode([
                'app' => 'XaoDocs',
                'framework' => Runtime::NAME,
                'version' => Runtime::VERSION,
                'status' => 'ok',
                'xsl_native' => PhcNativeXsltDriver::isAvailable(),
                'markdown_xml' => MarkdownBridge::isAvailable(),
                'themes' => count($this->themes->all()),
                'pages' => count($this->content->listPages()),
            ], JSON_THROW_ON_ERROR);
            return new Response(200, 'application/json; charset=utf-8', $payload . "\n", self::NO_STORE);
        }

        try {
            $requestedTheme = isset($query['theme']) && is_string($query['theme']) ? $query['theme'] : null;
            $activeTheme = $this->themes->resolve($requestedTheme);
        } catch (InvalidSlugException $e) {
            return $this->renderError($e->getHttpStatus(), $e->getErrorCode(), $e->getMessage(), $this->themes->resolve(null));
        }

        $wantsXml = false;
        $slug = 'index';

        if ($normalized === '/') {
            $slug = 'index';
        } elseif ($normalized === '/xml') {
            $wantsXml = true;
            $slug = 'index';
        } elseif (str_starts_with($normalized, '/xml/')) {
            $wantsXml = true;
            $slug = substr($normalized, 5);
        } elseif (str_starts_with($normalized, '/doc/')) {
            $slug = substr($normalized, 5);
        } else {
            $slug = substr($normalized, 1);
        }

        try {
            $source = $this->content->resolvePagePath($slug);
            if ($source !== null && $this->cache !== null) {
                $key = implode("\n", [$source, $normalized, $activeTheme['id'], getenv('XAO_SITE_URL') ?: '']);
                $cached = $this->cache->getEntry($key);
                if ($cached !== null) {
                    return $this->documentResponse($wantsXml, $cached['body'], $cached['remainingTtl']);
                }
            }
            $page = $source === null ? null : $this->content->getPage($slug);
        } catch (InvalidSlugException $e) {
            return $this->renderError($e->getHttpStatus(), $e->getErrorCode(), $e->getMessage(), $activeTheme);
        }

        if ($page === null) {
            return $this->renderError(404, 'DOCUMENT_NOT_FOUND', 'Documentation page not found.', $activeTheme, $slug);
        }

        try {
            $conglomeration = $this->buildDocument($page, $activeTheme, $normalized);

            if ($wantsXml) {
                $xml = $conglomeration->toXml(true);
                $this->cache?->put($key, $xml);
                return $this->documentResponse(true, $xml, $this->cache?->ttlSeconds() ?? 0);
            }

            $html = $this->transformer->transform($conglomeration, $activeTheme['stylesheet'], [
                'theme' => $activeTheme['id'],
                'slug' => (string) $page['slug'],
            ]);

            if (!str_starts_with(ltrim($html), '<!DOCTYPE')) {
                $html = "<!DOCTYPE html>\n" . $html;
            }

            $this->cache?->put($key, $html);
            return $this->documentResponse(false, $html, $this->cache?->ttlSeconds() ?? 0);
        } catch (TransformException $e) {
            return new Response(
                $e->getHttpStatus(),
                'text/plain; charset=utf-8',
                'XSLT Transformation Error (' . $e->getErrorCode() . '): ' . $e->getMessage() . "\n",
                self::NO_STORE
            );
        } catch (XaoException $e) {
            return new Response(
                500,
                'text/plain; charset=utf-8',
                'Application Error (' . $e->getErrorCode() . '): ' . $e->getMessage() . "\n",
                self::NO_STORE
            );
        }
    }

    private function documentResponse(bool $xml, string $body, int $remainingTtl): Response
    {
        $headers = $remainingTtl > 0
            ? ['Cache-Control' => "public, max-age=$remainingTtl, must-revalidate"]
            : self::NO_STORE;
        return new Response(200, $xml ? 'application/xml; charset=utf-8' : 'text/html; charset=utf-8', $body, $headers);
    }

    /**
     * @param array<string, mixed> $page
     * @param array<string, string> $activeTheme
     */
    public function buildDocument(array $page, array $activeTheme, string $requestPath = '/'): DomDoc
    {
        $slug = (string) $page['slug'];
        $doc = $this->createBaseEnvelope($slug, $activeTheme, $requestPath);

        $pageNode = $doc->ndAppendToRoot('page', null, [
            'slug' => $slug,
            'title' => (string) $page['title'],
            'description' => (string) $page['description'],
            'section' => (string) $page['section'],
            'audience' => (string) $page['audience'],
            'status' => (string) $page['status'],
            'words' => (int) $page['words'],
            'reading-minutes' => (int) $page['reading_minutes'],
            'source-file' => (string) $page['source_file'],
        ]);

        $tagsNode = $doc->ndAppendToNode($pageNode, 'tags');
        if (isset($page['tags']) && is_array($page['tags'])) {
            foreach ($page['tags'] as $tag) {
                $doc->ndAppendToNode($tagsNode, 'tag', (string) $tag);
            }
        }

        $neighborsNode = $doc->ndAppendToNode($pageNode, 'neighbors');
        if (isset($page['prev']) && is_array($page['prev'])) {
            $doc->ndAppendToNode($neighborsNode, 'prev', null, [
                'slug' => (string) $page['prev']['slug'],
                'title' => (string) $page['prev']['title'],
            ]);
        }
        if (isset($page['next']) && is_array($page['next'])) {
            $doc->ndAppendToNode($neighborsNode, 'next', null, [
                'slug' => (string) $page['next']['slug'],
                'title' => (string) $page['next']['title'],
            ]);
        }

        $bodyNode = $doc->ndAppendToNode($pageNode, 'body');
        $mdDoc = MarkdownBridge::toDomDoc((string) $page['body']);
        $doc->ndImportNode($mdDoc->getRoot(), true, $bodyNode);

        return $doc;
    }

    /**
     * @param array<string, string> $activeTheme
     */
    private function createBaseEnvelope(string $activeSlug, array $activeTheme, string $requestPath): DomDoc
    {
        $doc = new DomDoc('xao-docs');

        $homepage = getenv('XAO_SITE_URL') ?: 'https://xao.ndx.au';
        if (!preg_match('~^https?://[a-zA-Z0-9.-]+(:[0-9]+)?/?$~D', $homepage)) {
            $homepage = 'https://xao.ndx.au';
        }

        $doc->ndAppendToRoot('site', null, [
            'name' => 'XaoDocs',
            'product' => Runtime::NAME,
            'version' => Runtime::VERSION,
            'homepage' => $homepage,
            'repo' => 'https://github.com/ndx-au/Xao',
            'examples-repo' => 'https://github.com/ndx-au/xao-example-apps',
        ]);

        $doc->ndAppendToRoot('request', null, [
            'slug' => $activeSlug,
            'theme' => $activeTheme['id'],
            'path' => $requestPath,
            'xml-url' => '/xml/' . ($activeSlug !== '' ? $activeSlug : 'index'),
        ]);

        $themesNode = $doc->ndAppendToRoot('themes');
        foreach ($this->themes->all() as $theme) {
            $doc->ndAppendToNode($themesNode, 'theme', null, [
                'id' => $theme['id'],
                'name' => $theme['name'],
                'tagline' => $theme['tagline'],
                'audience' => $theme['audience'],
                'structure' => $theme['structure'],
                'css' => $theme['css'],
                'active' => $theme['id'] === $activeTheme['id'],
            ]);
        }

        $navNode = $doc->ndAppendToRoot('navigation');
        foreach ($this->content->getSections() as $section) {
            $sectionNode = $doc->ndAppendToNode($navNode, 'section', null, [
                'name' => $section['name'],
            ]);
            foreach ($section['items'] as $item) {
                $doc->ndAppendToNode($sectionNode, 'item', null, [
                    'slug' => (string) $item['slug'],
                    'title' => (string) $item['title'],
                    'description' => (string) $item['description'],
                    'order' => (int) $item['order'],
                    'active' => $item['slug'] === $activeSlug,
                ]);
            }
        }

        return $doc;
    }

    /**
     * @param array<string, string> $theme
     */
    private function renderError(int $status, string $code, string $message, array $theme, string $slug = ''): Response
    {
        try {
            $doc = $this->createBaseEnvelope($slug, $theme, '/error');
            $doc->ndAppendToRoot('error', $message, [
                'status' => $status,
                'code' => $code,
                'slug' => $slug,
            ]);
            $html = $this->transformer->transform($doc, $theme['stylesheet'], [
                'theme' => $theme['id'],
                'slug' => $slug,
            ]);
            if (!str_starts_with(ltrim($html), '<!DOCTYPE')) {
                $html = "<!DOCTYPE html>\n" . $html;
            }
            return new Response($status, 'text/html; charset=utf-8', $html, self::NO_STORE);
        } catch (\Throwable $e) {
            return new Response($status, 'text/plain; charset=utf-8', $code . ': ' . $message . "\n", self::NO_STORE);
        }
    }
}
