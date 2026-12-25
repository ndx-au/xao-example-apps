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
# Validate config schema and serve on 127.0.0.1:8080
../../PHC/target/release/phc check --config phc.toml
../../PHC/target/release/phc serve phc.toml

# Or test immutable preloaded mode directly
sed 's/validation = "checked"/validation = "immutable"/' phc.toml > .phc.immutable.toml
../../PHC/target/release/phc serve .phc.immutable.toml
```

If `Xao` is checked out somewhere other than `../../Xao`, set `XAO_ROOT=/path/to/Xao` and include it in `phc.toml` `sandbox.allowed_roots`.

## Running Tests & Smoke Suite

```bash
./scripts/smoke-serve.sh
```

This runs `phc check`, `phc check --config phc.toml`, `phc run tests/xaodocs_test.php`, and live HTTP smoke checks against `phc serve` in both `checked` and `immutable` preloaded modes across all 5 themes, `/xml/index`, static assets, security controls, and worker isolation.

## Page cache

XaoDocs caches successful document responses for 60 seconds. HTML and XML entries are separate. The key includes the resolved source path, normalized route, selected theme and official-site origin. A hit skips the content scan, Markdown parsing, XML assembly and XSLT. Each request still checks the theme, slug and source-file containment. Errors and health checks bypass storage.

Set `XAODOCS_CACHE_TTL` to a lifetime in seconds, or `0` to disable caching. Content and stylesheet edits can take up to one TTL to appear. The default directory is `var/cache`, outside the public document root. For a read-only release, provision a private writable directory for the XaoDocs service, set `XAODOCS_CACHE_DIR` to its path and include that directory in `sandbox.allowed_roots`. An unwritable cache falls back to rendering each request. The application publishes entries by atomic rename so concurrent readers see complete responses.

XaoDocs also supports the shared Xao settings. `XAO_CACHE_TTL` takes precedence over `XAODOCS_CACHE_TTL`. `XAODOCS_CACHE_DIR` takes precedence over `XAO_CACHE_DIR`. Immutable releases use separate cache keys.

Successful HTML and XML responses advertise the remaining page-cache TTL in the HTTP `Cache-Control` header. Browsers and shared caches may reuse them until that deadline and must revalidate afterward. Health checks, application errors and documents served with caching disabled send `no-store`.
