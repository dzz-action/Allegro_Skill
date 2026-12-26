# Equal Space Routes Line SKILL

## Overview

`equal_space_routes_line.il` adds a form-driven Allegro PCB Editor utility for selecting route segments with a two-point line and distributing them with equal center-to-center spacing.

Menu entry:

```text
Skill-Tools > Equal Space Routes...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

Opening the tool starts `Line Select` automatically. The form also has a `Line Select` button to restart the loop if it has stopped.

## Commands

Use these command names for aliases, hotkeys, scripts, or menu callbacks:

```text
equal space routes
equal space routes line select
```

- `equal space routes`: opens the form and starts line selection.
- `equal space routes line select`: starts the continuous line-selection loop directly.

## User Flow

1. Click `Skill-Tools > Equal Space Routes...`.
2. Pick the start point of a selection line.
3. Pick the end point using the rubber-band preview.
4. If the line crosses route segments, spacing runs automatically.
5. The tool starts another line-selection prompt for the next group.
6. If a valid line crosses no route segments, the tool reports that and continues.
7. Cancel or draw no valid line to stop the loop.

The selected route segments are sorted by center position. The first and last segments stay fixed, and middle segments are moved to equal center-to-center spacing.

## Behavior Notes

- Horizontal bundles are distributed in Y.
- Vertical bundles are distributed in X.
- Parallel diagonal bundles are distributed along the segment normal direction.
- A valid selection line that crosses no routes does not stop the loop.
- Canceling or failing to draw a valid two-point line stops the loop.
- Status and errors are written to the Allegro Command window.

## Implementation Map

- `ESLT_openForm`: opens `equal_space_routes_line.form` and starts line selection.
- `ESLT_formAction`: maps the form button to `equal space routes line select`.
- `ESLT_beginSelectFromForm`: wraps the continuous loop with app-mode save/restore.
- `ESLT_selectAndAutoLoop`: owns the repeated line-select and distribute flow.
- `ESLT_promptLine`: captures the two-point selection line.
- `ESLT_enterDirectLineEndPoint`: adds direct-line rubber-band dynamics for the second point.
- `ESLT_promptRoutes`: converts the selection line into crossed route objects and records whether a valid line was drawn.
- `ESLT_routeObjectsCrossingLine`: combines database traversal, sampled visible routes, and geometry intersection.
- `ESLT_distributeObjectsWithSel`: validates, sorts, moves, and rebuilds selected route segments.
- `ESLT_pickMode`: chooses X, Y, or diagonal-normal spacing.
- `ESLT_rebuildPathWithMovedSegment`: rebuilds the parent path after moving one segment.

## Reusable Patterns

### Continuous Line Selection

`ESLT_selectAndAutoLoop` is a good template for repeated line-based tools:

```skill
while(keepGoing
  objs = ESLT_promptRoutes()
  if(length(objs) > 0 then
    ...
  else
    if(ESLT_lastPromptHadLine then
      ...
    else
      keepGoing = nil
    )
  )
)
```

The `ESLT_lastPromptHadLine` flag separates two cases that both return zero objects:

- A valid line was drawn but crossed nothing: continue.
- The user canceled or drew no valid line: stop.

### Two-Point Line Prompt

`ESLT_promptLine` and `ESLT_enterDirectLineEndPoint` are reusable for any line-select tool.

Core calls:

```skill
axlEnterPoint(...)
axlAddSimpleRbandDynamics(...)
axlClearDynamics()
```

### App Mode Guard

`ESLT_enterNeutralAppMode` and `ESLT_restoreAppMode` prevent mixed Allegro select modes by saving the current app mode, switching to `none`, and restoring afterward.

### Visibility-Aware Route Collection

`ESLT_routeObjectsCrossingLine` merges two sources:

- Route segments from database traversal through `design->nets`.
- Visible/selectable segments discovered by sampling points along the selection line.

Sampling uses:

```skill
axlSetFindFilter(...)
axlAddSelectPoint(pt)
axlGetSelSet()
```

This is the key pattern for no-net or independent visible route segments that are not found through `design->nets`.

### Geometry Intersection

Reusable line/segment helpers:

- `ESLT_segmentIntersectionPoint`
- `ESLT_segmentsIntersect`
- `ESLT_pointOnSegment`
- `ESLT_valueBetween`
- `ESLT_pointCross`
- `ESLT_pointDot`

These make selection independent of line direction and more reliable than simple window selection.

### Diagonal Bundle Spacing

Important helpers:

- `ESLT_segmentUnitDir`: gets the segment direction.
- `ESLT_segmentParallelToDir`: checks if a segment is parallel to a reference direction.
- `ESLT_allSegmentsParallel`: validates a diagonal bundle.
- `ESLT_segmentNormal`: creates the perpendicular movement direction.
- `ESLT_moveVector`: converts spacing delta into an actual move vector.

Diagonal mode is selected only when all selected segments are diagonal and parallel enough.

### Path Rebuild

`ESLT_rebuildPathWithMovedSegment` rebuilds the parent path after moving a selected segment. This is safer than moving a segment as an isolated object because it preserves adjacent path connections.

The function also handles end segments. If the selected segment is at the start or end of its path, the loose endpoint follows the moved segment instead of creating a tiny unwanted return segment.

### Online DRC Guard

Distribution temporarily disables online DRC and restores the previous state:

```skill
oldDrc = ESLT_setOnlineDrc(nil)
...
ESLT_setOnlineDrc(oldDrc)
```

Use this pattern when many path rebuilds would otherwise trigger noisy intermediate DRC updates.

## Troubleshooting

- If a line crosses empty space, the loop should continue and print `No route segments crossed`.
- If a valid no-net route is missed, check visibility, find filter, and `ESLT_visibleRoutesAlongLine`.
- If diagonal spacing falls back to X or Y, check whether all selected segments are parallel enough.
- If spacing produces unexpected path geometry, inspect `ESLT_rebuildPathWithMovedSegment`.
- If multiple segments from the same parent path are selected, the tool rejects the run because rebuilding the same path from multiple moved segments is unsafe.
- If Allegro does not place SKILL operations on the normal Undo stack, reload the board or use a design backup after unwanted successful moves.
