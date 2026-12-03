# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

Primary users are PHP and backend systems engineers evaluating Xao and PHC for content-centric applications, alongside returning Xao developers seeking direct routes to Getting Started, full documentation in XaoDocs, and the `ndx-au/Xao` repository.

## Product Purpose

`XaoOfficialSite` is the official project front door for Xao at `https://xao.ndx.au/`. It explains what Xao (XML Application Objects) does, proves the Markdown -> inspectable `Xao\DomDoc` XML -> XSLT 3.0 HTML pipeline live on the home page, and connects visitors to `XaoDocs` (`https://docs.xao.ndx.au/`) and the `ndx-au/Xao` source repository.

## Positioning

Xao brings Markdown, database records, and XML fragments into one inspectable `Xao\DomDoc` XML tree and transforms it in-process with PHC's native XSLT 3.0 engine (`PhcNativeXsltDriver` / `xee-xslt`) — with zero Composer runtime dependencies, zero client-side JavaScript, and structural XSLT reading views (`atlas`, `folio`, `console`, `reader`, `handbook`) rather than CSS-only skins.

## Operating Context

- Served by PHC (`phc serve phc.toml`) in both `isolate` and `worker` modes alongside `XaoDocs` (`XAO_DOCS_URL`) and sibling `../../Xao/src`.
- Site maintainers edit homepage copy in `XaoOfficialSite/content/home.md` (body and YAML frontmatter) and `XaoOfficialSite/content/example.md`, keeping `themes/home.xsl` free of hardcoded editorial copy.
- Qualified against `XaoOfficialSite/tests/home_test.php`, `XaoOfficialSite/tests/check_example.py`, `XaoOfficialSite/scripts/smoke-serve.sh`, and `XaoOfficialSite/scripts/qualify-site.cjs` (Chromium with JavaScript disabled at 375px and 1440px).

## Capabilities and Constraints

- Preserves `XaoOfficialSite/design/UI-CONTRACT.md`: canonical link `https://xao.ndx.au/`, skip link, visible keyboard focus, zero client-side JavaScript, and zero horizontal overflow at 375px and 1440px.
- Preserves primary navigation destinations: Xao home (`/`), Get started (`/doc/getting-started` on configured `XAO_DOCS_URL`), Read the docs (`/doc/index` on configured `XAO_DOCS_URL`), and Source (`https://github.com/ndx-au/Xao`).
- Preserves the `#example` inspection section comparing `content/example.md`, its CommonMark XML 1.0 tree, and its rendered HTML, linking to `/xml/example`, with all five reading-view links (`/?theme=<id>#example`) carrying `.views [aria-current="true"]` and each view's structural DOM contract (`dl.atlas-example` with 3 `dt`, `article.folio-example` with 1 `aside`, `div.console-example` with 3 `details`, `div.reader-example` with 2 `figcaption`, `table.handbook-example` with 3 `th`).
- All homepage copy (hero kicker, headline, lede, pipeline steps, section headings, example intro, and footer) must originate in `XaoOfficialSite/content/home.md` + frontmatter and flow through `Xao\DomDoc` into `themes/home.xsl`.
- Enforces PHC sandbox & XSLT constraints: `allow_network = false`, `allow_file_databases = false`, `unsafe_html = false`, and `xee-xslt`-safe XSLT 3.0 (no `xsl:call-template`, `xsl:for-each-group`, or `xsl:number`).

## Brand Commitments

- Name: **Xao** (**XML Application Objects**).
- Voice: Grounded, architectural, technically precise, and free of hype or fabricated benchmarks.

## Evidence on Hand

- `XaoOfficialSite/content/home.md`, `XaoOfficialSite/content/example.md`, `XaoOfficialSite/src/SiteApp.php`, `XaoOfficialSite/design/UI-CONTRACT.md`, `XaoDocs/content/*.md`, and `ROADMAP.md`.
- No customer logos, testimonials, user counts, or third-party benchmarks exist; none may be invented.

## Product Principles

- **Content lives in Markdown, structure in XSLT:** Editorial copy belongs in `content/home.md` and frontmatter; `themes/home.xsl` transforms `Xao\DomDoc` cleanly without hardcoded copy.
- **Inspectability is the proof:** Let visitors see raw Markdown, imported XML, and published HTML side by side on the real page.
- **Zero-JS resilience:** Every link, disclosure, and reading-view switch must work natively with HTML and HTTP at mobile and desktop widths.
- **Structural transformation over skinning:** The five reading views reshape DOM structure and reading order, not just colors.

## Accessibility & Inclusion

Full keyboard navigation (`Tab`/`Enter`) with visible focus outlines, skip-to-content link, semantic HTML landmarks, zero JavaScript dependency, and clean reflow at 375px and 1440px viewports.
