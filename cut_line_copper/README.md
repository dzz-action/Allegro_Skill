# Cut Line/Copper SKILL

## Overview

`cut_line_copper.il` adds a form-driven Allegro PCB Editor utility for cutting visible route segments and copper shapes with a two-point cut line.

Menu entry:

```text
Skill-Tools > Cut Line/Copper...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

The menu opens a small control form and starts the continuous cut loop. The `Start Cut` button starts the same loop again if it has stopped.

## Commands

Use these command names for aliases, hotkeys, scripts, or menu callbacks:

```text
cut line copper
cut line copper start
```

- `cut line copper`: opens the form and starts the cut loop.
- `cut line copper start`: runs the interactive cut loop directly.

## User Flow

1. Click `Skill-Tools > Cut Line/Copper...`.
2. Pick the start point of the visible cut line.
3. Pick the end point using the rubber-band preview.
4. The tool draws a temporary marker on `BOARD GEOMETRY/CUT_LINE`.
5. Visible route segments crossed by the line are opened with a gap.
6. Visible copper shapes crossed by the line are split by polygon operations.
7. The marker is deleted and the tool prompts for the next cut line.
8. Cancel or draw no valid line to stop the loop.

## Settings

Edit these values near the top of `cut_line_copper.il` if needed:

```skill
VCL_FORM_FILE = "C:/User Files/Cadence/Allegro/cut_line_copper/cut_line_copper.form"
VCL_CUT_WIDTH = 6.0
VCL_MARKER_WIDTH = 2.0
VCL_MARKER_LAYER = "BOARD GEOMETRY/CUT_LINE"
VCL_ROUTE_SCAN_STEP = 5.0
```

## Implementation Map

- `VCL_openForm`: opens `cut_line_copper.form` and starts `cut line copper start`.
- `VCL_formAction`: maps `Start_button` to `cut line copper start`.
- `VCL_run`: owns the continuous cut loop.
- `VCL_promptLine`: captures the two cut-line points.
- `VCL_enterDirectLineEndPoint`: adds direct-line rubber-band dynamics for the second point.
- `VCL_cutOnce`: performs one complete cut operation inside a transaction.
- `VCL_drawMarker` / `VCL_deleteMarker`: create and remove the temporary visible cut marker.
- `VCL_routesCrossingLine`: finds visible route segments crossed by the cut line.
- `VCL_cutRouteSegment`: deletes or rebuilds route segments with a gap.
- `VCL_shapesAlongLine`: finds visible copper shapes crossed by the cut line.
- `VCL_splitShapeWithCutLine`: splits one copper shape into two sides.

## Reusable Patterns

### Form Command Split

The main command opens the form, while a separate command starts the long interactive loop:

```skill
axlCmdRegister("cut line copper" 'VCL_openForm ?cmdType "interactive")
axlCmdRegister("cut line copper start" 'VCL_run ?cmdType "interactive")
```

This keeps the form usable after the loop stops and gives users a direct hotkey target.

### Two-Point Line Prompt

`VCL_promptLine` and `VCL_enterDirectLineEndPoint` are reusable for any tool that needs an arbitrary-direction two-point line with a rubber-band preview.

Core calls:

```skill
axlEnterPoint(...)
axlAddSimpleRbandDynamics(...)
axlClearDynamics()
```

### Visibility-Aware Sampling

`VCL_visibleRoutesAlongLine` samples points along the user line and uses:

```skill
axlSetFindFilter(...)
axlAddSelectPoint(pt)
axlGetSelSet()
```

This is useful when geometry traversal alone is not enough because current Allegro visibility and find-filter state matter.

### Geometry Intersection

Reusable line/segment helpers:

- `VCL_segmentIntersectionPoint`
- `VCL_pointOnSegment`
- `VCL_valueBetween`
- `VCL_pointCross`
- `VCL_pointDot`

These functions support horizontal, vertical, diagonal, and endpoint intersections.

### Net-Aware Route Rebuild

`VCL_cutRouteSegment` preserves route layer, width, and net where possible. It checks endpoint connectivity so disconnected no-net remnants are not recreated as misleading route stubs.

Related helpers:

- `VCL_netObjectOfObject`
- `VCL_netNameOfObject`
- `VCL_routeEndpointConnectedToNet`
- `VCL_createRouteLineWithNet`

### Copper Shape Split

Copper cutting is polygon based, not just object deletion:

- `VCL_cutPolygonPoints`: creates the cut rectangle.
- `VCL_extendedCutLineForShape`: extends the line enough to cross the shape.
- `VCL_halfPlanePolygonPoints`: creates each side's clipping polygon.
- `VCL_polysFromShapeSide`: intersects the shape with one side using polygon operations.
- `VCL_createShapesFromPolys`: recreates shapes while preserving dynamic/static, layer, and net data where possible.

### Transaction Guard

Each cut operation is wrapped in a database transaction:

```skill
mark = axlDBTransactionStart()
axlDBTransactionCommit(mark)
axlDBTransactionRollback(mark)
```

If any route or shape cut fails, the operation rolls back.

## Troubleshooting

- If route cutting misses objects, reduce `VCL_ROUTE_SCAN_STEP` or check visibility/find-filter state.
- If no-net route segments are not found, check the sampling functions, not only `design->nets` traversal.
- If copper cutting fails while route cutting succeeds, inspect the polygon split/recreate functions.
- If the temporary marker remains, inspect `VCL_deleteMarker` and the marker layer visibility.
- If command display shows a generic SKILL name, make sure the loop is started through `cut line copper start`, not a raw callback.
