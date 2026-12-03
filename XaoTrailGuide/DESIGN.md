---
name: Xao Trail Guide
colors:
  surface: '#fbf9f4'
  surface-dim: '#dbdad5'
  surface-bright: '#fbf9f4'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f5f3ee'
  surface-container: '#f0eee9'
  surface-container-high: '#eae8e3'
  surface-container-highest: '#e4e2dd'
  on-surface: '#1b1c19'
  on-surface-variant: '#414942'
  inverse-surface: '#30312e'
  inverse-on-surface: '#f2f1ec'
  outline: '#717972'
  outline-variant: '#c1c8c0'
  surface-tint: '#3e674c'
  primary: '#133d25'
  on-primary: '#ffffff'
  primary-container: '#2b543a'
  on-primary-container: '#9ac7a6'
  inverse-primary: '#a4d1b0'
  secondary: '#994700'
  on-secondary: '#ffffff'
  secondary-container: '#fd934c'
  on-secondary-container: '#6c3000'
  tertiary: '#2d382f'
  on-tertiary: '#ffffff'
  tertiary-container: '#434f45'
  on-tertiary-container: '#b3c0b4'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#bfeecb'
  primary-fixed-dim: '#a4d1b0'
  on-primary-fixed: '#00210f'
  on-primary-fixed-variant: '#264f35'
  secondary-fixed: '#ffdbc8'
  secondary-fixed-dim: '#ffb68b'
  on-secondary-fixed: '#321300'
  on-secondary-fixed-variant: '#753400'
  tertiary-fixed: '#d9e6d9'
  tertiary-fixed-dim: '#bdcabd'
  on-tertiary-fixed: '#131e16'
  on-tertiary-fixed-variant: '#3e4a40'
  background: '#fbf9f4'
  on-background: '#1b1c19'
  surface-variant: '#e4e2dd'
typography:
  headline-lg:
    fontFamily: Newsreader
    fontSize: 40px
    fontWeight: '600'
    lineHeight: 48px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Newsreader
    fontSize: 30px
    fontWeight: '600'
    lineHeight: 36px
    letterSpacing: -0.015em
  headline-md:
    fontFamily: Newsreader
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 34px
    letterSpacing: -0.01em
  headline-sm:
    fontFamily: Newsreader
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 26px
  body-lg:
    fontFamily: Source Sans 3
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Source Sans 3
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-sm:
    fontFamily: Source Sans 3
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Source Sans 3
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.02em
  label-mono:
    fontFamily: JetBrains Mono
    fontSize: 13px
    fontWeight: '500'
    lineHeight: 18px
    letterSpacing: 0.03em
  label-sm:
    fontFamily: JetBrains Mono
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 16px
    letterSpacing: 0.05em
rounded:
  sm: 0.125rem
  DEFAULT: 0.25rem
  md: 0.375rem
  lg: 0.5rem
  xl: 0.75rem
  full: 9999px
spacing:
  gutter: 1.5rem
  margin: 1.5rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 1rem
  space-lg: 1.5rem
  space-xl: 2.5rem
---

## Brand & Style

This design system establishes a contemporary printed trail field guide aesthetic for Xao Trail Guide. Designed for hikers, trail runners, and outdoor navigators, the interface evokes the tactile reliability of a well-crafted pocket field manual—calm, authoritative, and effortless to scan in bright daylight or under a headlamp.

The visual style blends **Minimalism** with **Editorial Print** conventions: generous parchment whitespace, crisp hairline rules, high-contrast ink typography, and zero-JS static structural clarity. Every element serves navigation and comprehension without decorative clutter.

## Colors

The palette is anchored in natural, high-contrast print tones that reduce glare outdoors and maintain legibility:

- **Background / Paper (`#F7F5F0`)**: Warm off-white parchment surface that serves as the primary canvas.
- **Primary Ink (`#1C241E`)**: Deep forest ink for primary headings, body copy, and high-contrast interactive states.
- **Secondary Ink (`#525E54`)**: Muted moss/slate for supporting metadata, captions, and secondary labels.
- **Hairline Border (`#D8D3C8`)**: Crisp, low-contrast warm stone rule for dividers, table borders, and card outlines.
- **Primary Accent (`#2B543A`)**: Forest green used for primary actions, active route indicators, and interactive links.
- **Warning Accent (`#B85D19`)**: Warm amber/ochre reserved strictly for headlamp/light requirements, trail advisories, and caution callouts.

