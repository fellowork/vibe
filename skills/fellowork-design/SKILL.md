---
name: fellowork-design
description: Style and design guide for the fellowork Kundenportal — colors, typography, layout, spacing, radii, shadows, motion, naming, and component patterns. Use when building or styling UI, screens, or components.
---

# fellowork Design Guide

General style and design guide, derived from the fellowork Kundenportal design
system (Figma):

https://www.figma.com/design/FYi6kmqQ49lMQZcYK6BQTQ/00-kundenportal-Design-System

## Principles

- **Tokens instead of raw values** — never hard-code hex/px values; always use
  CSS variables. Prefix `--fw-`, `/` becomes `-`
  (`color/text/primary` → `--fw-text-primary`). In components use only
  semantic `color/…` tokens.
- **Two fonts** — Josefin Sans for headings and large buttons, Open Sans for
  body text and small elements.
- **Variants = props/state** — one component per building block; variants
  (State, Step, Theme, Size) as props/state in code, no component per variant.
- **Device = breakpoint** — Desktop 1440 / Mobile 390 are breakpoints (media
  queries), not a prop.
- **Naming** — layers `snake_case`, components `kebab-case`, variants
  `Property=Value`. Layer name = class/field name in code, component name =
  name of the code component. Do not use the word "section".
- **Language** — the app UI uses the language the user writes in. When the UI
  is German, use the informal "Du" form.
- **Accessibility** — visible focus, WCAG AA contrast, correct ARIA:
  segmented-control = `tablist`, chip/time-slot = `radio`, disclosure = button
  with `aria-expanded`.

## References

Details live in the reference files; consult them when unsure:

- Colors (full palette): `references/colors.md`
- Typography (font sizes, weights): `references/typography.md`
- Layout (breakpoints, spacing, radii, shadows, motion): `references/layout.md`
- Component catalog (basis, cards, sections, page frames): `references/components.md`

