## Brand & Style

This design system is built for an editorial, JavaScript-free open-source developer documentation site and project home. The target audience consists of systems programmers, XML/XSLT architects, and backend engineers who value clarity, precision, and zero-bloat performance. The emotional response should be one of quiet authority, intellectual rigor, and effortless readability—reminiscent of classic technical monographs and printed reference manuals.

The aesthetic is rooted in **Editorial Minimalism**:
- **Generous Whitespace & Narrow Measure:** Content is constrained to an optimal reading width to reduce eye strain and emphasize typographic rhythm.
- **Zero Decorative Bloat:** No gradients, no drop shadows, noJavaScript-dependent animations, and no ornamental chrome. Every visual element serves a structural or navigational purpose.
- **Paper-and-Ink Contrast:** Warm off-white paper paired with deep charcoal ink creates a tactile, high-contrast reading experience that feels timeless and authoritative.

## Layout & Spacing

The layout uses a **Fixed Single-Column Reading Grid** centered within the viewport, optimized for long-form technical comprehension without visual distractions.

- **Reading Measure:** The primary content container is constrained to a maximum width of `760px` (within the 720px–800px target), ensuring an optimal 65–75 characters per line.
- **Vertical Rhythm:** Generous vertical spacing (`space-lg` and `space-xl`) separates major documentation sections, while tighter spacing (`space-xs` and `space-sm`) groups related metadata, code captions, and list items.
- **Responsive Adaptation:**
  - **Mobile (`< 640px`):** Outer canvas margins (`margin`) remain `1.5rem` (24px) to prevent text from touching screen edges. Multi-column metadata or footer rows stack vertically with `space-md` gaps.
  - **Tablet & Desktop (`>= 640px`):** The `760px` container centers automatically with generous, balanced whitespace on either side. Horizontal navigation and inline metadata align cleanly along the baseline.

## Elevation & Depth

This design system rejects drop shadows, blurs, and artificial 3D depth in favor of **Low-Contrast Outlines** and flat, paper-like layering.

- **Hairline Borders:** Structural separation—such as between the header and body, around code blocks, or between table rows—is achieved exclusively using `1px solid #E2E0D8` hairline borders.
- **Subtle Surface Shifts:** When a container requires slight differentiation from the `#FAF9F6` paper background (such as `<pre>` code blocks or callout boxes), use a minimal tonal shift (e.g., `#F3F1EC`) paired with a `1px solid #E2E0D8` border.
- **Focus States:** Keyboard focus is indicated by a crisp `2px solid #1E3A8A` outline with a `2px` offset, ensuring immediate accessibility without JavaScript.

## Components

All components are designed to function natively with semantic HTML and CSS—requiring zero JavaScript.

- **Buttons & Action Links:**
  - Primary actions use `#1E3A8A` background with `#FAF9F6` text, `0.25rem` border radius, and `space-sm` vertical / `space-md` horizontal padding.
  - Secondary actions use a transparent background, `1px solid #E2E0D8` border, and `#141413` text, shifting border color to `#1E3A8A` on hover.
- **Code Blocks & Inline Code:**
  - Inline XML/XSLT/PHC terms use `JetBrains Mono` at `0.9em`, subtle `#F3F1EC` background, `0.25rem` radius, and `0.15rem 0.35rem` padding.
  - Multi-line `<pre>` blocks use `#F3F1EC` background, `1px solid #E2E0D8` border, `0.25rem` radius, `space-md` padding, and horizontal scroll (`overflow-x: auto`) on narrow viewports.
- **Callout & Note Cards:**
  - Flat containers with `#F3F1EC` background, `1px solid #E2E0D8` border, and a `3px` left accent border (`#1E3A8A` for technical notes, `#B45309` for warnings/deprecations).
- **Chips & Version Tags:**
  - Compact `label-sm` monospace badges with `1px solid #E2E0D8` border, `#52524E` text, and `0.25rem` radius.
- **Lists & Tables:**
  - Unordered and ordered lists use generous `space-sm` vertical gaps between items.
  - Tables use full-width layout with `1px solid #E2E0D8` horizontal row dividers, `space-sm` cell padding, and `label-md` uppercase headers.
- **Input Fields, Checkboxes & Radio Buttons:**
  - Native HTML inputs styled with `1px solid #E2E0D8` borders, `#FAF9F6` background, `0.25rem` radius, and `accent-color: #1E3A8A` for checkboxes and radios.
