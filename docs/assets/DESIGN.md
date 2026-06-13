# gauntlet Asset Design System

Same discipline as ProximaKit. Every SVG in this directory follows these rules.

## Canvas

Pure black `#000000`, corner radius 28 (logo) / 20 (diagrams). Margins ≥ 24 px.

## Color palette

| Role | Hex | Usage |
|---|---|---|
| Primary text / figures | `#f5f5f7` | Wordmark, node labels, diagram titles |
| Secondary / captions | `#86868b` | Sub-labels, taglines, edge annotations |
| Hairlines | `#2c2c2e` | Structural lines, dividers, inactive edges |
| Inactive nodes | `#48484a` | Dormant gate chevrons, background nodes |
| Mid-tone labels | `#636366` | Gate tick-marks, phase-gate text |
| Surface | `#1c1c1e` | Phase/agent boxes |
| Deep surface | `#0d0d0f` | Inset panels (signoff box, .harness/ state box) |
| **Accent** | `#0A84FF` | Live gate chevron, traveling token, pass arrows, F-phase border |
| Pass / green | `#30D158` | Accept arrows, commit box border, D-phase letter |
| Reject / red | `#FF453A` | Fail-back arrows (dashed) |
| Purple | `#BF5AF2` | B-phase letter (audit - adversarial) |
| Amber | `#FF9F0A` | C-phase letter (fix waves) |
| Sky | `#64D2FF` | E-phase letter (docs wave) |

Accent is one per asset unless semantics demand distinction. Secondary accents (green/red)
carry explicit pass/fail semantics in loop.svg. Phase letters use distinct hues to aid
scanning - not decoration.

## Typography

**Preferred**: genuine SF outline paths generated via CoreText (see ProximaKit
`tools/outline.swift`). These assets use the **sanctioned `<text>` exception** because the
CoreText tool is not in this repo's toolchain:

- Chrome labels (titles, node names, captions): `-apple-system, BlinkMacSystemFont,
  "SF Pro Display" / "SF Pro Text", ui-sans-serif, system-ui, sans-serif`
- Monospace snippets (file paths, code identifiers): `ui-monospace, "SF Mono",
  SFMono-Regular, Menlo, Consolas, monospace`

Sizes: wordmark 72 px 600-weight; diagram titles 13 px 600-weight; sub-labels 11 px
400-weight; captions / state labels 10 px 400-weight monospace.

When a future maintainer regenerates these assets with the CoreText tool, replace all
`<text>` elements with path outlines and remove this note.

## Motion

One primary animation per asset. 7-9 s loop, `cubic-bezier(0.4, 0, 0.2, 1)` easing.

| Asset | Animation | Technique |
|---|---|---|
| `logo.svg` | Gate ring breathes (scale 0.90→1.0, opacity 0.30→1.0); traveler token traverses the three gates | SMIL `animateMotion` + CSS `@keyframes` |
| `loop.svg` | Agent token travels generator → evaluator → gate along the forward path | SMIL `animateMotion` + `animate opacity` |
| `phases.svg` | Token steps through A→F phase boxes; orchestrator arc is static dashed | SMIL `animateMotion` + `animate opacity` |

Rules: no blinking, no dash-offset storms, no parallel competing animations, nothing under
2 s. Traveling elements use SMIL (not CSS `offset-path`) for broad renderer compatibility
including GitHub's SVG renderer.

## Shape vocabulary

- **Chevron gate** (`logo.svg`): the defining mark - a pointed `>` path the traveler must
  pass through. Three gates in sequence; the rightmost is live (accent-colored).
- **Diamond gate** (`phases.svg`): small rotated square between phase nodes indicating a
  go/no-go gate transition.
- **Rounded rectangle boxes** (r=10-12): agent/phase containers.
- **Polygon arrowheads**: 3-point fills on edge endpoints, color-coded by edge type.

## Hygiene

- `xmllint --noout` must pass before committing.
- Render with `qlmanage -t -s 880 -o /tmp <file>` and inspect the PNG.
- One idea per asset.
- No `<script>` tags (GitHub SVG sandbox strips them; SMIL + CSS-in-SVG is the only
  sanctioned motion path).
