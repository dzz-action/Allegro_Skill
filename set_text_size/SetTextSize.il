; SetTextSize.il
; Set text block sizes using the same parameters as FanySkill_Set_Text.il.

axlCmdRegister("SetTextSize" 'SetTextSize ?cmdType "general")

defun(SetTextSize ()
  let((curdsnunit old_visList du)
    curdsnunit = axlGetParam("paramDesign")->units
    case(curdsnunit
      ("mils" du = 1)
      ("millimeters" du = 0.0254)
      (t du = 1)
    )

    old_visList = axlVisibleGet()
    STS_setTextSize(du)
    axlVisibleSet(old_visList)
    axlMsgPut("SetTextSize: Text block sizes updated.")
  )
)

defun(STS_setTextSize (du)
  let((Text_need p block_pl allrefs)
    Text_need = '("1" "2" "3" "4" "5" "6" "7" "8" "9" "10" "11" "12" "13" "14" "15" "16")

    foreach(text_block Text_need
      p = axlGetParam(strcat("paramTextBlock:" text_block))
      block_pl = atoi(text_block)

      case(block_pl
        (1
          p->width = 20*(1.0/du)
          p->height = 30*(1.0/du)
          p->lineSpace = 30*(1.0/du)
          p->photoWidth = 4*(1.0/du)
          p->charSpace = 5*(1.0/du)
        )
        (2
          p->width = 30*(1.0/du)
          p->height = 35*(1.0/du)
          p->lineSpace = 35*(1.0/du)
          p->photoWidth = 6*(1.0/du)
          p->charSpace = 3*(1.0/du)
        )
        (3
          p->width = 38*(1.0/du)
          p->height = 50*(1.0/du)
          p->lineSpace = 63*(1.0/du)
          p->photoWidth = 6*(1.0/du)
          p->charSpace = 10*(1.0/du)
        )
        (4
          p->width = 10*(1.0/du)
          p->height = 15*(1.0/du)
          p->lineSpace = 2*(1.0/du)
          p->photoWidth = 2*(1.0/du)
          p->charSpace = 2*(1.0/du)
        )
        (5
          p->width = 80*(1.0/du)
          p->height = 80*(1.0/du)
          p->lineSpace = 100*(1.0/du)
          p->photoWidth = 8*(1.0/du)
          p->charSpace = 20*(1.0/du)
        )
        (t
          p->width = (15 + 5*block_pl)*(1.0/du)
          p->height = (20 + 5*block_pl)*(1.0/du)
          p->lineSpace = 25*(1.0/du)
          p->photoWidth = 6*(1.0/du)
          p->charSpace = 5*(1.0/du)
        )
      )
      axlSetParam(p)
    )

    axlVisibleDesign(nil)
    axlVisibleLayer("REF DES/SILKSCREEN_TOP" t)
    axlVisibleLayer("REF DES/SILKSCREEN_BOTTOM" t)

    axlClearSelSet()
    axlSetFindFilter(?enabled (list "noall" "text" "clinesegs") ?onButtons (list "text"))
    allrefs = axlGetSelSet(axlAddSelectAll())
    foreach(i allrefs
      axlDBChangeText(i nil 2)
    )
  )
)

defun(STS_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "SetTextSize")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Set Text Size" "SetTextSize")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

STS_addMenu()
axlMsgPut("SetTextSize SKILL loaded.")
