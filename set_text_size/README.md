# Set Text Size SKILL

## Overview

`SetTextSize.il` adds an Allegro PCB Editor utility for applying a fixed Text Block size table and moving reference designator text to Text Block `2`.

The Text Block values are copied from `FanySkill/SkillCode/FanySkill_Set_Text.il`.

Menu entry:

```text
Skill-Tools > Set Text Size
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

## Commands

Use this command name for aliases, hotkeys, scripts, or menu callbacks:

```text
SetTextSize
```

## User Flow

1. Click `Skill-Tools > Set Text Size`, or run `SetTextSize`.
2. The tool updates Text Blocks `1` through `16`.
3. The tool temporarily shows only `REF DES/SILKSCREEN_TOP` and `REF DES/SILKSCREEN_BOTTOM`.
4. All visible reference designator text on those layers is changed to Text Block `2`.
5. The original visibility state is restored.

## Text Block Table

The values below are applied in the current design unit system.

| Text Block | Width | Height | Line Space | Photo Width | Char Space |
|---|---:|---:|---:|---:|---:|
| 1 | 20 | 30 | 30 | 4 | 5 |
| 2 | 30 | 35 | 35 | 6 | 3 |
| 3 | 38 | 50 | 63 | 6 | 10 |
| 4 | 10 | 15 | 2 | 2 | 2 |
| 5 | 80 | 80 | 100 | 8 | 20 |
| 6-16 | `15 + 5*n` | `20 + 5*n` | 25 | 6 | 5 |

For millimeter designs, the same original values are converted using the same factor as `FanySkill_Set_Text.il`.

## Implementation Map

- `SetTextSize`: main command, detects design units, saves visibility, runs the update, and restores visibility.
- `STS_setTextSize`: applies the Text Block table and changes visible reference designator text to Text Block `2`.
- `STS_addMenu`: registers a standalone `Skill-Tools > Set Text Size` menu item when the unified loader is not active.

## Notes

- The command is registered as `SetTextSize`.
- Internal helper functions use the `STS_` prefix to avoid conflicting with FanySkill's original `setTextSize` function.
- The tool only changes visible refdes text on `REF DES/SILKSCREEN_TOP` and `REF DES/SILKSCREEN_BOTTOM`.
- Other text layers from the original FanySkill file remain commented out and are not enabled in this standalone version.
