---
version: 1
slug: "xaoofficialsite-themes-home-xsl"
primary_target: "XaoOfficialSite/themes/home.xsl"
related_targets: ["XaoOfficialSite/public/assets/site.css","XaoOfficialSite/src/SiteApp.php","XaoOfficialSite/content/home.md"]
---

# Surface Brief: XaoOfficialSite Home

- **Primary target:** `XaoOfficialSite/themes/home.xsl`
- **Mode:** Persuade
- **Approved comp:** `.impeccable/mocks/comp-3.png`
- **Audience & job:** PHP and backend engineers evaluating Xao + PHC who need to grasp the Markdown -> `Xao\DomDoc` -> XSLT 3.0 architecture immediately, inspect a real working transformation, and jump into Getting Started, XaoDocs, or source code.
- **Constraints:** Zero client-side JS; all editorial copy driven by `XaoOfficialSite/content/home.md` + frontmatter (none hardcoded in `home.xsl`); preserves `UI-CONTRACT.md`, `tests/home_test.php`, `tests/check_example.py`, and `scripts/qualify-site.cjs` at 375px and 1440px.

## Direction contract

- **THESIS:** The Xao project home is a live, zero-JS Broadcast Teletext Service (`P100`) where Markdown source, CommonMark XML, and XSLT reading views behave like numbered teletext magazine pages—refusing the generic cream-paper/Newsreader editorial template and SaaS hero-plus-three-cards grid.
- **OWN-WORLD:** Flat broadcast black (`#000000`) with subtle CRT scanline/cell lattice texture, broadcast-eight palette (yellow `#ffff00` double-height headlines and XAO mosaic mark, cyan `#00e5ff` live XML/DOM readouts, white `#ffffff` single-height copy, blue `#0033cc` nav strip, red `#ff2a2a` REVEAL / XML ticket border, green `#00e639` status badge, Fastext view keys), bitmap/pixel display headers + crisp monospace cells, 0px corners.
- **STORY:** A visitor immediately understands Xao's 3-stage pipeline (`01 Aggregate` -> `02 Assemble` -> `03 Transform`), inspects one real Markdown file turning into XML and 5 structural reading views (`Atlas`, `Folio`, `Console`, `Reader`, `Handbook`), and clicks `Get started`, `Read the docs`, or `Inspect the example XML`.
- **FIRST VIEWPORT:** Block-mosaic `XAO` logotype + `P100 INDEX · PHP / PHC + XSLT 3.0` masthead, blue nav strip (`GET STARTED`, `READ THE DOCS`, `SOURCE`, `XML / XSLT ENGINE`), double-height yellow headline paired with red-bordered `REVEAL / XML` (`/xml/example`) ticket and `GET STARTED >` button, `P200 PIPELINE` horizontal schedule bar, `P300 INSIDE A WORKING PAGE` 3-column live Markdown/XML/HTML specimen, and full-width Fastext view bar (`ATLAS` | `FOLIO` | `CONSOLE` | `READER` | `HANDBOOK`).
- **FORM:** Broadcast Teletext Service (`broadcast-programming-teletext-service`, challenger #6, adopted by user choice); seed:ebb26796bebb9ffe.
- **FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
