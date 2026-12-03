<?php

declare(strict_types=1);

require_once dirname(__DIR__) . '/src/autoload.php';

use Xao\DomDoc;
use Xao\Xslt\Transformer;
use XaoSite\HomeDocument;
use XaoSite\SiteApp;

$app = new SiteApp();
$home = $app->handle('GET', '/');
if ($home->getStatus() !== 200 || !str_contains($home->getBody(), 'XML Application Objects')
    || !str_contains($home->getBody(), 'https://github.com/ndx-au/Xao')
    || !str_contains($home->getBody(), '/doc/getting-started')) {
    throw new RuntimeException('Homepage lacks the project introduction or destinations.');
}
foreach (['/missing' => 404, '/%2e%2e/private' => 403] as $path => $status) {
    if ($app->handle('GET', $path)->getStatus() !== $status) {
        throw new RuntimeException('Unexpected route status for ' . $path);
    }
}
if ($app->handle('POST', '/')->getStatus() !== 405) {
    throw new RuntimeException('Home must reject writes.');
}
$inspection = $app->handle('GET', '/xml/example');
$xml = new DOMDocument();
if (!$xml->loadXML($inspection->getBody()) || $xml->getElementsByTagNameNS('http://commonmark.org/xml/1.0', 'strong')->length !== 1) {
    throw new RuntimeException('Missing namespaced emphasis in the public example.');
}
if ($app->handle('GET', '/', ['theme' => ['atlas']])->getStatus() !== 400) {
    throw new RuntimeException('A reading view must be a supported name.');
}

// Verify copy is driven by Markdown + frontmatter rather than hardcoded in home.xsl,
// and that raw HTML/scripts in Markdown are stripped.
$customMd = <<<'MD'
---
title: "Custom Title"
brand: "CustomBrand"
brand_full: "Custom Full Name"
page_code: "P999 CUSTOM"
runtime_badge: "PHP 8.4"
engine_badge: "CUSTOM ENGINE"
canonical: "https://example.test/"
skip_label: "Skip"
nav_start_label: "Start Now"
nav_docs_label: "Docs Hub"
nav_source_label: "Repo"
cta_primary_label: "Launch"
cta_secondary_label: "Manual"
reveal_label: "Inspect"
reveal_path_label: "/xml/example"
pipeline_code: "P200 CUSTOM"
pipeline_title: "Custom Pipeline"
example_code: "P300 CUSTOM"
example_title: "Custom Example"
example_markdown_label: "MD Input"
example_xml_label: "XML Tree"
example_result_label: "HTML Output"
example_status_label: "200 OK"
reading_view_label: "View"
inspect_link_label: "Open XML"
overview_code: "P400 CUSTOM"
footer_copy: "Custom Footer Copy"
---

# Custom Markdown Headline

Custom lede copy <script>alert(1)</script> stays safe.

## Ingest · `input.md`

First custom stage.

---

## Custom Extra Section

Extra markdown paragraph.
MD;

$customDoc = new DomDoc('official');
HomeDocument::populate($customDoc, $customMd);
$customDoc->ndAppendToRoot('links', null, [
    'docs' => 'https://docs.example.test/doc/index',
    'start' => 'https://docs.example.test/doc/getting-started',
    'source' => 'https://example.test/src',
]);
$exParsed = new DomDoc(phc_markdown_to_dom('Sample **text**.', ['unsafe_html' => false]));
$exNode = new DomDoc('example');
$exNode->ndAppendToRoot('markdown', 'Sample **text**.');
$exNode->ndImportNode($exParsed->getRoot());
$customDoc->ndImportNode($exNode->getRoot());
$customDoc->ndAppendToRoot('example-xml', $exParsed->toXml());
$reading = $customDoc->ndAppendToRoot('reading', null, ['current' => 'atlas']);
$customDoc->ndAppendToNode($reading, 'view', 'Atlas', ['id' => 'atlas']);

$renderedCustom = Transformer::createDefault(dirname(__DIR__) . '/themes')->transform($customDoc, 'home.xsl');
foreach ([
    'Custom Title',
    'Custom Markdown Headline',
    'First custom stage.',
    'input.md',
    'Custom Extra Section',
    'Extra markdown paragraph.',
    'Custom Footer Copy',
] as $expected) {
    if (!str_contains($renderedCustom, $expected)) {
        throw new RuntimeException('Custom Markdown copy missing from rendered HTML: ' . $expected);
    }
}
if (str_contains($renderedCustom, '<script>') || str_contains($renderedCustom, 'From Markdown to a page you can inspect.')) {
    throw new RuntimeException('Rendered custom Markdown leaked unsafe script or hardcoded fallback copy.');
}

echo "home_test: ok\n";
