# Official site home

A developer arriving at `/` can learn how Xao turns Markdown and other sources into one XML document and renders it with XSLT. The home page introduces the flow in reading order and has one descriptive page title and main heading.

| Visible control | Destination |
| --- | --- |
| Xao home | Official home on the current origin |
| Get started | Getting Started on the configured XaoDocs origin |
| Read the docs | Documentation index on the configured XaoDocs origin |
| Source | The public ndx-au/Xao repository |

Each docs page retains its own title and a visible link to the official site. Origins come from server configuration. Unknown local paths return 404. The page works without JavaScript at narrow and desktop widths, with visible keyboard focus and a skip link. Native browser navigation handles history and destination availability. The source repository owns its external interface.

Stitch establishes the visual language. The example applies the same design language to inspection and alternate reading views.

## Inspectable example

At the example section of the home page, a reader can compare the source Markdown, parsed XML, and published paragraph, then open the example-only XML endpoint. Each reading-view link returns to that section and identifies the active view. Atlas groups stages in a definition list, Folio leads with the result and puts manuscript details in an aside, Console offers native disclosures, Reader captions its code figures, and Handbook presents a reference table. All controls work by keyboard with scripts disabled. Unknown views return HTTP 400.
