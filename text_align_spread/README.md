# Text Align / Spread SKILL

## Overview

`TextAlignSpread.il` adds a form-driven Allegro PCB Editor utility for aligning selected text objects and spreading them with a target edge-to-edge gap.

It follows the interaction pattern from `component_align_spread_distribute.il`, but the selectable objects are text objects instead of package symbols.

Menu entry:

```text
Skill-Tools > Text Align/Spread...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

## Commands

```text
text align spread
TextAlignSpread
text spread left
text spread right
text spread center vertical
text spread top
text spread bottom
text spread center horizontal
```

## Modes

- `Left`: align left edges and distribute vertically.
- `Right`: align right edges and distribute vertically.
- `Vert`: align center X and distribute vertically.
- `Top`: align top edges and distribute horizontally.
- `Bottom`: align bottom edges and distribute horizontally.
- `Horiz`: align center Y and distribute horizontally.

With two or more selected text objects, the tool sorts them by center position. The first sorted text object remains anchored, and later text objects move outward or inward to match the current target gap.

During selection, the right-click popup includes `Change Gap 0` through `Change Gap 5`. Pick one to change `TAS_TARGET_GAP` for the current session. The active gap is marked with `*`.

## Notes

- The default target edge gap is `0.0`.
- Vertical operations sort text by center Y.
- Horizontal operations sort text by center X.
- The tool uses each text object's database extents for width, height, and edge spacing.
