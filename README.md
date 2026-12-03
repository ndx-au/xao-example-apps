# xao-example-apps

A showcase of what is possible with **[Xao](https://github.com/ndx-au/Xao)** ([xao.ndx.au](https://xao.ndx.au)) on the **[PHC](https://github.com/ndx-au/PHC)** Rust application server, and a recipe book on XML conglomeration + XSLT 3.0 implementation patterns.

## Examples

| Application | What to try |
| --- | --- |
| [XaoOfficialSite](XaoOfficialSite/README.md) | Start at the project home and follow the guide into the separately served documentation. |
| [XaoDocs](XaoDocs/README.md) | Read the same documentation through five structural XSLT themes and inspect the XML behind each page. |
| [XaoMailForms](XaoMailForms/README.md) | Choose a topic from a SQLite directory and open a pre-addressed draft in your email client. |
| [XaoTrailGuide](XaoTrailGuide/README.md) | Follow the headlamp entry back to both tunnels and inspect how Content Callbacks built the packing list. |

### [`XaoDocs/`](XaoDocs/README.md) — Flat-File Markdown + Multi-Theme XSLT 3.0 CMS
A flat-file documentation CMS (inspired by Sentinel's `fcms` plane) that serves **Xao's own `v1.0` documentation** directly from 100% Markdown (`XaoDocs/content/*.md`) through PHC's default-on `markdown-xml` (`comrak` CommonMark XML 1.0) and `xsl3` (`xee-xslt` `XSLTProcessor`) extensions — with zero Composer dependencies and `allow_network = false`.

Showcases **five structurally and accessibility-distinct XSLT 3.0 themes** over a single inspectable `<xao-docs>` XML tree (`/xml/{slug}`):
- **Atlas** (`?theme=atlas`) — 3-column reference desk
- **Folio** (`?theme=folio`) — editorial cover spread + XPath 3.1 grouped numbered chapters
- **Console** (`?theme=console`) — dark ops view with telemetry bar + collapsible `<details>` H2 modules
- **Reader** (`?theme=reader`) — WCAG AAA linear screen-reader / cognitive-accessibility edition with upfront summary, inline numbered TOC, `<figure>` code captions, directory after article, and zero JS
- **Handbook** (`?theme=handbook`) — print-ready specification sheet with `<dl>` metadata ledger

## Quickstart

Assuming `PHC`, `Xao`, and `xao-example-apps` are sibling directories (set `XAO_ROOT=/path/to/Xao` and `PHC_BIN=/path/to/phc` if located elsewhere):

```bash
cd XaoDocs
../../PHC/target/release/phc serve phc.toml
```

Then open `http://127.0.0.1:8080/` (switch themes with `?theme=atlas`, `?theme=folio`, `?theme=console`, `?theme=reader`, `?theme=handbook`, and inspect `/xml/index`).

## Verification

```bash
cd XaoDocs
./scripts/smoke-serve.sh
```

This runs `phc check`, `phc run tests/xaodocs_test.php`, and live `phc serve` HTTP smoke tests in both `isolate` and `worker` modes.

## Contributing & Example App Conventions

See [AGENTS.md](AGENTS.md) for the delivery workflow and project standards, including PHC `xee-xslt` authoring rules, security defaults, worker-mode bootstrap requirements, and verification for new example applications.

Use the [roadmap](ROADMAP.md) to plan milestones, phases, and workslices. Record meaningful work in the append-only [dotProgress log](.progress/README.md).

## Attribution

The bundled dotProgress specification and optional agent integration come from upstream revision `64c6d08`. Its MIT notice covers those materials. [Progress specification](.progress/README.md) · [Upstream](https://github.com/ndx-au/dotProgress) · [License](.progress/LICENSE)
