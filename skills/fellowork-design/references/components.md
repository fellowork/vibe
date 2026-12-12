# Component catalog

Each component has a description (purpose / dynamic / variants) — read it in
Figma.

## Basis (02 · Basis)

- **button** — Kind: Primary | Booking | Outline | Link · Size: Large 48px |
  Small 36px · Hover/Disabled as CSS.
- **input** — State: Default | Focus | Filled | Error.
- **checkbox** — State: On | Off.
- **alert** — Tone: Info | Success | Warning | Error.
- **badge** — Tone: Accent | Neutral | Success.
- **icon** — Name (20px, stroke 1.6, `currentColor`).
- **logo** — Theme: On dark | On light | Brand.
- **contact-row** — Action: Mail (`mailto:`) | Phone (`tel:`).
- **date-badge** · **disclosure** (State: Closed | Open) · **calendar** ·
  **calendar-day** · **time-slot** · **chip** · **segmented-control** ·
  **progress** · **stages** · **scroll-hint** · **trust-note** ·
  **trigger-reason** · **advisor-header** · **next-step-item**.

## Cards (03 · Karten)

login-card · booking-card · appointment-card · contact-card · documents-card ·
document-row · documents-remove-dialog · meeting-item · message-card ·
hypothesis-card · booking-hint · nda-card · company-details-card ·
next-steps-card.

## Sections (04 · Abschnitte)

hook · login-hook · sales-pitch · fellowork-profile · booking · recap-hero ·
appointment · history · about · contact · login · privacy-notice.

## Page frames (05 · Seitenrahmen)

site-header · portal-header · site-footer · sticky-contact.

## Email (06 · E-Mail)

mail-button · mail-signature.

## Patterns

- Building blocks contain only placeholders; never detach, no custom colors or
  fonts.
- Advisor content as a prop (`advisor`) from customer data; build each
  component once, all three advisors must work.
- Variants (State, Step, Theme) are props/state in code.
- Photos: square (56px, radius 14) in advisor-header; round with a red ring
  only in sticky-contact.
