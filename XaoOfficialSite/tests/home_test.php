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

// Verify copy is driven by raw CommonMark XML (<page><cm:document>) from home.md
// rather than hardcoded strings in home.xsl or bespoke PHP AST slicing, and that
// raw HTML/scripts in Markdown are stripped.
$customMd = <<<'MD'
---
title: "Custom Title"
brand: "CustomBrand"
canonical: "https://example.test/"
page_code: "P999 CUSTOM"
runtime_badge: "PHP 8.4"
engine_badge: "CUSTOM ENGINE"
skip_label: "Skip"
---

# Custom Markdown Headline

- [Start Now]($start)
- [Docs Hub]($docs)
- [Repo](https://example.test/src)
- [Inspect](/xml/example)

## P200 Custom Pipeline

### Ingest · `input.md`

First custom stage.

## P300 Custom Example

- **Specimen tag:** `# P999 SPECIMEN`
- **Table caption:** Custom transform table
- **Markdown source:** MD Input
- **Imported XML:** XML Tree
- **Published result:** HTML Output
- **Status:** 200 OK
- **Reading view:** View
- **Inspect link:** Open XML

## P400 Custom Notes

### Custom Brand Name

Custom lede copy <script>alert(1)</script> stays safe.

### Custom Steps Title

### Custom Extra Section

Extra markdown paragraph.

## Footer

Custom Footer Copy
MD;

$customDoc = new DomDoc('official');
HomeDocument::populate($customDoc, $customMd);
$rawCustomXml = $customDoc->toXml();
if (!str_contains($rawCustomXml, '<page><document xmlns="http://commonmark.org/xml/1.0">')
    || str_contains($rawCustomXml, '<hero>')
    || str_contains($rawCustomXml, '<pipeline>')) {
    throw new RuntimeException('HomeDocument must import raw CommonMark XML under <page><cm:document>.');
}
$customDoc->ndAppendToRoot('links', null, [
    'docs' => 'https://docs.example.test/doc/index',
    'start' => 'https://docs.example.test/doc/getting-started',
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
    'P200 Custom Pipeline',
    'First custom stage.',
    'input.md',
    'P300 Custom Example',
    '# P999 SPECIMEN',
    'MD Input',
    'Custom Brand Name',
    'Custom Steps Title',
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
