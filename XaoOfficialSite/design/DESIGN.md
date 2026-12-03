---
colors:
  background: "#08090a"
  surface: "#08090a"
  accent: "#f2e618"
  secondaryAccent: "#0838cb"
  textPrimary: "#f8f8f8"
  textAccent: "#1ee2ea"
  border: "#2e5960"
  fastextRed: "#f72a28"
  fastextGreen: "#39ed2a"
  fastextBlue: "#0838cb"
  fastextMagenta: "#eb5cff"
typography:
  display: "Jersey 10"
  subhead: "Barlow Condensed"
  body: "JetBrains Mono"
  mono: "JetBrains Mono"
  teletextAlt: "VT323"
rounded:
  none: "0px"
spacing:
  shellMax: "1376px"
  firstScreenMin: "768px"
  gutter: "16px"
components:
  - masthead
  - teletext-nav-bar
  - hero-display
  - reveal-ticket
  - pipeline-row
  - live-example-triad
  - fastext-bar
  - architecture-notes
  - teletext-feature-callout
  - teletext-footer
---

# XaoOfficialSite Design System — Broadcast Teletext Service

## Overview

`XaoOfficialSite` uses a **Broadcast Teletext Service** visual language (`seed:ebb26796bebb9ffe`): crisp 40x24 broadcast grid discipline on a true black CRT phosphorescent ground (`#08090a`), high-contrast Teletext phosphor primaries (`#f2e618` yellow, `#1ee2ea` cyan, `#0838cb` broadcast blue, `#f72a28` red, `#39ed2a` green), zero-JS server-rendered XSLT 3.0 structural views, and zero rounded corners (`0px`).

All homepage copy is authored in [`XaoOfficialSite/content/home.md`](../content/home.md) (YAML frontmatter + Markdown sections), ingested into `Xao\DomDoc` via `HomeDocument`, and transformed exclusively by [`XaoOfficialSite/themes/home.xsl`](../themes/home.xsl).

## Colors

- **Ground & Surface (`#08090a`):** Deep CRT black with subtle `bg-lattice.png` grid texture and CSS `::after` scanlines (`pointer-events: none`).
- **Phosphor Yellow (`#f2e618`):** Hero display headline, pipeline step numerals/titles, primary CTA (`GET STARTED >`), and inverse feature callout (`WHY ONE INSPECTABLE XML TREE`).
- **Phosphor Cyan (`#1ee2ea` / `#35c9d5`):** Page index indicator (`P100 INDEX`), section headers (`P200 PIPELINE`, `P300 INSIDE A WORKING PAGE`, `P400 ARCHITECTURE & NOTES`), column labels, pipeline arrows (`-->>`), and XML tag syntax highlighting.
- **Broadcast Blue (`#0838cb`):** Masthead navigation bar, footer band, and `HANDBOOK` Fastext key.
- **Fastext Key Primaries:** Red (`#f72a28` — `ATLAS` & `REVEAL / XML` ticket border `#bf3938`), Green (`#39ed2a` — `FOLIO` & `200 OK` status badge), Yellow (`#f2e618` — `CONSOLE`), Cyan (`#1ee2ea` — `READER`), Blue (`#0838cb` — `HANDBOOK`, label `#eb5cff` magenta).
- **Published Result Paper (`#f8f8f8` / `#ffffff`):** High-contrast light specimen inset inside the `PUBLISHED RESULT` cell so rendered CommonMark HTML stands out unmistakably from raw Markdown and XML.
- **Hairline Rules (`#2e5960`):** 1px–2px structural borders separating pipeline bands, specimen columns, and table/accordion cells.

## Typography

All fonts are self-hosted in `XaoOfficialSite/public/assets/fonts/` (`allow_network = false`):

- **Display (`Jersey 10`, `400`):** Pixel-bitmap lettering for `.r-hero-headline` and pipeline numerals (`01`, `02`, `03`), paired with `font-variant-ligatures: none`.
- **Condensed Subheadings (`Barlow Condensed`, `700`):** Uppercase section titles, Fastext key labels, and pipeline step headings.
- **Body & Code (`JetBrains Mono`, `400` / `700`):** Monospace prose, navigation links, Markdown source, tokenized XML display (`pre.xml-tokens`), and technical copy with `font-variant-ligatures: none`.
- **Fallback / Teletext Alt (`Freeman`, `News Cycle`, `VT323`):** Bundled locally for crisp tabular/teletext accents where needed.

