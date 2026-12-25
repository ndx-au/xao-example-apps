---
title: "Markdown Aggregation"
description: "Convert CommonMark and GFM into CommonMark XML 1.0 natively in PHC via comrak and graft it into Xao DomDoc trees."
section: "Framework Reference"
order: 7
audience: "Content platform and CMS developers"
status: "stable"
tags: [markdown, commonmark, comrak, phc]
---

# Markdown Aggregation

PHC's default build compiles the **`markdown-xml`** extension (`comrak` in safe Rust), providing `phc_markdown_to_xml()` and `phc_markdown_to_dom()` out of the box. Both emit **CommonMark XML 1.0** (`http://commonmark.org/xml/1.0`) without `DOCTYPE` declarations so Markdown parses straight into `DOMDocument`, `DOMXPath`, `Xao\DomDoc`, and `XSLTProcessor`.

## Native PHC Functions & Options

```php
$xml = phc_markdown_to_xml($markdown, [
    'gfm' => true,
    'sourcepos' => false,
    'unsafe_html' => false,
    'front_matter_delimiter' => '---',
]);

$dom = phc_markdown_to_dom($markdown, ['gfm' => true, 'unsafe_html' => false]);
```

| Option | Type | Default | Behavior |
|---|---|---|---|
| `gfm` | `bool` | `false` | Enables GFM tables, strikethrough, task lists, and autolinks |
| `sourcepos` | `bool` | `false` | Adds `sourcepos` attributes to XML elements |
| `unsafe_html` | `bool` | `false` | Strips/escapes raw HTML blocks and inline HTML when `false` |
| `front_matter_delimiter` | `string` | `null` | Strips leading frontmatter fenced by the delimiter |

## Preserving the CommonMark Namespace in `DomDoc`

When grafting a `phc_markdown_to_dom()` tree into a larger `Xao\DomDoc` conglomeration, use **`ndImportNode()`** rather than `ndConsumeNode()` so `xmlns="http://commonmark.org/xml/1.0"` is preserved for namespaced XSLT templates (`xmlns:cm="http://commonmark.org/xml/1.0"`):

```php
$mdDoc = new DomDoc(phc_markdown_to_dom($markdownBody, [
    'gfm' => true,
    'unsafe_html' => false,
]));

$page = new DomDoc('xao-docs');
$bodyNode = $page->ndAppendToRoot('body');
$page->ndImportNode($mdDoc->getRoot(), true, $bodyNode);
```

## CommonMark XML Elements for XSLT Authors

CommonMark + GFM emits clean, predictable XML elements:

- Blocks: `cm:heading[@level]`, `cm:paragraph`, `cm:code_block[@info]`, `cm:block_quote`, `cm:thematic_break`
- Lists: `cm:list[@type, @start, @tasklist]`, `cm:item`, `cm:taskitem[@completed]`
- Inline: `cm:text`, `cm:emph`, `cm:strong`, `cm:code`, `cm:strikethrough`, `cm:link[@destination, @title]`, `cm:image[@destination, @title]`, `cm:softbreak`, `cm:linebreak`
- Tables: `cm:table`, `cm:table_header`, `cm:table_row`, `cm:table_cell`

## Xao Core Helpers (`Xao\MarkdownToXml` & `DomDoc`)

Xao wraps PHC's `markdown-xml` primitives with safe defaults (`unsafe_html = false`, `gfm = true`), option validation, and `realpath()` base-directory containment:

```php
use Xao\DomDoc;
use Xao\MarkdownToXml;

$page = new DomDoc('page');
$article = $page->ndAppendToRoot('article', null, ['slug' => 'guide']);

// Convert an in-memory Markdown string and import <document xmlns="http://commonmark.org/xml/1.0">
$page->ndConsumeMarkdown("# Hello **Xao**\n", $article);

// Or safely load a Markdown file confined to $articlesDir
$page->ndConsumeMarkdownFile($articlesDir . '/guide.md', $article, $articlesDir, [
    'gfm' => true,
    'front_matter_delimiter' => '---',
]);

// Direct CommonMark XML 1.0 string or DOMDocument conversion
$xml = MarkdownToXml::toXml("# Hello **Xao**\n");
```

When `front_matter_delimiter` is set (for example `'---'`), `comrak` emits a `<cm:frontmatter>` element in the CommonMark XML tree so metadata stays inspectable in XML and can be suppressed in HTML stylesheets with `<xsl:template match="cm:frontmatter"/>`.
