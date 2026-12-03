# Xao Trail Guide

Two fictional walks demonstrate Xao Content Callbacks. Open the Tunnel Loop to see its packing list and the stops requiring light, then choose Meadow Walk to see a trail with no listed equipment. **Inspect XML** shows the actual aggregate that drives the page.

## Run locally

With PHC and Xao as sibling checkouts of this repository, run from this directory:

```sh
../../PHC/target/release/phc serve phc.toml
```

Open `http://127.0.0.1:8084/`. Use Xao [bd04369 or later](https://github.com/ndx-au/Xao/commit/bd04369f8ebf51a451e7e888f2c0c8ceca244243) and PHC with native XSLT enabled. For another Xao checkout set `XAO_ROOT` and adjust the Xao source entry in `sandbox.allowed_roots`. The smoke script accepts `PHC_BIN`, `XAO_ROOT`, and `TRAIL_SMOKE_PORT`.

## Follow the callbacks

1. [TrailApp](src/TrailApp.php) selects the route's trusted XML fragments and imports each root into a fresh document with `ndImportNode()`.
2. `onElement('gear', ... , 'urn:xao:trail')` adds a checklist reference to each gear mention. The [collector](src/PackingList.php) groups mentions by item and stop. The archive namespace in the quarry fragment provides a same-local-name control.
3. `onXPath('//t:stop[t:gear[@id="lamp"]]', ...)` marks the two tunnel stops. Both handlers run in one explicit pass after all imports.
4. The collector appends its packing-list XML. The [stylesheet](themes/trail.xsl) renders the overview, stop notes and bidirectional links from that single document. Both route views also have a public XML endpoint, for example `/xml/tunnel-loop`.

## Interface contract

The shared masthead links to both trails and identifies the current walk. Readers can jump from the overview to a note, follow its gear mention to the packing list, or return to each stop requiring that item. Every link works with a keyboard and JavaScript disabled. Meadow Walk displays the empty packing-list state. The XSLT uses the [Stitch design](DESIGN.md) for both pages.

## Verify

```sh
./scripts/smoke-serve.sh
```

The suite runs PHC's static check, a PHP callback and routing test, then XML and HTML assertions for both routes under isolate and single-worker serving. The sequential requests check request isolation and retain the foreign-namespace control.
