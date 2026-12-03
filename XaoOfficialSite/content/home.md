---
title: "Xao — XML Application Objects for PHP"
brand: "Xao"
brand_full: "XML Application Objects"
page_code: "P100 INDEX"
runtime_badge: "PHP / PHC + XSLT 3.0"
engine_badge: "XML / XSLT ENGINE"
canonical: "https://xao.ndx.au/"
skip_label: "Skip to content"
nav_project_label: "Project"
nav_footer_label: "Footer"
nav_start_label: "Get started"
nav_docs_label: "Read the docs"
nav_source_label: "Source"
source_url: "https://github.com/ndx-au/Xao"
cta_primary_label: "Get started"
cta_secondary_label: "Read the docs"
reveal_label: "Reveal / XML"
reveal_path_label: "/xml/example"
pipeline_code: "P200 PIPELINE"
pipeline_title: "How Xao builds a page"
example_code: "P300 INSIDE A WORKING PAGE"
example_title: "Inside a working page"
example_specimen_tag: "# P300 SPECIMEN"
example_table_caption: "Page transformation"
example_markdown_label: "Markdown source"
example_xml_label: "Imported XML"
example_result_label: "Published result"
example_status_label: "200 OK"
reading_view_label: "Reading view"
inspect_link_label: "Inspect the example XML"
overview_code: "P400 ARCHITECTURE & NOTES"
footer_copy: "Xao · XML Application Objects · Zero-JS XML/XSLT 3.0 on PHC"
---

# From Markdown to a page you can inspect.

Xao is XML Application Objects, a PHP framework for content-driven websites. It brings Markdown, database records, and XML fragments into one document. XSLT 3.0 turns that document into the page you read.

## Aggregate · `content.md`

Read Markdown and bring structured sources into PHP on PHC.

## Assemble · `Xao\DomDoc`

Import the source nodes into one inspectable XML document.

## Transform · `page.xsl -> HTML`

Apply an XSLT stylesheet to turn that tree into accessible HTML.

---

## Why one inspectable XML tree

Every request builds a fresh `Xao\DomDoc` tree from plain Markdown files, PDO query results, and XML fragments. Because PHP owns data aggregation and XSLT 3.0 owns 100% of presentation on PHC, you can inspect the live document XML at `/xml/example` or switch structural reading views with zero client-side JavaScript.
