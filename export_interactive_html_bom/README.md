# Export InteractiveHtmlBom SKILL

## Overview

`export_ibom.il` adds a one-step Allegro PCB Editor command that runs `exportJson` and then calls the local InteractiveHtmlBom Python generator.

Menu entry:

```text
Skill-Tools > Export InteractiveHtmlBom...
```

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

## Commands

```text
export ibom
exportIbom
```

## User Flow

1. Open the target `.brd` in Allegro PCB Editor.
2. Load `C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il` if it is not already loaded.
3. Click `Skill-Tools > Export InteractiveHtmlBom...`, or run `export ibom`.
4. Enter revision and company when `exportJson` prompts for them.
5. Wait for the confirmation dialog.
6. Open the generated HTML file or files in the board project's `ibom` folder.
7. If generation fails, check `ibom/interactivehtmlbom.log` in the board project folder.

## Output

The intermediate JSON is written by `exportJson`:

```text
<board project>/json/<project name>.json
```

The generated HTML is written here:

```text
<board project>/ibom/<project name>_ibom.html
```

The Python generation log is written here:

```text
<board project>/ibom/interactivehtmlbom.log
```

If `exportJson` creates variant JSON files, `export ibom` converts every `.json` file in the project's `json` folder.

## Tool Paths

`export_ibom.il` currently uses these bundled paths:

```text
C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/.venv/Scripts/python.exe
C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/InteractiveHtmlBom/InteractiveHtmlBom/generate_interactive_bom.py
```

## InteractiveHtmlBom Options

The command uses these defaults:

```text
--dest-dir ../ibom
--name-format %f_ibom
--show-fabrication
--layer-view FB
--checkboxes Sourced,Placed
--dnp-field DNP
--no-browser
```

## Implementation Map

- `EIB_exportIbom`: main command, calls `exportJson`, checks for the expected JSON, and invokes Python.
- `EIB_runGeneratorForFile`: builds and runs the InteractiveHtmlBom shell command.
- `EIB_quotePath`: wraps paths in double quotes for Windows shell compatibility.

## Notes

- The command depends on `jsonDecode.il`, `exportJson.il`, the local `.venv`, and the cloned InteractiveHtmlBom source.
- The output folder is relative to the board project, not relative to the runtime bundle folder.
- If InteractiveHtmlBom is moved, update `EIB_PYTHON_EXE` and `EIB_GENERATOR` in `export_ibom.il`.
- For migration, copy the whole `C:/User Files/Cadence/Allegro` folder. If the copied virtual environment does not start on another computer, recreate `tools/.venv` there and install `wxPython` and `jsonschema`.
