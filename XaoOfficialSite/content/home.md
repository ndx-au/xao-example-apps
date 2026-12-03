---
title: "Xao — XML Application Objects for PHP"
brand: "Xao"
canonical: "https://xao.ndx.au/"
page_code: "P100 INDEX"
runtime_badge: "PHP / PHC + XSLT 3.0"
engine_badge: "XML / XSLT ENGINE"
skip_label: "Skip to content"
---

# From Markdown to a page you can inspect.

- [Get started]($start)
- [Read the docs]($docs)
- [Source](https://github.com/ndx-au/Xao)
- [Reveal / XML](/xml/example)

## P200 Pipeline

### Aggregate · `content.md`

Read Markdown and bring structured sources into PHP on PHC.

### Assemble · `Xao\DomDoc`

Import the source nodes into one inspectable XML document.

### Transform · `page.xsl -> HTML`

Apply an XSLT stylesheet to turn that tree into accessible HTML.

## P300 Inside a working page

- **Specimen tag:** `# P300 SPECIMEN`
- **Table caption:** Page transformation
- **Markdown source:** Markdown source
- **Imported XML:** Imported XML
- **Published result:** Published result
- **Status:** 200 OK
- **Reading view:** Reading view
- **Inspect link:** Inspect the example XML

## P400 Architecture & Notes

### XML Application Objects

Xao is XML Application Objects, a PHP framework for content-driven websites. It brings Markdown, database records, and XML fragments into one document. XSLT 3.0 turns that document into the page you read.

### How Xao builds a page

### Why one inspectable XML tree

Every request builds a fresh `Xao\DomDoc` tree from plain Markdown files, PDO query results, and XML fragments. Because PHP owns data aggregation and XSLT 3.0 owns 100% of presentation on PHC, you can inspect the live document XML at `/xml/example` or switch structural reading views with zero client-side JavaScript.

## Footer

Xao · XML Application Objects · Zero-JS XML/XSLT 3.0 on PHC
