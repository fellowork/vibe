---
name: html-email
description: Generate compatible, good-looking HTML emails (tables for layout, inline CSS, no JavaScript) for Brevo or any sender. Use when building email templates.
---

# HTML email

Email clients are far behind browsers. To make an HTML email look right in
Gmail, Outlook, and Apple Mail, follow these rules.

## Hard rules

- **Tables for layout.** Use `<table role="presentation">` for structure, not
  `div`/`flex`/`grid`.
- **Inline CSS only.** Put styles on the element (`style="…"`), not in a
  `<style>` block or external file — Gmail strips both.
- **No JavaScript.** It never runs and gets stripped.
- **No external assets that matter.** Images need absolute hosted URLs, but the
  email must still work with images blocked (alt text + a background color).
- **Width ~600px.** Wrap the email in a centered 600px container.
- **Alt text** on every image.

## Skeleton

```html
<!doctype html>
<html>
<body style="margin:0; padding:0; background:#f4f4f4;">
  <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f4f4;">
    <tr>
      <td align="center" style="padding:24px 0;">
        <table role="presentation" width="600" cellpadding="0" cellspacing="0" style="background:#ffffff;">
          <tr>
            <td style="padding:32px; font-family:Arial, Helvetica, sans-serif; color:#333333; font-size:16px; line-height:1.5;">
              <!-- content -->
            </td>
          </tr>
        </table>
      </td>
    </tr>
  </table>
</body>
</html>
```

## Styling notes

- **Fonts:** use web-safe stacks (`Arial, Helvetica, sans-serif`); custom fonts
  are unreliable in email.
- **Buttons:** build them as a table cell with a background color — a styled
  `<a>` alone breaks in Outlook:

```html
<table role="presentation" cellpadding="0" cellspacing="0">
  <tr>
    <td style="border-radius:6px; background:#2563eb;">
      <a href="https://…" style="display:inline-block; padding:12px 24px; color:#ffffff; text-decoration:none; font-weight:bold;">Do the thing</a>
    </td>
  </tr>
</table>
```

- **Colors:** hex values in inline `style`.
- **Spacing:** `padding` on `<td>`, not `margin` (margin is unreliable).

## Responsive

- Use a fluid width — inner table `width="100%"` with a `max-width:600px`
  wrapper — so it shrinks on phones. Outlook ignores `max-width`, so the base
  layout must already look fine at 600px.
- Keep it single-column; multi-column layouts break on mobile.

## Always pair with plain text

Send a `textContent` alongside `htmlContent` so non-HTML clients and
accessibility tools have a clean fallback.

## Test

- Test in the major clients (Gmail web/app, Outlook, Apple Mail).
- Keep the "images blocked" experience usable (alt text + sensible background).