## Layout

- **Shell:** `.teletext-shell` (`max-width: 1376px`, centered, `1px` cyan-dim frame) divided into `.teletext-first-screen` (`min-height: 768px` at desktop) and below-the-fold `P400 ARCHITECTURE & NOTES`.
- **First Screen:**
  1. **Masthead:** `XAO` pixel-mosaic plate (`public/assets/plates/xao-logo.png`, `616x236`) + right-aligned status (`P100 INDEX · PHP / PHC + XSLT 3.0`) + full-width `#0838cb` nav bar (`GET STARTED`, `READ THE DOCS`, `SOURCE`, `XML / XSLT ENGINE`).
  2. **Hero Band:** Left 2-line display thesis (`FROM MARKDOWN TO A PAGE YOU CAN INSPECT.`); right stacked `REVEAL / XML` ticket (`/xml/example`) + `GET STARTED >` primary CTA.
  3. **P200 Pipeline:** 3-step horizontal flow (`01 AGGREGATE`, `02 ASSEMBLE`, `03 TRANSFORM`) joined by centered `-->>` arrows.
  4. **P300 Inside a Working Page:** Structural XSLT view switcher target controlled by `?theme={atlas|folio|console|reader|handbook}` (`atlas`: 3-column `<dl>`; `folio`: asymmetric `<article>` + `<aside>`; `console`: stacked `<details>` accordions; `reader`: lead specimen + 2-up `<figure>` grid; `handbook`: semantic `<table>`).
  5. **Fastext Bar:** 5 equal-width colored keys (`ATLAS`, `FOLIO`, `CONSOLE`, `READER`, `HANDBOOK`) with `aria-current="true"` underline/indicator on the active view.
- **Responsive (`<= 900px` / `375px–390px`):** Stacks masthead, hero, pipeline steps, and specimen columns vertically; Fastext bar wraps into a 2x2 + full-width `HANDBOOK` grid with zero horizontal overflow.

## Elevation & Depth

- Flat broadcast CRT plane (`box-shadow: none`).
- Depth is communicated strictly via high-contrast value polarity (`#08090a` vs `#f2e618` / `#0838cb` / `#f8f8f8`), `1px–2px` `#2e5960` / `#bf3938` / `#f2e618` borders, and subtle CRT scanlines.

## Shapes

- Strict `0px` border radius everywhere (`border-radius: 0`), reinforcing Teletext cell geometry.

## Components

- **Masthead & Nav Bar:** `.masthead`, `.r-xao-logo`, `.status-cell`, `.nav-bar`, `.nav-links`, `.nav-primary`, `.nav-secondary`.
- **Hero & Reveal Ticket:** `.hero-band`, `.r-hero-headline`, `.reveal-ticket`, `.r-cta-primary` / `.nav-primary`.
- **Pipeline Row:** `.pipeline-band`, `.pipeline-steps`, `.pipeline-step`, `.pipeline-arrow`.
- **Live Example Triad (`P300`):** `.example-band`, `dl.atlas-example`, `article.folio-example`, `div.console-example`, `div.reader-example`, `table.handbook-example`, `pre.xml-tokens` (lossless `<token xml:space="preserve">` spans), `.result-frame` + `.published`.
- **Fastext Bar:** `.views` with `a[href="/?theme=...#example"]` and `[aria-current="true"]`.
- **P400 Architecture & Notes:** 2-column `.notes-grid` (`XML APPLICATION OBJECTS` + `HOW XAO BUILDS A PAGE`), followed by full-width inverse yellow `.extra-section` (`WHY ONE INSPECTABLE XML TREE`) and `#0838cb` `.site-footer`.

## Do's and Don'ts

- **Do** edit all homepage text, labels, pipeline steps, and footer copy in `XaoOfficialSite/content/home.md`.
- **Do** keep `HomeDocument` + `home.xsl` 100% functional without JavaScript and preserve `xml:space="preserve"` on `<token>` nodes in `SiteApp::appendXmlTokens()`.
- **Do** maintain visible keyboard focus outlines (`outline-style` + `outline-width > 0`) on all interactive links and `<summary>` elements.
- **Don't** add client-side `<script>` tags, external font/CDN URLs (`allow_network = false`), or rounded corners.
- **Don't** hardcode user-facing homepage copy in `themes/home.xsl` or concatenate HTML in PHP.
