# Allegro Skill Runtime Bundle

## Overview

This folder contains the local runtime used by `export_ibom.il`.

```text
C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/.venv
C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/InteractiveHtmlBom
```

The goal is to make the soldering-assistant workflow portable by copying the whole `C:/User Files/Cadence/Allegro` folder to another computer.

## Included Runtime

- `tools/.venv`: Python virtual environment with `wxPython` and `jsonschema`.
- `tools/InteractiveHtmlBom`: InteractiveHtmlBom source code.
- `exportJson.il`: Allegro JSON exporter.
- `export_ibom.il`: One-step command that runs `exportJson` and then generates HTML.

## Migration

Copy the entire folder:

```text
C:/User Files/Cadence/Allegro
```

On the target computer, load:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

Then run:

```text
export ibom
```

## Rebuilding the Virtual Environment

Windows virtual environments can contain references to the Python installation used to create them. If `tools/.venv/Scripts/python.exe` does not run on the target computer, recreate it in place:

```powershell
Set-Location -LiteralPath "C:\User Files\Cadence\Allegro\export_interactive_html_bom\tools"
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install --upgrade pip setuptools wheel
.\.venv\Scripts\python.exe -m pip install wxPython jsonschema
```

No SKILL file changes are needed if the rebuilt environment stays at:

```text
C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/.venv
```
