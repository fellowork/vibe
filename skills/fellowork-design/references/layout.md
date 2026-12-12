# Layout, spacing, radii, shadows, motion

## Breakpoints & margins

- Desktop: width 1440, content max 1120, margin 160.
- Mobile: width 390, margin 20.
- Fluid between 390 and 1440; agree on the breakpoint with the team.
- Mobile: columns stack vertically.

## Spacing

Scale `space/4 … space/96` (steps of 4). As CSS variables, e.g.
`--fw-space-16`.

## Radii

| Name | Value |
|---|---|
| sm | 8 |
| button | 10 |
| input | 12 |
| md | 14 |
| panel | 16 |
| media | 18 |
| card-compact | 20 |
| card | 28 |

## Shadows

| Name | CSS |
|---|---|
| Elevation/Card | `0 16px 40px -20px rgba(34, 43, 54, 0.22)` |
| Elevation/Soft | `0 16px 40px -24px rgba(33, 43, 54, 0.12)` |

## Motion

- Duration 200–900 ms.
- Curves: `ease`, `ease-in-out`, `cubic-bezier(0.22, 1, 0.36, 1)`.
- Disable entirely under `prefers-reduced-motion`.
