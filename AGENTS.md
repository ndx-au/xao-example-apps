# Agent workflow

## Start or resume

Read the local product requirements document (PRD), [roadmap](ROADMAP.md), relevant decisions and recent [.progress](.progress/README.md) entries. Check the working tree, branch and destination repository. For an active phase, fetch the mapped issues and comments before choosing work. Use the PRD for product intent, the roadmap for scope and gates, GitHub issues for execution state and dotProgress for history.

## Plan the product and enter a phase

1. Translate the PRD into milestones with user outcomes and qualification criteria. Give phases stable IDs starting at P00. Record each phase's dependencies, scope, entry conditions and measurable integrated exit gates. Track setup as General work until real milestones exist.
2. At phase entry, verify prerequisites and search open and closed issues for existing work or regressions. Compose all known slices for this phase. Size each around one independently verifiable outcome. Keep later phases at roadmap level.
3. Create one issue per slice before implementation. Use the [workslice template](.github/ISSUE_TEMPLATE/workslice.md). Map each Pnn-Snn ID, issue link and dependency in the roadmap. Assign every phase deliverable and integrated gate to a slice. Make external qualification explicit at the milestone where it is needed.
4. Reconcile state and select the earliest unblocked slice. After each verified result, refine remaining issues. Preserve IDs and history. Document scope changes, rationale and replacement mappings in the roadmap and affected issues.

## Implement and verify

Read the issue body, full comments, dependencies and acceptance criteria. Keep one writer per slice. Use separate branches and worktrees for explicitly concurrent work. Preserve unrelated edits. Record consequential architecture decisions and their rationale under `docs/decisions/` as they arise.

Exercise the normal user or system entry point at the final implementation revision. Run the project's relevant build, test and lint checks, then test each acceptance criterion, including applicable failure, recovery and regression paths. Reproduce review findings and record how they were resolved.

On the issue, record the tested revision, environment, inputs, exact commands or steps, expected and observed results for each criterion, and artifact links. Keep the issue open while any criterion is unverified or an in-scope defect remains. Use ordinary issue references until verification passes, then close as completed. Reopen a regressed slice, attach the reproduction and reconcile the affected phase.

## Verify phase gates

- For each check used to decide whether a phase can pass, identify a plausible defect the check could miss. Run a known-bad control through the same check and record the expected and observed failure alongside the passing case. For example, start a recovery test from a verified failed state and confirm that skipping recovery makes the check fail.
- For quantitative claims, record the workload, environment, measurement method and stages covered. Reserve end-to-end claims for measurements through the full entry point.
- At phase exit, have a reviewer independent of the implementation rerun the decisive checks at the recorded revision and challenge the fixtures and thresholds. Record which results support the phase decision and link outstanding qualifications to their owning slices.

## Reconcile the roadmap state

Create tracked `ROADMAP.state.json` once the first real issue mappings exist. Refresh at phase entry or resume, after issue transitions and before reporting phase completion.

- Fetch every mapped issue's state, state reason, update time and relevant comments from the destination repository. Record schema version, repository, UTC reconciliation time, roadmap content hash, phases, required slices, issue numbers/URLs, observed state and verification or blocking evidence links.
- Flag missing mappings, closures lacking evidence and closures as not planned. An unmapped phase is unplanned. A phase is complete only when every required slice is closed as completed with evidence, in-scope defects are resolved and integrated phase acceptance passes.
- On an incomplete fetch, retain the last successful snapshot, report that it is stale and retry. Use live issues to resolve discrepancies. Publish a refreshed snapshot only after a complete fetch.

## Handover and publication

For partial work or an editor switch, leave an issue comment with branch/worktree, base and tested revisions, uncommitted paths, evidence so far, outstanding criteria and the exact next action. Include reproduction, impact and logs for defects. Distinguish hypotheses from findings and link follow-up evidence for resolved concerns. The incoming writer rereads the issue and checks the worktree before resuming.

At slice completion, inspect staged changes and publish scoped implementation, checks, documentation, derived state and progress under the repository's branch and PR policy. Keep the tested revision in the issue when a later commit records closure. Rerun affected checks after code changes. Confirm the remote revision. On publication failure retain local commits and report the error and recovery action.

For agent commits and tags, use the default shell's NDX Agent identity (`agents@ndx.video`) and its configured SSH signing key. Preserve signing and identity settings. Verify the author, committer and signature before pushing. Respect branch protection and shared history.

