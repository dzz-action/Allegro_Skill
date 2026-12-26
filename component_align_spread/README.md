# Component Align / Spread SKILL

## Overview

`component_align_spread_distribute.il` adds a form-driven Allegro PCB Editor utility for aligning package symbols and distributing them without overlap.

It is based on `component_align_distribute.il` and reuses the same symbol filtering, place-bound geometry, movement, and transaction helpers. The difference is the distribution behavior:

- The first symbol in sort order is kept as the anchor, and the remaining symbols are spread outward with the target edge-to-edge gap.
- The default target edge-to-edge gap is `3.0`.

Menu entry:

```text
Skill-Tools > Component Align/Spread...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

## Commands

```text
component align spread
component spread left
component spread right
component spread center vertical
component spread top
component spread bottom
component spread center horizontal
```

## Modes

- `Left`: align left edges and distribute vertically without overlap.
- `Right`: align right edges and distribute vertically without overlap.
- `Vert`: align center X and distribute vertically without overlap.
- `Top`: align top edges and distribute horizontally without overlap.
- `Bottom`: align bottom edges and distribute horizontally without overlap.
- `Horiz`: align center Y and distribute horizontally without overlap.

With two or more selected symbols, the tool distributes by package/place-bound edges using the current target gap.

During selection, the right-click popup includes `Change Gap 1` through `Change Gap 5`. Pick one to change `CASD_MIN_GAP` for the current session. The active gap is marked with `*`. Reapplying with a smaller value also pulls later symbols closer to the anchor.

## Notes

- The target edge gap is controlled by `CASD_MIN_GAP` in `component_align_spread_distribute.il`.
- The tool sorts vertical operations by center Y and horizontal operations by center X.
- The first sorted symbol remains anchored and the later symbols move outward or inward to match the target gap.