All interactive elements must display a high-contrast, accessible focus ring (`2px solid #2B543A` with a `2px` offset on `#F7F5F0`) to ensure keyboard and assistive-technology navigability.

## Typography

The typographic hierarchy pairs **Newsreader** for editorial headings with **Source Sans 3** for clean, legible body copy and **JetBrains Mono** for technical trail data.

- **Headlines (`Newsreader`)**: Used for trail names, section headers, and editorial introductions. On mobile viewports, `headline-lg` scales down to `headline-lg-mobile` (`30px`) to preserve line balance.
- **Body (`Source Sans 3`)**: Optimized for long-form route descriptions and safety notes with generous line height (`1.5x`).
- **Tabular & Stop Markers (`JetBrains Mono`)**: Applied to trail distances, elevation gains, milepost/stop markers, and coordinate data. Always enable `font-variant-numeric: tabular-nums` so columns of distances and times align vertically.

## Layout & Spacing

The layout uses a **Fixed Grid** (max-width `1040px`, centered) inspired by printed field guides and static HTML/CSS documents.

- **Desktop (`>= 1024px`)**: A 12-column grid with `24px` (`1.5rem`) gutters and `24px` outer margins. Primary trail narratives span 8 columns, while quick-reference metadata, stop lists, and warning callouts occupy a 4-column sidebar.
- **Tablet (`768px – 1023px`)**: Collapses to an 8-column grid with `24px` gutters. The sidebar stacks cleanly above or below the main narrative.
- **Mobile (`< 768px`)**: Single-column flow with `16px` (`1rem`) outer margins and `16px` vertical gaps between stacked sections.

Spacing follows a disciplined `4px` (`0.25rem`) base rhythm, prioritizing generous breathing room (`space-xl`) between major trail segments and compact, scannable spacing (`space-xs`, `space-sm`) within data tables and stop markers.

## Elevation & Depth

This design system relies on **Low-Contrast Outlines** rather than drop shadows or glassmorphism, maintaining a flat, print-authentic surface.

- **Hairline Rules**: Structural hierarchy is communicated through `1px solid #D8D3C8` borders separating trail segments, tables, and callout boxes.
- **Tonal Contrast**: Subtle surface differentiation is achieved by pairing the `#F7F5F0` parchment canvas with slightly recessed `#EFECE4` containers for inset maps, elevation profiles, and warning banners—never using heavy shadows.

## Shapes

The shape language is **Soft (`1`)**, using subtle `0.25rem` (`4px`) corner radii on buttons, badges, and callout containers. This slight softening prevents harsh digital edges while preserving the crisp, rectangular precision of a printed field guide.

## Components

- **Buttons**: Primary actions use `#2B543A` fill with `#F7F5F0` text and `0.25rem` radius. Secondary actions use a `1px solid #D8D3C8` outline on `#F7F5F0` with `#1C241E` text. No drop shadows; hover states darken the border or fill by 10%.
- **Chips & Stop Markers**: Compact `JetBrains Mono` badges (`label-sm`) with `1px solid #D8D3C8` borders. Headlamp/light requirement chips use `#B85D19` text and border on a `#FDF6F0` tint.
- **Lists & Trail Logs**: Structured with `1px solid #D8D3C8` horizontal dividers between items. Each row pairs a `JetBrains Mono` distance/stop marker on the left with `Source Sans 3` description on the right.
- **Checkboxes & Radio Buttons**: Crisp `1px solid #525E54` square or circular controls with `0.25rem` radius for checkboxes, filling with `#2B543A` when selected.
- **Input Fields**: Flat `#F7F5F0` background, `1px solid #D8D3C8` border, `0.25rem` radius, and `Source Sans 3` `16px` text. Focus state applies a `2px solid #2B543A` ring.
- **Cards & Warning Callouts**: Flat containers with `1px solid #D8D3C8` borders and `space-md` (`1rem`) internal padding. Headlamp/light warning callouts use a `3px solid #B85D19` left accent border on a subtle warm tint.