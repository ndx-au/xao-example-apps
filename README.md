# xao-example-apps

A showcase of what is possible with **[Xao](https://github.com/ndx-au/Xao)** ([xao.ndx.au](https://xao.ndx.au)) on the **[PHC](https://github.com/ndx-au/PHC)** Rust application server, and a recipe book on XML conglomeration + XSLT 3.0 implementation patterns.

## Examples

### [`XaoDocs/`](XaoDocs/README.md) — Flat-File Markdown + Multi-Theme XSLT 3.0 CMS
A flat-file documentation CMS (inspired by Sentinel's `fcms` plane) that serves Xao's own `v1.0` documentation from 100% Markdown (`XaoDocs/content/*.md`) through PHC's built-in `markdown-xml` (`comrak` CommonMark XML 1.0) and `xsl3` (`xee-xslt` `XSLTProcessor`) extensions — with zero Composer dependencies and `allow_network = false`.

Showcases **five structurally and accessibility-distinct XSLT 3.0 themes** over a single inspectable `<xao-docs>` XML tree (`/xml/{slug}`):
- **Atlas** (`?theme=atlas`) — 3-column reference desk
- **Folio** (`?theme=folio`) — editorial cover spread + XPath 3.1 grouped numbered chapters
- **Console** (`?theme=console`) — dark ops view with telemetry bar + collapsible `<details>` H2 modules
- **Reader** (`?theme=reader`) — WCAG AAA linear screen-reader / cognitive-accessibility edition with upfront summary, inline numbered TOC, `<figure>` code captions, directory after article, and zero JS
- **Handbook** (`?theme=handbook`) — print-ready specification sheet with `<dl>` metadata ledger

## Quickstart

Assuming `PHC`, `Xao`, and `xao-example-apps` are sibling directories:

```bash
cd XaoDocs
../../PHC/target/release/phc serve phc.toml
```

Then open [http://127.0.0.1:8080/](http://127.0.0.1:8080/) (or switch themes with `?theme=atlas`, `?theme=folio`, `?theme=console`, `?theme=reader`, `?theme=handbook`, and inspect `/xml/index`).
