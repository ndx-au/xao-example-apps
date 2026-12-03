# Agent & Contributor Guide — `xao-example-apps`

This public repository is a showcase and recipe book of reference applications built with **[Xao](https://github.com/ndx-au/Xao)** ([xao.ndx.au](https://xao.ndx.au)) on the **[PHC](https://github.com/ndx-au/PHC)** Rust application server.

---

## 1. Repository Layout & Role

- One self-contained example application per top-level directory (e.g. `XaoDocs/`).
- **`XaoDocs/`** is the flagship flat-file Markdown + XSLT 3.0 CMS and also serves as the canonical home of Xao's own `v1.0` documentation (`XaoDocs/content/*.md`).
- Assume `PHC`, `Xao`, and `xao-example-apps` are sibling directories by default, while supporting `XAO_ROOT` and `PHC_BIN` environment overrides.

---

## 2. Core Architectural Invariants

1. **Zero Composer runtime dependencies:**
   - All PHP code uses `declare(strict_types=1);` and standard PHP 8 / PHC primitives (`DOMDocument`, `DOMXPath`, `PDO`, `curl_exec`, sessions, `XSLTProcessor`, `phc_markdown_to_dom()`, `phc_markdown_to_xml()`).
   - Import core classes from `Xao\` (`DomDoc`, `DomFactory`, `DbToXml`, `AppDoc`, `Xao\Xslt\Transformer`, `Xao\Http\Response`, `Xao\Exceptions\*`).
2. **XML conglomeration & strict separation of concerns:**
   - PHP builds a single structured `Xao\DomDoc` XML tree per request (aggregating Markdown, SQLite/PDO, XML fragments, navigation, and metadata).
   - XSLT 3.0 owns 100% of presentation. Do not concatenate HTML in PHP controllers.
3. **Structural & accessibility-first XSLT theming:**
   - Themes in Xao examples are **structural XSLT 3.0 transformations**, not just CSS skins.
   - Different themes may reshape DOM topology, reorder landmarks, wrap code in `<figure><figcaption>` for screen readers, group headings into chapters or accordions, and omit client-side JavaScript entirely (as in `XaoDocs/themes/reader/`).
   - Keep all navigation and theme switching 100% functional without JavaScript.
4. **Preserve XML namespaces when aggregating Markdown:**
   - When grafting `phc_markdown_to_dom()` output into a larger `Xao\DomDoc`, always use `$doc->ndImportNode($mdDoc->getRoot(), true, $target)` so `xmlns="http://commonmark.org/xml/1.0"` is retained for namespaced XSLT templates (`xmlns:cm="http://commonmark.org/xml/1.0"`).
5. **Worker-mode & isolate-mode safety (`phc serve`):**
   - Request handlers and application services must hold zero mutable static or global per-request state.
   - Worker bootstrap files (`[worker] bootstrap = "src/autoload.php"`) must register **named global autoload functions** guarded by `function_exists()` and a sentinel constant, with **zero top-level variables or `require_once` calls outside functions**.
   - Anchor filesystem paths to `dirname(__DIR__)` rather than `getcwd()` (which can differ between `phc run`, `isolate`, and `worker` modes).

---

## 3. PHC `xee-xslt` & CommonMark Authoring Rules

- **Driver defaults:** Use `Transformer::createDefault($themesDir)` so PHC's built-in `PhcNativeXsltDriver` (`xsl3`, in-process, zero sidecar) runs by default with `allow_network = false`. Reserve `SaxonHttpDriver` for distributed/HTTP XSLT strategies (`allow_network = true`) and `ClientSideXslDriver` as fallback.
- **Supported XSLT 3.0 patterns in `xee-xslt`:**
  - `<xsl:output method="html"/>`, `expand-text="yes"`, `<xsl:include>`, `<xsl:import>`, named `mode="..."`, `priority="2"` overrides, XPath 3.1 functions (`replace()`, `lower-case()`, `normalize-space()`), and XPath 3.1 sibling grouping (`following-sibling::*[preceding-sibling::cm:heading[@level='2'][1] is $h]`).
- **Avoid unsupported / fragile patterns in `xee-xslt`:**
  - Do **not** use `<xsl:call-template>` (use `<xsl:apply-templates select="..." mode="..."/>` instead).
  - Do **not** use `<xsl:for-each-group>` (use XPath 3.1 sibling grouping `is $h` instead).
  - Do **not** use `<xsl:number>` or `format-number()` (format numbers with XPath expressions).
  - Always declare `<xsl:variable>` bindings **before** any literal result elements in the same enclosing block, and avoid naming local variables identically to top-level `<xsl:param>` names.
- **Exact `comrak` CommonMark XML 1.0 elements (`http://commonmark.org/xml/1.0`):**
  - Blocks: `cm:document`, `cm:heading[@level]`, `cm:paragraph`, `cm:code_block[@info]`, `cm:block_quote`, `cm:thematic_break`
  - Lists: `cm:list[@type, @start, @tasklist]`, `cm:item`, `cm:taskitem[@completed]`
  - Inline: `cm:text`, `cm:emph`, `cm:strong`, `cm:code`, `cm:strikethrough`, `cm:link[@destination, @title]`, `cm:image[@destination, @title]`, `cm:softbreak`, `cm:linebreak`
  - Tables: `cm:table`, `cm:table_header`, `cm:table_row`, `cm:table_cell`

---

## 4. Security Standards (Fail Closed)

- **`phc.toml` defaults:** Keep `allow_network = false`, `allow_file_databases = false` (enable only when an example uses SQLite PDO), and `display_errors = "0"`. List all readable directories explicitly in `sandbox.allowed_roots` (including `../../Xao/src`).
- **Path & slug containment:** Validate slugs with `Xao\App\SlugValidator::validate()` and verify `realpath()` containment inside content/theme roots (`403` on traversal/separators, `400` on invalid slug/theme, `404` on missing document).
- **Safe Markdown rendering:** Keep `unsafe_html = false` when calling `phc_markdown_to_dom()` / `phc_markdown_to_xml()`.
- **No leaked internals:** Never enable unauthenticated `?xao:XML` / `?xao:Text` debug dumps. Public XML inspection routes (such as `/xml/{slug}`) must expose only safe document XML with zero host paths, secrets, or environment variables.

---

## 5. Verification & Repository Hygiene

- Every example application directory must include:
  - `README.md` and `phc.toml`
  - `tests/*_test.php` covering happy paths, structural DOM assertions, and known-bad security controls (traversal, invalid slugs, XSS stripping)
  - `scripts/smoke-serve.sh` running `phc check` (staging app files alongside `Xao/src`), `phc run` unit tests, and live `phc serve` smoke tests in **both** `isolate` and `worker` modes (including cross-request state isolation checks)
- **Public repo hygiene:** This repository is public. Never commit host-local configs, private hostnames, Tailscale/LAN IPs, tokens, or machine-specific paths.
- **Git identity:** Agent commits use the default shell NDX Agent identity (`agents@ndx.video`) and configured SSH signing key; verify commit signatures before pushing.
