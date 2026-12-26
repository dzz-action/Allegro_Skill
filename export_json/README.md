# exportJson SKILL

## Overview

`exportJson.il` adds an Allegro PCB Editor command for exporting a `.brd` design to the JSON format consumed by InteractiveHtmlBom.

The generated JSON can then be converted to an interactive HTML BOM for placement and soldering assistance.

Load through the unified menu loader:

```skill
skill load("C:/User Files/Cadence/Allegro/skill_tools_all/skill_tools_all.il")
```

This loader also loads `jsonDecode.il`, which is required when using JSON configuration files with `exportJson`.

## Commands

Use this command in the Allegro command line:

```text
exportJson
```

Use this command to export JSON and generate the InteractiveHtmlBom HTML in one step:

```text
export ibom
```

Alias:

```text
exportIbom
```

The SKILL function can also be called with options:

```skill
exportJson( ?rev "A" ?company "CompanyName" )
```

## User Flow

1. Open the target `.brd` in Allegro PCB Editor.
2. Load the unified SKILL loader if it is not already loaded.
3. Run `exportJson` in the Allegro command line.
4. Enter revision and company when prompted.
5. Find the exported `.json` under the board project's `json` folder.
6. Run `export ibom` if you want Allegro to generate the HTML automatically.

Example command:

```powershell
& "C:\User Files\Cadence\Allegro\export_interactive_html_bom\tools\.venv\Scripts\python.exe" "C:\User Files\Cadence\Allegro\export_interactive_html_bom\tools\InteractiveHtmlBom\InteractiveHtmlBom\generate_interactive_bom.py" D:\path\to\board\json\board.json --dest-dir ibom --name-format "%f_ibom" --show-fabrication --layer-view FB --checkboxes "Sourced,Placed" --dnp-field DNP --no-browser
```

## Common Options

`exportJson` optional arguments:

| Option | Description |
|---|---|
| `?rev "A"` | Sets the revision without prompting. |
| `?company "Name"` | Sets the company without prompting. |
| `?exportInnerLayers t` | Includes inner copper layers. |
| `?renderViaHoles t` | Renders via holes. |
| `?excludeDNP t` | Excludes fabrication and silkscreen data for DNP components. |
| `?textsAsSvgPaths nil` | Exports text using font data instead of SVG paths. |
| `?config "filePath"` | Uses a JSON configuration file. |

InteractiveHtmlBom options commonly used for soldering:

| Option | Description |
|---|---|
| `--show-fabrication` | Shows fabrication / assembly layer data. |
| `--layer-view F` | Starts on the front side only. |
| `--layer-view FB` | Starts with front and back available. |
| `--checkboxes "Sourced,Placed"` | Adds checklist columns for kitting and soldering. |
| `--dnp-field DNP` | Filters components marked by the DNP field. |
| `--dark-mode` | Opens in dark mode. |
| `--no-browser` | Generates HTML without opening a browser. |

## Output

After running `exportJson`, the usual output path is:

```text
<board project>\json\<project name>.json
```

After running InteractiveHtmlBom, the output is a self-contained `.html` file that can be opened directly in a browser.

The one-step `export ibom` command outputs the HTML here:

```text
<board project>\ibom\<project name>_ibom.html
```

## Default Layer Mapping

When no custom config is supplied, `exportJson` maps common Allegro layers:

| iBOM Data | Allegro Layers |
|---|---|
| Edge cuts | `BOARD GEOMETRY/DESIGN_OUTLINE`, `BOARD GEOMETRY/CUTOUT` |
| Fabrication | `PACKAGE GEOMETRY/ASSEMBLY_TOP`, `PACKAGE GEOMETRY/ASSEMBLY_BOTTOM`, `REF DES/ASSEMBLY_TOP`, `REF DES/ASSEMBLY_BOTTOM`, `COMPONENT_VALUE/ASSEMBLY_TOP`, `COMPONENT_VALUE/ASSEMBLY_BOTTOM` |
| Silkscreen | `PACKAGE GEOMETRY/SILKSCREEN_TOP`, `PACKAGE GEOMETRY/SILKSCREEN_BOTTOM`, `REF DES/SILKSCREEN_TOP`, `REF DES/SILKSCREEN_BOTTOM`, `COMPONENT_VALUE/SILKSCREEN_TOP`, `COMPONENT_VALUE/SILKSCREEN_BOTTOM` |

## Notes

- Source: `https://github.com/juulsA/exportJson`
- InteractiveHtmlBom source is stored at `C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/InteractiveHtmlBom`.
- The local Python virtual environment is stored at `C:/User Files/Cadence/Allegro/export_interactive_html_bom/tools/.venv`.
- Allegro loading order matters: load `jsonDecode.il` before `exportJson.il` when config-file support is needed.
- The one-step command is implemented in `export_ibom.il` and loaded by `skill_tools_all.il`.
