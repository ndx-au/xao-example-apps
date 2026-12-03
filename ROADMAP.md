# Roadmap

This is an ongoing roadmap for the Xao example applications. Add milestones as new outcomes take shape. Keep phase IDs stable across milestones and map workslices to GitHub issues at phase entry.

## M0 — The official Xao website

**Product brief · revision 2.** Build the official Xao project website at its intended canonical address, `https://xao.ndx.au/`, as a standalone XaoDocs-style application in `./XaoOfficialSite/`. Keep [XaoDocs](XaoDocs/README.md) in `./XaoDocs/` as the documentation application intended for `https://docs.xao.ndx.au/`. A developer arriving for the first time should understand what Xao does, see it working on the page they are reading, and reach a runnable example. Returning users should have a direct route to the documentation and source.

The proposed home page opens with “From Markdown to a page you can inspect.” Follow a small piece of Markdown from its source through the XML tree to the rendered page. Give “Get started” and “Read the docs” the prominent positions. Put a compact “Reading view” control near the article tools so readers can discover the five themes while keeping their place. Refine the visual treatment during implementation.

### P00 — Give the project a front door

**Entry:** Existing XaoDocs pages and five themes pass the application smoke suite.

**Deliver:** Define the functional UI contract for Home, Get started, Docs, and Source. Implement the project home at `/` in XaoOfficialSite. Link Docs and Get started to the separate XaoDocs app using a configurable docs base URL so both journeys work locally before deployment. Give each destination a descriptive title and a visible route back home.

**Exit:** From a fresh visit with JavaScript disabled, a reader can explain Xao's XML-to-XSLT flow from the home page, open the getting-started guide, browse the documentation index, and reach the Xao source repository. Verify the existing document URLs still resolve directly.

**Workslices**

- [P00-S01](https://github.com/ndx-au/xao-example-apps/issues/2) — Give the project a front door. Depends on Phase entry as specified below.
- [P00-S02](https://github.com/ndx-au/xao-example-apps/issues/3) — Independent phase review. Depends on P00-S01.

### P01 — Let readers inspect a working example

**Entry:** P00 navigation and home page are in place.

**Deliver:** Use one short, real example to connect Markdown, its imported XML, and its published result. Link to the safe XML inspection route. Offer the five existing views with native links or form controls.

**Exit:** Compare the displayed example with the served XML. Switch among all five views on the same document with JavaScript disabled. Verify each view renders its own structure, preserves the example content, and exposes a keyboard-accessible way to switch again.

**Workslices**

- [P01-S01](https://github.com/ndx-au/xao-example-apps/issues/8) — Let readers inspect a working example. Depends on P00-S02 (https://github.com/ndx-au/xao-example-apps/issues/3), currently pending independent verification.
- [P01-S02](https://github.com/ndx-au/xao-example-apps/issues/9) — Independent phase review. Depends on P01-S01.

### P02 — Qualify the site for publication

**Entry:** P00 and P01 pass together.

**Deliver:** Check navigation at narrow and wide widths, page titles, keyboard focus, and canonical URLs for the home page and documentation. Theme variants should point to the same canonical document. Record how to run and verify the release candidate locally.

**Milestone exit:** Run both the XaoOfficialSite and XaoDocs smoke suites in isolate and worker modes. Verify direct document links, XML inspection, all five themes, and cross-request isolation. Walk the first-visit journey on a narrow viewport using only the keyboard. Record the tested revision and evidence on the phase issues.

**Workslices**

- [P02-S01](https://github.com/ndx-au/xao-example-apps/issues/10) — Qualify the site for publication. Depends on P01-S02 (https://github.com/ndx-au/xao-example-apps/issues/9), currently pending independent verification.
- [P02-S02](https://github.com/ndx-au/xao-example-apps/issues/11) — Independent phase review. Depends on P02-S01.

## M1 — Contact forms backed by SQLite

### P03 — Route an enquiry to the right mailbox

**Outcome:** A visitor chooses a topic, writes a message, and opens an addressed draft in their mail client. SQLite stores the topic-to-mailbox directory so several forms can share one handler. Ship sample recipients using reserved example addresses. Explain that the visitor sends the message from their mail client.

**Deliver:** Build `./XaoMailForms/` with a seeded SQLite directory. Render the form from aggregated topic XML. On submission, resolve the selected topic server-side and present an encoded mailto link for the draft. Keep message bodies out of the database.

**Milestone exit:** Verify two topics produce drafts addressed to their configured mailboxes. Confirm punctuation, Unicode and line breaks survive encoding, unknown topics produce no draft, and submitted fields cannot add recipients or mail headers. Exercise the form without JavaScript in both PHC modes.

**Workslices**

- [P03-S01](https://github.com/ndx-au/xao-example-apps/issues/4) — Route an enquiry to the right mailbox. Depends on Phase entry as specified below.
- [P03-S02](https://github.com/ndx-au/xao-example-apps/issues/5) — Independent phase review. Depends on P03-S01.

## M2 — Content Callbacks in a trail guide

### P04 — Build a packing list from trail notes

**Outcome:** Open a trail guide assembled from several route fragments. A note about a dark tunnel contributes a headlamp to the packing list. A second tunnel still leaves the reader with one headlamp, linked to both places where it is needed.

**Entry:** Use Xao with [Content Callback support](https://github.com/ndx-au/Xao/commit/bd04369f8ebf51a451e7e888f2c0c8ceca244243). Each request builds a fresh trail document.

**Deliver:** Build `./XaoTrailGuide/`. An author places `<trail:gear id="lamp" stop="east-tunnel"/>` in a stop note. Import the stop fragments with `ndImportNode()` to preserve their namespaces. Register two application handlers:

- `onElement('gear', $collectGear, 'urn:xao:trail')` collects item IDs and source stop IDs for the packing list and adds a checklist reference to each mention.
- `onXPath('//t:stop[t:gear[@id="lamp"]]', $markDarkStop, ['t' => 'urn:xao:trail'])` marks the stops that require a light for the route overview.

Call `processContentCallbacks()` once after all imports. Append the collected packing list to the aggregate, then transform it. Readers can inspect the XML, follow each checklist item back to its stops, and see which stops require light before setting out.

**Milestone exit:** Use two tunnel notes that each mention a headlamp and an open-air stop requiring a different item. Verify two checklist items, both headlamp backlinks, and exactly two light-required stops in the XML and HTML. A same-name gear element in another namespace contributes nothing. A subsequent equipment-free trail produces an empty list and zero light-required stops in both PHC modes.

**Workslices**

- [P04-S01](https://github.com/ndx-au/xao-example-apps/issues/6) — Build a packing list from trail notes. Depends on Xao bd04369 or later with Content Callbacks.
- [P04-S02](https://github.com/ndx-au/xao-example-apps/issues/7) — Independent phase review. Depends on P04-S01.

## Future hosting

A later milestone can provision a production VM running PHC for the example applications, with production Caddy routing each applicable canonical hostname to its app. M0 closes with a locally verified website release candidate. Public cutover belongs to the hosting milestone.
