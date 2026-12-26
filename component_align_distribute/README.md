# Component Align / Distribute SKILL

## Overview

`component_align_distribute.il` adds a form-driven Allegro PCB Editor utility for aligning package symbols and distributing them with equal spacing.

Menu entry:

```text
Skill-Tools > Component Align/Distribute...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

## Commands

Use these command names for aliases, hotkeys, scripts, or menu callbacks:

```text
component align distribute
component align left
component align right
component align center vertical
component align top
component align bottom
component align center horizontal
```

The main command opens the form. The mode commands start the interactive selection loop directly and are also used by the form buttons and right-click mode switching.

## Modes

- `Left`: align left edges and distribute vertically.
- `Right`: align right edges and distribute vertically.
- `Vert`: align center X and distribute vertically.
- `Top`: align top edges and distribute horizontally.
- `Bottom`: align bottom edges and distribute horizontally.
- `Horiz`: align center Y and distribute horizontally.

With two selected symbols, the tool aligns only. With three or more selected symbols, the two outer symbols define the distribution range and the middle symbols are redistributed. If edge-to-edge spacing would be negative, the tool falls back to center-to-center spacing for that run.

## User Flow

1. Click `Skill-Tools > Component Align/Distribute...`.
2. Click a mode button.
3. Select or window-select package symbols.
4. Right-click `Done`.
5. The same mode keeps prompting for another group until cancel or an empty selection.
6. While selecting, use the right-click popup to switch modes.

The right-click popup marks the active mode with `*`. Switching from the popup restarts the corresponding interactive command with `axlShell(...)`, so Allegro's lower-left command display can update to the new mode command.

## Form Files

- Form: `component_align_distribute.form`
- Icons: `component_align_icons/*.bmp`

The form field names are part of the code contract. If a field name changes, update `CAD_formAction`.

Important fields:

```text
Left_button
Right_button
CenterV_button
Top_button
Bottom_button
CenterH_button
```

## Implementation Map

- `CAD_openForm`: closes any existing form instance, creates the form, and displays it.
- `CAD_formAction`: maps form buttons to mode commands via `axlShell(...)`.
- `CAD_startMode`: starts one mode when the tool is idle.
- `CAD_pickAndApply`: owns the repeated selection loop.
- `CAD_popupSwitchMode`: used by the right-click popup to switch modes and restart the matching interactive command.
- `CAD_promptSymbols`: sets the find filter, defines the right-click popup, runs `axlSelect`, and extracts usable symbols.
- `CAD_applyMode`: wraps movement in a database transaction.
- `CAD_distributeVertical` / `CAD_distributeHorizontal`: align and distribute three or more symbols.
- `CAD_alignTwoVertical` / `CAD_alignTwoHorizontal`: align exactly two symbols without spacing distribution.
- `CAD_moveSymbol`: moves a symbol with `axlTransformObject`.

## Reusable Patterns

### Interactive Command Registration

Register user-facing interactive commands with readable lower-case names:

```skill
axlCmdRegister("component align left" 'CAD_startLeft ?cmdType "interactive")
```

This is better for tools using `axlSelect`, `axlEnterPoint`, or other interactive flows, and it gives a useful command name in Allegro's status area.

### Form Button To Command

Do not run a long interactive loop directly inside the form callback. Trigger an interactive command instead:

```skill
("Left_button" axlShell("component align left"))
```

This keeps form callbacks simple and helps status-bar command names remain meaningful.

### Selection State Cleanup

`CAD_cleanupSelectState` is the standard cleanup pattern:

```skill
axlUIPopupSet(nil)
axlCancelEnterFun()
axlClearSelSet()
errset(axlCloseFindFilter() t)
```

Use this before starting a new selection flow and after finishing one.

### App Mode Guard

`CAD_enterNeutralAppMode` and `CAD_restoreAppMode` save Allegro's current app mode, switch to `none`, and restore the original mode when done. Reuse this pattern to avoid:

```text
(SPMHFN-24): Application can not mix select modes.
```

### Place-Bound Geometry

For component geometry, prefer place-bound shapes before full symbol extents:

- `CAD_layerIsPlaceBound`
- `CAD_symbolPlaceBoundBox`
- `CAD_symbolBox`

This avoids bad alignment when symbol extents include text, pins, assembly graphics, or unrelated drawing objects.

### Database Transaction

Movement is wrapped with:

```skill
mark = axlDBTransactionStart()
axlDBTransactionCommit(mark)
axlDBTransactionRollback(mark)
```

Use the same pattern for multi-object edits that should succeed or fail as one operation.

## Troubleshooting

- If selection mode conflicts occur, check that cleanup and app-mode restore paths still run after errors.
- If a mode button does nothing, verify the form field name and `CAD_formAction`.
- If the lower-left command name does not change after right-click mode switching, check `CAD_popupSwitchMode` and the matching registered command.
- If alignment uses the wrong outline, inspect whether the footprint has valid `PACKAGE GEOMETRY/PLACE_BOUND_*` or `PART GEOMETRY/PLACE_BOUND_*` shapes.
- If only two components are selected, spacing distribution is intentionally skipped.
