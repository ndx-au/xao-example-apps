# XaoDocs

**XaoDocs** is a flat-file Markdown documentation CMS built on **[Xao](https://github.com/ndx-au/Xao)** and **[PHC](https://github.com/ndx-au/PHC)** (`xsl3` + `markdown-xml` default build), housing Xao's `v1.0` documentation as 100% Markdown in [`content/`](content/).

## Why XaoDocs Exists

XaoDocs demonstrates two core ideas together:

1. **Flat-file Markdown -> CommonMark XML 1.0 -> Xao Conglomeration:** Every request reads plain Markdown (`content/*.md`), parses YAML frontmatter (`FrontMatterParser`), converts the body to CommonMark XML 1.0 in-process (`phc_markdown_to_dom()`), merges it with navigation, site metadata, neighbor links, and theme descriptors into one `<xao-docs>` `Xao\DomDoc`, and transforms it in-process with `PhcNativeXsltDriver` (`allow_network = false`, zero external sidecar, zero Composer dependencies).
2. **XSLT Themes Are Structural, Not Just CSS Skins:** All five themes transform the **exact same `<xao-docs>` XML tree** (inspectable live at `/xml` and `/xml/{slug}`):
   - **`atlas`** — 3-column reference desk (sidebar + article + sticky right outline)
   - **`folio`** — editorial journal spread + collapsible library drawer + XPath 3.1 sibling-grouped numbered chapters
   - **`console`** — dark operations dashboard with telemetry strip + collapsible `<details>` H2 modules
   - **`reader`** — WCAG AAA linear accessibility edition: multi-landmark skip links, upfront Document Summary, inline numbered TOC, `<figure><figcaption>` code wrappers, directory placed *after* the article, and **zero JavaScript**
   - **`handbook`** — print-ready technical specification sheet with `<dl>` metadata ledger and `@media print` rules

## Running Locally

```bash
# Default isolate mode on 127.0.0.1:8080
../../PHC/target/release/phc serve phc.toml

# Or test worker mode directly
sed 's/mode = "isolate"/mode = "worker"/' phc.toml > .phc.worker.toml
../../PHC/target/release/phc serve .phc.worker.toml
```

If `Xao` is checked out somewhere other than `../../Xao`, set `XAO_ROOT=/path/to/Xao` and include it in `phc.toml` `sandbox.allowed_roots`.

## Running Tests & Smoke Suite

```bash
./scripts/smoke-serve.sh
```

This runs `phc check .`, `phc run tests/xaodocs_test.php`, and live HTTP smoke checks against `phc serve` in both `isolate` and `worker` modes across all 5 themes, `/xml/index`, static assets, security controls, and worker isolation.
