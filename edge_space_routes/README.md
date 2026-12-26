# Edge Space Routes Line SKILL

## Overview

`edge_space_routes_line.il` adds a form-driven Allegro PCB Editor utility for selecting route segments with a two-point line and setting adjacent traces to a fixed edge-to-edge gap.

Menu entry:

```text
Skill-Tools > Edge Space Routes...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

Commands:

```text
edge space routes
edge space routes line select
```

## User Flow

1. Click `Skill-Tools > Edge Space Routes...`.
2. The tool enters `Line Select` immediately with a default 12 mil edge-to-edge gap.
3. Pick the start point of a selection line.
4. Pick the end point using the rubber-band preview.
5. The crossed route segments are ordered from the selection line's start point to its end point.
6. The first crossed segment stays fixed; every following segment moves away from it so the gap between neighboring trace edges equals the entered value. Reverse the selection-line direction to choose the other outer trace as the fixed reference.
7. Edit the gap field and click `Line Select` again whenever another spacing value is needed.
8. The tool loops for another line selection until Cancel or an empty selection stops it.

## Behavior Notes

- Horizontal bundles are spaced in Y.
- Vertical bundles are spaced in X.
- Parallel diagonal bundles are spaced along the segment normal direction.
- Different trace widths are supported; spacing uses `(previous width + current width) / 2 + target gap`.
- Input is in mil. Millimeter designs convert the entered mil value to mm before movement.
- Select only one straight segment from each parent cline/path; multiple segments from the same path are rejected to avoid unsafe path rebuilding.

## Implementation Map

- `ESBT_openForm`: opens `edge_space_routes_line.form` and initializes the gap field.
- `ESBT_formAction`: updates `ESBT_EDGE_GAP_MIL` from the form and starts line selection.
- `ESBT_selectAndAutoLoop`: owns the repeated line-select and spacing flow.
- `ESBT_routeObjectsCrossingLine`: reuses the visibility-aware route collection pattern from `equal_space_routes_line`.
- `ESBT_distributeObjectsWithSel`: computes target center positions from adjacent trace widths plus the requested edge gap.
- `ESBT_rebuildPathWithMovedSegment`: rebuilds the parent path after moving one selected segment.
