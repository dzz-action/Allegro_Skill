# Text Grid Arrange SKILL

## Overview

`TextGridArrange.il` adds a form-driven Allegro PCB Editor utility for arranging selected text objects into a rows/columns grid.

Menu entry:

```text
Skill-Tools > Text Grid Arrange...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

## Commands

```text
text grid arrange
TextGridArrange
text grid arrange rows
text grid arrange cols
```

## User Flow

1. Click `Skill-Tools > Text Grid Arrange...`.
2. Enter `Rows`, `Cols`, `X Gap`, and `Y Gap`.
3. Leave `Horizontal text` enabled if vertical text should be rotated to horizontal before arranging.
4. Use `0` for `Rows` or `Cols` if you want the tool to calculate that side from the selected text count.
5. Click `Rows First` to fill left-to-right, then top-to-bottom.
6. Click `Cols First` to fill top-to-bottom, then left-to-right.
7. Select text objects, window-select is OK, then right-click `Done`.

The selected text is sorted by its current position before it is assigned to grid slots. The grid anchor is the top-left corner of the selected text extents.

## Settings

- `Rows`: requested row count. Use `0` to auto-calculate from `Cols`.
- `Cols`: requested column count. Use `0` to auto-calculate from `Rows`.
- `X Gap`: horizontal edge gap between grid cells.
- `Y Gap`: vertical edge gap between grid cells.
- `Horizontal text`: rotates selected vertical text to horizontal before arranging.

If `Rows * Cols` is smaller than the selected text count, the tool expands the row or column count automatically.

## Implementation Map

- `TGA_openForm`: opens `TextGridArrange.form`.
- `TGA_formAction`: maps form edits and buttons to globals and commands.
- `TGA_arrangeRowsFirst` / `TGA_arrangeColsFirst`: run the selection and arrange flow.
- `TGA_promptTexts`: selects text objects only.
- `TGA_makeTextHorizontal`: rotates text with 90/270 degree orientation back to horizontal.
- `TGA_applyGrid`: sorts selected text, calculates the grid, and moves text inside one transaction.

## Notes

- The default form values are `Rows = 5`, `Cols = 5`, `X Gap = 5.0`, `Y Gap = 0.0`, and `Horizontal text = enabled`.
- Grid cell size is based on the maximum selected text width and height, plus the requested gaps.
- Text objects are moved with `axlTransformObject`.
