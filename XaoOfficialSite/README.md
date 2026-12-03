# Xao official site

The project home brings Markdown into one Xao document and renders it with XSLT 3.0 on PHC. XaoDocs runs as a separate app. The published destinations are `https://xao.ndx.au/` and `https://docs.xao.ndx.au/`.

With sibling Xao and PHC checkouts, run each command from its indicated application directory in a separate terminal.

```sh
cd XaoDocs
XAO_SITE_URL=http://127.0.0.1:8081 ../../PHC/target/release/phc serve phc.toml
```

```sh
cd XaoOfficialSite
XAO_DOCS_URL=http://127.0.0.1:8080 ../../PHC/target/release/phc serve phc.toml
```

Open `http://127.0.0.1:8081/`. Get started opens the guide and Read the docs opens the documentation index. The docs footer links back to the official site. Both URL settings accept HTTP or HTTPS origins.

Run `./scripts/smoke-serve.sh` from this directory for PHC static, unit and live isolate/worker checks. Set `PHC_BIN` to select a PHC executable and `XAO_ROOT` to select another Xao checkout. Update `sandbox.allowed_roots` to include the alternate checkout's source directory when serving.

## Inspect the home page example

Open the **Inside a working page** section. The same [Markdown file](content/example.md) supplies the published paragraph, its source listing, and the CommonMark tree at `/xml/example`. Select Atlas, Folio, Console, Reader, or Handbook to change how those stages are arranged. Every reading-view link keeps the example in view and works without JavaScript. The smoke suite uses Python 3's standard library to compare all five rendered responses with the XML and source.

## Qualify the release candidate

Start both local servers as shown above. The home page advertises `https://xao.ndx.au/` as its canonical URL. The documentation index advertises `https://docs.xao.ndx.au/`, and each guide advertises its own `/doc/{slug}` URL there. Reading views share their document's canonical URL.

From the repository root, run the PHC suites and the keyboard journey:

```bash
XaoDocs/scripts/smoke-serve.sh
XaoOfficialSite/scripts/smoke-serve.sh
node XaoOfficialSite/scripts/qualify-site.cjs
```

The browser check uses Playwright with Chromium installed on the development machine. For an isolated installation, use `npm install --prefix /tmp/xao-qa playwright`, run `/tmp/xao-qa/node_modules/.bin/playwright install chromium`, then set `NODE_PATH=/tmp/xao-qa/node_modules` for the Node command. Set `SITE_URL` and `DOCS_URL` when the servers use other ports, with matching origins in their PHC environment settings.

The browser disables JavaScript and uses Tab and Enter to visit the getting-started guide, return home, and open the documentation index at 375px and 1440px. It checks focus, titles, page width, and canonical links across all five reading views. The smoke suites exercise the XML endpoints and cross-request isolation in isolate and worker modes.

## Render cache

The homepage caches each reading view and documentation origin separately. The public XML example has one shared representation. Both use the Xao page cache with a 60-second default TTL. Configure an app-private writable directory with `XAO_CACHE_DIR` and list it in the PHC sandbox roots. Set `XAO_CACHE_TTL=0` to render every request.