End a handover or completion summary with the next eligible slice and rationale, the action needed to unblock it, or the next phase-entry step. Create a harness phase goal only on explicit request. Its completion requires all mapped slices and integrated gates.

## Record one session in dotProgress

Append exactly one entry for each meaningful session, including partial work, decisions and reversals. The [dotProgress specification](.progress/README.md) governs naming, frontmatter and entry content. Use its full entry template and link the relevant issues and revisions.

- Milestone work uses `.progress/milestone/M###.###.descriptor.md` with a three-digit sequence per milestone, starting at 001.
- General work uses `.progress/general/G######.descriptor.md`. Repairs use `.progress/fixes/F######.descriptor.md`. Each prefix has its own six-digit sequence starting at 000001.
- Scan the relevant counter and take the next number. Keep entries tracked and immutable. Record corrections in a new entry.

## CI runner selection

Default to ephemeral GitHub-hosted runners (for example `ubuntu-latest`) with least-privilege permissions (`contents: read` and `persist-credentials: false`), especially for public repositories and untrusted pull requests. If a developer instantiates a private repository from this template and wants to use private or self-hosted runners, implementing and configuring those runners (routing, access controls, and isolation) is the responsibility of that repository's maintainers per internal operations policy. Use the manual [CI runner check](.github/workflows/ci.yml) to verify runner assignment.

## Project standards for xao-example-apps

This public repository is a showcase and recipe book of reference applications built with **[Xao](https://github.com/ndx-au/Xao)** ([xao.ndx.au](https://xao.ndx.au)) on the **[PHC](https://github.com/ndx-au/PHC)** Rust application server.

### Repository Layout & Role

- One self-contained example application per top-level directory (e.g. `XaoDocs/`).
- **`XaoDocs/`** is the flagship flat-file Markdown + XSLT 3.0 CMS and also serves as the canonical home of Xao's own `v1.0` documentation (`XaoDocs/content/*.md`).
- Assume `PHC`, `Xao`, and `xao-example-apps` are sibling directories by default, while supporting `XAO_ROOT` and `PHC_BIN` environment overrides.

### Core Architectural Invariants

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
5. **Worker & preload safety (`phc serve`):**
   - Request handlers and application services must hold zero mutable static or global per-request state.
   - Preloaded autoload files (`[code] preload = ["src/autoload.php"]`) must register **named global autoload functions** guarded by `function_exists()` and a sentinel constant, with **zero top-level variables or `require_once` calls outside functions**.
   - Anchor filesystem paths to `dirname(__DIR__)` rather than `getcwd()` (which can differ between `phc run` and `phc serve` workers).

### PHC `xee-xslt` & CommonMark Authoring Rules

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

### Security Standards (Fail Closed)

- **`phc.toml` defaults:** Keep `allow_network = false`, `allow_file_databases = false` (enable only when an example uses SQLite PDO), and `display_errors = "0"`. List all readable directories explicitly in `sandbox.allowed_roots` (including `../../Xao/src`).
- **Path & slug containment:** Validate slugs with `Xao\App\SlugValidator::validate()` and verify `realpath()` containment inside content/theme roots (`403` on traversal/separators, `400` on invalid slug/theme, `404` on missing document).
- **Safe Markdown rendering:** Keep `unsafe_html = false` when calling `phc_markdown_to_dom()` / `phc_markdown_to_xml()`.
- **No leaked internals:** Never enable unauthenticated `?xao:XML` / `?xao:Text` debug dumps. Public XML inspection routes (such as `/xml/{slug}`) must expose only safe document XML with zero host paths, secrets, or environment variables.

### Verification & Repository Hygiene

- Every example application directory must include:
  - `README.md` and `phc.toml`
  - `tests/*_test.php` covering happy paths, structural DOM assertions, and known-bad security controls (traversal, invalid slugs, XSS stripping)
  - `scripts/smoke-serve.sh` running `phc check` (staging app files alongside `Xao/src`), `phc check --config phc.toml`, `phc run` unit tests, and live `phc serve` smoke tests in **both** `checked` and `immutable` preloaded modes (including cross-request state isolation checks)
- **Public repo hygiene:** This repository is public. Never commit host-local configs, private hostnames, Tailscale/LAN IPs, tokens, or machine-specific paths.
