; skill_tools_all.il
; Unified loader/menu for Skill-Tools commands.

ESROUTES_UNIFIED_MENU = t
ESROUTES_MENU_REGISTERED = nil

load("C:/User Files/Cadence/Allegro/equal_space_routes/equal_space_routes_line.il")
load("C:/User Files/Cadence/Allegro/edge_space_routes/edge_space_routes_line.il")
load("C:/User Files/Cadence/Allegro/cut_line_copper/cut_line_copper.il")
load("C:/User Files/Cadence/Allegro/component_align_distribute/component_align_distribute.il")
load("C:/User Files/Cadence/Allegro/component_align/component_align.il")
load("C:/User Files/Cadence/Allegro/component_align_spread/component_align_spread_distribute.il")
load("C:/User Files/Cadence/Allegro/set_text_size/SetTextSize.il")
load("C:/User Files/Cadence/Allegro/text_align/TextAlign.il")
load("C:/User Files/Cadence/Allegro/text_align_spread/TextAlignSpread.il")
load("C:/User Files/Cadence/Allegro/text_grid_arrange/TextGridArrange.il")
load("C:/User Files/Cadence/Allegro/show_conductor_layer/show_conductor_layer.il")
load("C:/User Files/Cadence/Allegro/export_json/jsonDecode.il")
load("C:/User Files/Cadence/Allegro/export_json/exportJson.il")
load("C:/User Files/Cadence/Allegro/export_interactive_html_bom/export_ibom.il")

axlCmdRegister("esroutes_menu" 'ESROUTES_forceUnifiedMenu ?cmdType "general")

defun(ESROUTES_addUnifiedMenu ()
  if(!ESROUTES_MENU_REGISTERED then
    ESROUTES_registerUnifiedMenu()
  )
)

defun(ESROUTES_forceUnifiedMenu ()
  ESROUTES_MENU_REGISTERED = nil
  ESROUTES_registerUnifiedMenu()
)

defun(ESROUTES_registerUnifiedMenu ()
  let((routeMenu)
    routeMenu = '(
        (popup "Skill-Tools")
        ("Cut Line/Copper..." "cut line copper")
        ("Component Align/Distribute..." "component align distribute")
        ("Component Align..." "component align")
        ("Component Align/Spread..." "component align spread")
        ("Set Text Size" "SetTextSize")
        ("Text Align..." "text align")
        ("Text Align/Spread..." "text align spread")
        ("Text Grid Arrange..." "text grid arrange")
        ("Export InteractiveHtmlBom..." "export ibom")
        ("Equal Space Routes..." "equal space routes")
        ("Edge Space Routes..." "edge space routes")
    )
    errset(axlUIMenuRegister(-1 routeMenu) t)
    ESROUTES_MENU_REGISTERED = t
  )
)

ESROUTES_addUnifiedMenu()
axlMsgPut("Skill-Tools unified menu loaded.")
