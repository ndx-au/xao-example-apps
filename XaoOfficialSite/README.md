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
