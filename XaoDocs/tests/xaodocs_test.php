<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use Xao\Xslt\Transformer;
use XaoDocs\ContentRepository;
use XaoDocs\DocsApp;
use XaoDocs\FrontMatterParser;
use XaoDocs\MarkdownBridge;
use XaoDocs\ThemeRegistry;

function assertTrue(bool $condition, string $message): void
{
    if (!$condition) {
        echo "ASSERTION FAILED: {$message}\n";
        exit(1);
    }
}

$baseDir = dirname(__DIR__);
$contentDir = $baseDir . '/content';
$themesDir = $baseDir . '/themes';

// 1. FrontMatterParser unit check
$parsedFm = FrontMatterParser::parse("---\ntitle: \"Hello\"\norder: 7\ntags: [one, two]\n---\n\n# Hello\n\nBody text.\n");
assertTrue($parsedFm['meta']['title'] === 'Hello', 'frontmatter parses quoted title');
assertTrue($parsedFm['meta']['order'] === 7, 'frontmatter parses integer order');
assertTrue($parsedFm['meta']['tags'] === ['one', 'two'], 'frontmatter parses inline tag array');
assertTrue(str_starts_with($parsedFm['body'], '# Hello'), 'frontmatter strips header from body');

// 2. ContentRepository loads all 12 docs cleanly with unique slugs/orders
$repo = new ContentRepository($contentDir);
$pages = $repo->listPages();
assertTrue(count($pages) === 12, 'expected 12 Markdown documentation pages, got ' . count($pages));
assertTrue($pages[0]['slug'] === 'index', 'first ordered page must be index');

// 3. ThemeRegistry loads all 5 themes
$themes = new ThemeRegistry($themesDir);
$allThemes = $themes->all();
assertTrue(count($allThemes) === 5, 'expected 5 XSLT themes');

// 4. DocsApp across all 5 themes with structural DOM assertions
$transformer = Transformer::createDefault($themesDir);
$app = new DocsApp($repo, $themes, $transformer);

$disabled = new DocsApp($repo, $themes, $transformer, new \Xao\Cache\PageCache($baseDir, 0));
assertTrue($disabled->handle('GET', '/xml/index')->getHeaders()['Cache-Control'] === 'no-store', 'disabled cache forbids downstream storage');

$themeMarkers = [
    'atlas' => ['class="atlas-grid"', 'class="atlas-sidebar"', 'class="atlas-outline"'],
    'folio' => ['class="folio-spread"', 'class="folio-chapter"', 'class="chapter-num"'],
    'console' => ['class="console-telemetry"', '<details class="console-module"', 'id="toggle-all-modules"'],
    'reader' => ['id="doc-summary"', 'id="doc-toc"', '<figure class="code-figure">', 'id="site-directory"'],
    'handbook' => ['class="spec-meta"', 'class="spec-index"', 'class="handbook-nav-appendix"'],
];

foreach ($themeMarkers as $themeId => $markers) {
    $res = $app->handle('GET', '/doc/getting-started', ['theme' => $themeId]);
    assertTrue($res->getStatus() === 200, "theme {$themeId} status 200");
    assertTrue(str_starts_with($res->getBody(), '<!DOCTYPE html>'), "theme {$themeId} starts with DOCTYPE html");
    assertTrue(
        preg_match('/<(script|div|span|p|section|aside|main|nav|header|footer|article|ul|ol|li)\b[^>]*\/>/i', $res->getBody()) === 0,
        "theme {$themeId} must not emit self-closing non-void HTML tags"
    );
    foreach ($markers as $marker) {
        assertTrue(str_contains($res->getBody(), $marker), "theme {$themeId} missing structural marker: {$marker}");
    }
    if ($themeId === 'reader') {
        assertTrue(!str_contains($res->getBody(), '/assets/app.js'), 'reader theme must load zero client-side JavaScript');
    } else {
        assertTrue(str_contains($res->getBody(), '/assets/app.js'), "theme {$themeId} loads progressive enhancement app.js");
    }
}

// 5. Verify inline spacing and mixed-content ordering on index
$indexHtml = $app->handle('GET', '/')->getBody();
assertTrue(str_contains($indexHtml, 'pronounced <em>"Zow"</em>) is <strong>XML Application Objects</strong>'), 'index preserves spaces around em/strong');
assertTrue(
    preg_match('/Built on <a href="https:\/\/github\.com\/ndx-au\/Xao">Xao<\/a> \([^)]+\) \+ PHC ·\s+<a href="https:\/\/xao\.ndx\.au">xao\.ndx\.au<\/a> ·\s+Active XSLT theme: <strong>Atlas<\/strong>/', $indexHtml) === 1,
    'atlas footer preserves mixed-content element ordering and whitespace'
);

// 6. Verify /xml/index exposes raw XML conglomeration
$xmlRes = $app->handle('GET', '/xml/index');
assertTrue($xmlRes->getStatus() === 200, '/xml/index returns 200');
assertTrue(str_contains($xmlRes->getContentType(), 'application/xml'), '/xml/index content-type is application/xml');
assertTrue(str_contains($xmlRes->getBody(), '<xao-docs>'), '/xml/index contains <xao-docs>');
assertTrue(str_contains($xmlRes->getBody(), 'http://commonmark.org/xml/1.0'), '/xml/index preserves CommonMark namespace');

// 7. Known-bad controls
assertTrue($app->handle('GET', '/doc/..%2Fetc%2Fpasswd')->getStatus() === 403, 'path traversal fails closed with 403');
assertTrue($app->handle('GET', '/doc/BAD_SLUG!')->getStatus() === 400, 'invalid slug fails closed with 400');
assertTrue($app->handle('GET', '/', ['theme' => 'nonexistent'])->getStatus() === 400, 'unknown theme fails closed with 400');
assertTrue($app->handle('GET', '/doc/does-not-exist')->getStatus() === 404, 'missing doc returns 404');

// 8. Raw <script> in Markdown is stripped by unsafe_html = false
$xssXml = MarkdownBridge::toDomDoc("Safe text\n\n<script>alert('xss')</script>\n\nMore text.\n")->toXml();
assertTrue(!str_contains($xssXml, '<script>'), 'unsafe_html = false strips raw <script> tags');
assertTrue(!str_contains($xssXml, "alert('xss')"), 'unsafe_html = false strips raw script payload');

echo "xaodocs_test: ok\n";
