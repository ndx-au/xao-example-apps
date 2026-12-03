## Brand & Style

This design system establishes a tactile, correspondence-inspired visual language for Xao Mail Forms, a no-JavaScript contact enquiry experience. It is designed for senders who value clarity, permanence, and quiet intentionality—treating digital enquiry not as a transactional web form, but as a composed letter.

The aesthetic draws from **Minimalism** and **Tactile / Skeuomorphic** print traditions, translating physical stationery into a restrained, high-contrast digital surface. Generous whitespace acts as the margins of an archival sheet, while crisp letterpress-inspired typography and hairline rules establish structure without visual noise. There are no decorative badges, floating pills, or gratuitous flourishes; every element earns its place through utility and typographic poise.

## Layout & Spacing

The layout uses a **Fixed Grid** centered within the viewport, constrained to a comfortable reading and writing measure (maximum 640px–720px for the primary correspondence sheet). This prevents form fields from stretching awkwardly across ultra-wide monitors and reinforces the proportions of a physical letter.

- **Mobile (< 640px):** Single-column flow with `1.5rem` outer margins. All form fields stack vertically with `1.5rem` (`space-lg`) between field groups.
- **Tablet & Desktop (>= 640px):** Maintains the centered single-column sheet, expanding outer canvas breathing room while keeping internal form gutters at `1.5rem` (`gutter`). Related short fields (such as First Name and Last Name, or Email and Subject) may sit side-by-side in a two-column split separated by `1.5rem` (`gutter`).

Generous vertical rhythm (`space-xl` between major form sections and before the submission block) ensures the page never feels crowded.

## Elevation & Depth

Hierarchy is conveyed through **Low-contrast outlines** and subtle tonal shifts rather than drop shadows or floating cards. The primary form container rests directly on the archival paper background (`#FAF8F5`) or is gently bounded by a `1px` hairline stationery border (`#E7E2DA`).

Interactive focus states do not rely on heavy blurred glows; instead, they sharpen the border to crisp letterpress ink (`#1C1917`) or wax-seal burgundy (`#9A3412`) with a clean, high-contrast `2px` outline for keyboard accessibility.

## Components

- **Buttons:** Primary submission buttons use the wax-seal burgundy/terracotta (`#9A3412`) fill with crisp archival paper text (`#FAF8F5`), `0.25rem` corner radius, and generous horizontal padding (`space-lg`). Hover and active states darken the fill slightly without relying on JavaScript animations. Secondary actions (such as "Clear Form") use a transparent background with a `1px` `#E7E2DA` hairline border and `#1C1917` text.
- **Input Fields & Textareas:** Styled as tactile paper fields with a `#FAF8F5` or subtly lighter `#FFFFFF` surface, `1px` `#E7E2DA` border, and `0.25rem` radius. Labels sit directly above the input in `Courier Prime` (`label-md`), never as floating placeholders, ensuring constant visibility and no-JS reliability. Focus states transition the border to `#9A3412` with a clear `2px` offset focus ring.
- **Checkboxes & Radio Buttons:** Native-compatible, custom-styled square (`0.25rem` radius) or circular controls with `1px` `#57534E` borders. Checked states fill with `#9A3412` and a crisp `#FAF8F5` checkmark or dot, maintaining large, accessible click targets.
- **Cards & Form Containers:** Rather than elevated cards, form sections are grouped using `1px` `#E7E2DA` horizontal hairline rules or a single bordered sheet container with `space-xl` internal padding.
- **Chips & Lists:** Avoid decorative chips or status badges. If enquiry categories or attachments are listed, render them as clean, structured rows separated by `1px` `#E7E2DA` dividers with `Courier Prime` metadata aligned to the right.
