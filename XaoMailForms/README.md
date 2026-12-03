# Xao Mail Forms

This correspondence form reads its topic directory from SQLite and aggregates topic and draft XML into a Xao document. A structural XSLT 3.0 template renders both screens. The visitor selects a topic, writes a message, and opens an addressed draft to review and send in their own email app. The bundled `example.org` mailboxes are demonstration addresses.

## Run

With sibling Xao and PHC checkouts, run from this directory:

```sh
../../PHC/target/release/phc serve phc.toml
```

Open `http://127.0.0.1:8083/`. The app reads the seeded [topic directory](data/topics.sqlite) directly. Each row holds a slug, a user-facing label used as the email subject, and a single trusted mailbox. Several forms may post the same `topic` and `message` fields to the root handler. Incoming fields never override directory recipients or subjects. Message bodies are normalized to CRLF and percent-encoded in the link. The application performs only SELECT queries.

To change the demonstration topics, edit [seed.sql](data/seed.sql) and build a fresh SQLite database from it. Store the resulting database at `data/topics.sqlite` outside the public document root.

## Verify

```sh
./scripts/smoke-serve.sh
```

The script uses Python 3 to exercise both live serving modes, including decoding the actual mailto URI and comparing saved database bytes. Set `PHC_BIN` and `XAO_ROOT` for non-sibling installations. Update `sandbox.allowed_roots` in that case to allow the chosen Xao source directory. Set `XAOMAILFORMS_SMOKE_PORT` to select the local test port.

The [functional contract](design/UI-CONTRACT.md) and [Stitch design](design/DESIGN.md) cover the form and the prepared draft.
