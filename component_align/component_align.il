; component_align.il
; Align selected package symbols without changing their spacing.

CA_FORM_FILE = "C:/User Files/Cadence/Allegro/component_align/component_align.form"
CA_form = nil
CA_activeMode = nil
CA_running = nil
CA_savedAppMode = nil
CA_modeChanged = nil
CA_pendingModeCommand = nil

axlCmdRegister("component align" 'CA_openForm ?cmdType "interactive")
axlCmdRegister("component align left only" 'CA_startLeft ?cmdType "interactive")
axlCmdRegister("component align right only" 'CA_startRight ?cmdType "interactive")
axlCmdRegister("component align center vertical only" 'CA_startCenterV ?cmdType "interactive")
axlCmdRegister("component align top only" 'CA_startTop ?cmdType "interactive")
axlCmdRegister("component align bottom only" 'CA_startBottom ?cmdType "interactive")
axlCmdRegister("component align center horizontal only" 'CA_startCenterH ?cmdType "interactive")

defun(CA_enterNeutralAppMode ()
  let((modeResult)
    CA_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then CA_savedAppMode = car(modeResult))
    if(stringp(CA_savedAppMode) then errset(axlUIAppMode('none) t))
  )
)

defun(CA_restoreAppMode ()
  if(stringp(CA_savedAppMode) then errset(axlUIAppMode('set CA_savedAppMode) t))
  CA_savedAppMode = nil
)

defun(CA_cleanupSelectState ()
  axlUIPopupSet(nil)
  axlCancelEnterFun()
  axlClearSelSet()
  errset(axlCloseFindFilter() t)
)

defun(CA_setActiveMode (mode)
  CA_activeMode = mode
  CA_modeChanged = t
  axlMsgPut(strcat("CA: Mode active - " CA_modeLabel(mode) "."))
)

defun(CA_popupSwitchMode (mode command)
  CA_setActiveMode(mode)
  CA_pendingModeCommand = command
  CA_running = nil
  axlCancelEnterFun()
)

defun(CA_popupSetLeft () CA_popupSwitchMode("LEFT" "component align left only"))
defun(CA_popupSetRight () CA_popupSwitchMode("RIGHT" "component align right only"))
defun(CA_popupSetCenterV () CA_popupSwitchMode("CENTERV" "component align center vertical only"))
defun(CA_popupSetTop () CA_popupSwitchMode("TOP" "component align top only"))
defun(CA_popupSetBottom () CA_popupSwitchMode("BOTTOM" "component align bottom only"))
defun(CA_popupSetCenterH () CA_popupSwitchMode("CENTERH" "component align center horizontal only"))

defun(CA_popupModeLabel (mode label)
  if(CA_activeMode == mode then strcat("*" label) else label)
)

defun(CA_ptX (pt) car(pt))
defun(CA_ptY (pt) cadr(pt))
defun(CA_boxMinX (box) CA_ptX(car(box)))
defun(CA_boxMinY (box) CA_ptY(car(box)))
defun(CA_boxMaxX (box) CA_ptX(cadr(box)))
defun(CA_boxMaxY (box) CA_ptY(cadr(box)))
defun(CA_boxWidth (box) difference(CA_boxMaxX(box) CA_boxMinX(box)))
defun(CA_boxHeight (box) difference(CA_boxMaxY(box) CA_boxMinY(box)))
defun(CA_boxCenterX (box) quotient(plus(CA_boxMinX(box) CA_boxMaxX(box)) 2.0))
defun(CA_boxCenterY (box) quotient(plus(CA_boxMinY(box) CA_boxMaxY(box)) 2.0))

defun(CA_layerIsPlaceBound (layer)
  if(stringp(layer) &&
     (index(layer "PACKAGE GEOMETRY/PLACE_BOUND_") ||
      index(layer "PART GEOMETRY/PLACE_BOUND_")) then t else nil)
)

defun(CA_objectExtents (obj)
  let((result box)
    box = nil
    if(obj then
      result = errset(axlDBGetExtents(obj nil) t)
      if(result then box = car(result))
    )
    box
  )
)

defun(CA_mergeBoxes (boxA boxB)
  if(boxA then
    if(boxB then
      list(list(min(CA_boxMinX(boxA) CA_boxMinX(boxB)) min(CA_boxMinY(boxA) CA_boxMinY(boxB)))
           list(max(CA_boxMaxX(boxA) CA_boxMaxX(boxB)) max(CA_boxMaxY(boxA) CA_boxMaxY(boxB))))
    else boxA)
  else boxB)
)

defun(CA_symbolPlaceBoundBox (sym)
  let((box child objTypeValue layerValue childBox)
    box = nil
    if(sym then
      foreach(child sym->children
        objTypeValue = errset(child->objType t)
        layerValue = errset(child->layer t)
        if(objTypeValue && car(objTypeValue) == "shape" &&
           layerValue && CA_layerIsPlaceBound(car(layerValue)) then
          childBox = CA_objectExtents(child)
          if(childBox then box = CA_mergeBoxes(box childBox))
        )
      )
    )
    box
  )
)

defun(CA_symbolBox (sym)
  let((box)
    box = CA_symbolPlaceBoundBox(sym)
    if(!box then box = CA_objectExtents(sym))
    box
  )
)

defun(CA_symbolObject (obj)
  let((sym objTypeValue symValue)
    sym = nil
    if(obj then
      objTypeValue = errset(obj->objType t)
      if(objTypeValue && car(objTypeValue) == "symbol" then
        if(CA_symbolBox(obj) then sym = obj)
      else
        symValue = errset(obj->symbol t)
        if(symValue && car(symValue) then sym = CA_symbolObject(car(symValue)))
      )
    )
    sym
  )
)

defun(CA_symbolsFromList (sel)
  let((objs obj sym)
    objs = nil
    foreach(obj sel
      sym = CA_symbolObject(obj)
      if(sym && !member(sym objs) then objs = cons(sym objs))
    )
    reverse(objs)
  )
)

defun(CA_promptSymbols ()
  let((popup sel objs)
    CA_cleanupSelectState()
    axlClearSelSet()
    axlSetFindFilter(?enabled list("symbols") ?onButtons list("symbols"))
    popup = axlUIPopupDefine(nil
      list(
        list("Done" 'axlFinishEnterFun)
        list(CA_popupModeLabel("LEFT" "Left align") 'CA_popupSetLeft)
        list(CA_popupModeLabel("RIGHT" "Right align") 'CA_popupSetRight)
        list(CA_popupModeLabel("CENTERV" "Vertical center align") 'CA_popupSetCenterV)
        list(CA_popupModeLabel("TOP" "Top align") 'CA_popupSetTop)
        list(CA_popupModeLabel("BOTTOM" "Bottom align") 'CA_popupSetBottom)
        list(CA_popupModeLabel("CENTERH" "Horizontal center align") 'CA_popupSetCenterH)
        list("Cancel" 'axlCancelEnterFun)
      )
    )
    axlUIPopupSet(popup)
    sel = axlGetSelSet(axlSelect(?groupMode nil ?prompt "Select package symbols, window-select is OK, then right-click Done."))
    objs = CA_symbolsFromList(sel)
    axlMsgPut(sprintf(nil "CA: Raw selected %d object(s), usable symbol(s) %d." length(sel) length(objs)))
    CA_cleanupSelectState()
    objs
  )
)

defun(CA_buildItems (objs)
  let((items obj box)
    items = nil
    foreach(obj objs
      box = CA_symbolBox(obj)
      if(box then items = cons(list(obj box) items))
    )
    reverse(items)
  )
)

defun(CA_moveSymbol (sym dx dy) errset(axlTransformObject(sym ?move list(dx dy)) t))

defun(CA_alignmentBounds (items)
  let((firstBox minX minY maxX maxY item box)
    firstBox = cadr(car(items))
    minX = CA_boxMinX(firstBox)
    minY = CA_boxMinY(firstBox)
    maxX = CA_boxMaxX(firstBox)
    maxY = CA_boxMaxY(firstBox)
    foreach(item items
      box = cadr(item)
      minX = min(minX CA_boxMinX(box))
      minY = min(minY CA_boxMinY(box))
      maxX = max(maxX CA_boxMaxX(box))
      maxY = max(maxY CA_boxMaxY(box))
    )
    list(minX minY maxX maxY)
  )
)

defun(CA_alignItems (items mode)
  let((bounds minX minY maxX maxY centerX centerY item sym box width height targetX targetY dx dy ok)
    bounds = CA_alignmentBounds(items)
    minX = car(bounds)
    minY = cadr(bounds)
    maxX = caddr(bounds)
    maxY = cadddr(bounds)
    centerX = quotient(plus(minX maxX) 2.0)
    centerY = quotient(plus(minY maxY) 2.0)
    ok = t
    foreach(item items
      sym = car(item)
      box = cadr(item)
      width = CA_boxWidth(box)
      height = CA_boxHeight(box)
      targetX = CA_boxCenterX(box)
      targetY = CA_boxCenterY(box)
      if(mode == "LEFT" then targetX = plus(minX quotient(width 2.0)))
      if(mode == "RIGHT" then targetX = difference(maxX quotient(width 2.0)))
      if(mode == "CENTERV" then targetX = centerX)
      if(mode == "TOP" then targetY = difference(maxY quotient(height 2.0)))
      if(mode == "BOTTOM" then targetY = plus(minY quotient(height 2.0)))
      if(mode == "CENTERH" then targetY = centerY)
      dx = difference(targetX CA_boxCenterX(box))
      dy = difference(targetY CA_boxCenterY(box))
      if(!CA_moveSymbol(sym dx dy) then ok = nil)
    )
    ok
  )
)

defun(CA_modeLabel (mode)
  cond(
    (mode == "LEFT" "Left align")
    (mode == "RIGHT" "Right align")
    (mode == "CENTERV" "Vertical center align")
    (mode == "TOP" "Top align")
    (mode == "BOTTOM" "Bottom align")
    (mode == "CENTERH" "Horizontal center align")
    (t "Unknown mode")
  )
)

defun(CA_applyMode (objs mode)
  let((items ok mark)
    if(length(objs) < 2 then
      axlMsgPut("CA: Select at least 2 package symbols.")
    else
      items = CA_buildItems(objs)
      if(length(items) < 2 then
        axlMsgPut("CA: Select at least 2 package symbols with usable extents.")
      else
        mark = axlDBTransactionStart()
        ok = CA_alignItems(items mode)
        if(ok then
          axlDBTransactionCommit(mark)
          axlMsgPut(sprintf(nil "CA: Done - %s, %d component(s). Spacing was unchanged." CA_modeLabel(mode) length(items)))
        else
          axlDBTransactionRollback(mark)
          axlMsgPut("CA: Move failed. No changes were kept.")
        )
      )
    )
  )
)

defun(CA_pickAndApply ()
  let((objs keepGoing result pendingCommand)
    if(CA_activeMode then
      CA_running = t
      keepGoing = t
      CA_modeChanged = nil
      CA_enterNeutralAppMode()
      result = errset(
        while(keepGoing && CA_running && CA_activeMode
          objs = CA_promptSymbols()
          if(length(objs) > 0 then
            CA_modeChanged = nil
            CA_applyMode(objs CA_activeMode)
          else if(CA_modeChanged then
            CA_modeChanged = nil
            axlMsgPut(strcat("CA: Switched to " CA_modeLabel(CA_activeMode) "."))
          else
            keepGoing = nil
            axlMsgPut("CA: Active mode stopped.")
          ))
        )
        t
      )
      CA_running = nil
      CA_cleanupSelectState()
      CA_restoreAppMode()
      if(CA_pendingModeCommand then
        pendingCommand = CA_pendingModeCommand
        CA_pendingModeCommand = nil
      )
      if(!result then axlMsgPut("CA: Active mode stopped by error. State reset."))
      if(pendingCommand then errset(axlShell(pendingCommand) t))
    else
      axlMsgPut("CA: Choose a mode button first.")
    )
  )
)

defun(CA_startMode (mode)
  if(CA_running then
    axlMsgPut(strcat("CA: Selection is active in " CA_modeLabel(CA_activeMode) ". Use the right-click menu to switch modes, or finish/cancel this selection before using form buttons."))
  else
    CA_cleanupSelectState()
    CA_setActiveMode(mode)
    CA_pickAndApply()
  )
)

defun(CA_startLeft () CA_startMode("LEFT"))
defun(CA_startRight () CA_startMode("RIGHT"))
defun(CA_startCenterV () CA_startMode("CENTERV"))
defun(CA_startTop () CA_startMode("TOP"))
defun(CA_startBottom () CA_startMode("BOTTOM"))
defun(CA_startCenterH () CA_startMode("CENTERH"))

defun(CA_formAction (form)
  case(form->curField
    ("Left_button" axlShell("component align left only"))
    ("Right_button" axlShell("component align right only"))
    ("CenterV_button" axlShell("component align center vertical only"))
    ("Top_button" axlShell("component align top only"))
    ("Bottom_button" axlShell("component align bottom only"))
    ("CenterH_button" axlShell("component align center horizontal only"))
  )
)

defun(CA_openForm ()
  CA_cleanupSelectState()
  if(CA_form then
    axlFormClose(CA_form)
    CA_form = nil
  )
  CA_form = axlFormCreate((gensym) CA_FORM_FILE nil 'CA_formAction t)
  if(CA_form then
    axlFormTitle(CA_form "Component Align")
    axlFormDisplay(CA_form)
    axlMsgPut("CA: Component Align opened. Choose a mode button.")
  else
    axlMsgPut(strcat("CA: Cannot open form file: " CA_FORM_FILE))
  )
)

defun(CA_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "component align")
      if(!item then
        routeMenu = '((popup "Skill-Tools") ("Component Align..." "component align"))
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

CA_addMenu()
axlMsgPut("Component Align SKILL loaded.")
