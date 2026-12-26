; component_align_distribute.il
; Align selected package symbols and distribute them with equal edge spacing.

CAD_FORM_FILE = "C:/User Files/Cadence/Allegro/component_align_distribute/component_align_distribute.form"
CAD_form = nil
CAD_activeMode = nil
CAD_running = nil
CAD_savedAppMode = nil
CAD_modeChanged = nil
CAD_pendingModeCommand = nil
CAD_LOADED = t

axlCmdRegister("component align distribute" 'CAD_openForm ?cmdType "interactive")
axlCmdRegister("component align left" 'CAD_startLeft ?cmdType "interactive")
axlCmdRegister("component align right" 'CAD_startRight ?cmdType "interactive")
axlCmdRegister("component align center vertical" 'CAD_startCenterV ?cmdType "interactive")
axlCmdRegister("component align top" 'CAD_startTop ?cmdType "interactive")
axlCmdRegister("component align bottom" 'CAD_startBottom ?cmdType "interactive")
axlCmdRegister("component align center horizontal" 'CAD_startCenterH ?cmdType "interactive")

defun(CAD_enterNeutralAppMode ()
  let((modeResult)
    CAD_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then
      CAD_savedAppMode = car(modeResult)
    )
    if(stringp(CAD_savedAppMode) then
      errset(axlUIAppMode('none) t)
    )
  )
)

defun(CAD_restoreAppMode ()
  if(stringp(CAD_savedAppMode) then
    errset(axlUIAppMode('set CAD_savedAppMode) t)
  )
  CAD_savedAppMode = nil
)

defun(CAD_cleanupSelectState ()
  axlUIPopupSet(nil)
  axlCancelEnterFun()
  axlClearSelSet()
  errset(axlCloseFindFilter() t)
)

defun(CAD_setActiveMode (mode)
  CAD_activeMode = mode
  CAD_modeChanged = t
  axlMsgPut(strcat("CAD: Mode active - " CAD_modeLabel(mode) "."))
)

defun(CAD_popupSwitchMode (mode command)
  CAD_setActiveMode(mode)
  CAD_pendingModeCommand = command
  CAD_running = nil
  axlCancelEnterFun()
)

defun(CAD_popupSetLeft ()
  CAD_popupSwitchMode("LEFT" "component align left")
)

defun(CAD_popupSetRight ()
  CAD_popupSwitchMode("RIGHT" "component align right")
)

defun(CAD_popupSetCenterV ()
  CAD_popupSwitchMode("CENTERV" "component align center vertical")
)

defun(CAD_popupSetTop ()
  CAD_popupSwitchMode("TOP" "component align top")
)

defun(CAD_popupSetBottom ()
  CAD_popupSwitchMode("BOTTOM" "component align bottom")
)

defun(CAD_popupSetCenterH ()
  CAD_popupSwitchMode("CENTERH" "component align center horizontal")
)

defun(CAD_popupModeLabel (mode label)
  if(CAD_activeMode == mode then
    strcat("*" label)
  else
    label
  )
)

defun(CAD_ptX (pt)
  car(pt)
)

defun(CAD_ptY (pt)
  cadr(pt)
)

defun(CAD_boxMinX (box)
  CAD_ptX(car(box))
)

defun(CAD_boxMinY (box)
  CAD_ptY(car(box))
)

defun(CAD_boxMaxX (box)
  CAD_ptX(cadr(box))
)

defun(CAD_boxMaxY (box)
  CAD_ptY(cadr(box))
)

defun(CAD_boxWidth (box)
  difference(CAD_boxMaxX(box) CAD_boxMinX(box))
)

defun(CAD_boxHeight (box)
  difference(CAD_boxMaxY(box) CAD_boxMinY(box))
)

defun(CAD_boxCenterX (box)
  quotient(plus(CAD_boxMinX(box) CAD_boxMaxX(box)) 2.0)
)

defun(CAD_boxCenterY (box)
  quotient(plus(CAD_boxMinY(box) CAD_boxMaxY(box)) 2.0)
)

defun(CAD_lessByCenterX (a b)
  lessp(CAD_boxCenterX(cadr(a)) CAD_boxCenterX(cadr(b)))
)

defun(CAD_lessByCenterY (a b)
  lessp(CAD_boxCenterY(cadr(a)) CAD_boxCenterY(cadr(b)))
)

defun(CAD_layerIsPlaceBound (layer)
  if(stringp(layer) &&
     (index(layer "PACKAGE GEOMETRY/PLACE_BOUND_") ||
      index(layer "PART GEOMETRY/PLACE_BOUND_")) then
    t
  else
    nil
  )
)

defun(CAD_objectExtents (obj)
  let((result box)
    box = nil
    if(obj then
      result = errset(axlDBGetExtents(obj nil) t)
      if(result then
        box = car(result)
      )
    )
    box
  )
)

defun(CAD_mergeBoxes (boxA boxB)
  if(boxA then
    if(boxB then
      list(
        list(min(CAD_boxMinX(boxA) CAD_boxMinX(boxB)) min(CAD_boxMinY(boxA) CAD_boxMinY(boxB)))
        list(max(CAD_boxMaxX(boxA) CAD_boxMaxX(boxB)) max(CAD_boxMaxY(boxA) CAD_boxMaxY(boxB)))
      )
    else
      boxA
    )
  else
    boxB
  )
)

defun(CAD_symbolPlaceBoundBox (sym)
  let((box child objTypeValue layerValue childBox)
    box = nil
    if(sym then
      foreach(child sym->children
        objTypeValue = errset(child->objType t)
        layerValue = errset(child->layer t)
        if(objTypeValue && car(objTypeValue) == "shape" &&
           layerValue && CAD_layerIsPlaceBound(car(layerValue)) then
          childBox = CAD_objectExtents(child)
          if(childBox then
            box = CAD_mergeBoxes(box childBox)
          )
        )
      )
    )
    box
  )
)

defun(CAD_symbolBox (sym)
  let((box)
    box = CAD_symbolPlaceBoundBox(sym)
    if(!box then
      box = CAD_objectExtents(sym)
    )
    box
  )
)

defun(CAD_symbolObject (obj)
  let((sym objTypeValue symValue box)
    sym = nil
    if(obj then
      objTypeValue = errset(obj->objType t)
      if(objTypeValue && car(objTypeValue) == "symbol" then
        box = CAD_symbolBox(obj)
        if(box then
          sym = obj
        )
      else
        symValue = errset(obj->symbol t)
        if(symValue && car(symValue) then
          sym = CAD_symbolObject(car(symValue))
        )
      )
    )
    sym
  )
)

defun(CAD_symbolsFromList (sel)
  let((objs obj sym box)
    objs = nil
    foreach(obj sel
      sym = CAD_symbolObject(obj)
      if(sym then
        box = CAD_symbolBox(sym)
        if(box && !member(sym objs) then
          objs = cons(sym objs)
        )
      )
    )
    reverse(objs)
  )
)

defun(CAD_promptSymbols ()
  let((popup sel objs)
    CAD_cleanupSelectState()
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("symbols")
      ?onButtons list("symbols")
    )

    popup = axlUIPopupDefine(nil
      list(
        list("Done" 'axlFinishEnterFun)
        list(CAD_popupModeLabel("LEFT" "Left align + vertical spacing") 'CAD_popupSetLeft)
        list(CAD_popupModeLabel("RIGHT" "Right align + vertical spacing") 'CAD_popupSetRight)
        list(CAD_popupModeLabel("CENTERV" "Vertical align + vertical spacing") 'CAD_popupSetCenterV)
        list(CAD_popupModeLabel("TOP" "Top align + horizontal spacing") 'CAD_popupSetTop)
        list(CAD_popupModeLabel("BOTTOM" "Bottom align + horizontal spacing") 'CAD_popupSetBottom)
        list(CAD_popupModeLabel("CENTERH" "Horizontal align + horizontal spacing") 'CAD_popupSetCenterH)
        list("Cancel" 'axlCancelEnterFun)
      )
    )
    axlUIPopupSet(popup)

    sel = axlGetSelSet(axlSelect(?groupMode nil ?prompt "Select package symbols, window-select is OK, then right-click Done."))
    objs = CAD_symbolsFromList(sel)
    axlMsgPut(sprintf(nil "CAD: Raw selected %d object(s), usable symbol(s) %d." length(sel) length(objs)))
    CAD_cleanupSelectState()
    objs
  )
)

defun(CAD_buildItems (objs sortAxis)
  let((items obj box)
    items = nil
    foreach(obj objs
      box = CAD_symbolBox(obj)
      if(box then
        items = cons(list(obj box) items)
      )
    )
    if(sortAxis == "X" then
      sort(items 'CAD_lessByCenterX)
    else
      sort(items 'CAD_lessByCenterY)
    )
  )
)

defun(CAD_sumHeights (items)
  let((total item)
    total = 0.0
    foreach(item items
      total = plus(total CAD_boxHeight(cadr(item)))
    )
    total
  )
)

defun(CAD_sumWidths (items)
  let((total item)
    total = 0.0
    foreach(item items
      total = plus(total CAD_boxWidth(cadr(item)))
    )
    total
  )
)

defun(CAD_avgCenterX (items)
  let((total count item)
    total = 0.0
    count = 0
    foreach(item items
      total = plus(total CAD_boxCenterX(cadr(item)))
      count = plus(count 1)
    )
    quotient(total count)
  )
)

defun(CAD_avgCenterY (items)
  let((total count item)
    total = 0.0
    count = 0
    foreach(item items
      total = plus(total CAD_boxCenterY(cadr(item)))
      count = plus(count 1)
    )
    quotient(total count)
  )
)

defun(CAD_moveSymbol (sym dx dy)
  let((ok)
    ok = errset(axlTransformObject(sym ?move list(dx dy)) t)
    ok
  )
)

defun(CAD_distributeVertical (items alignMode)
  let((n firstBox lastBox firstTop lastBottom innerTotal gap firstCenterY lastCenterY centerStep targetLeft targetRight targetCenterX curBottom i item sym box width height targetX targetY dx dy moved ok useCenterSpacing)
    ok = t
    useCenterSpacing = nil
    n = length(items)
    firstBox = cadr(car(items))
    lastBox = cadr(nth(sub1(n) items))
    firstCenterY = CAD_boxCenterY(firstBox)
    lastCenterY = CAD_boxCenterY(lastBox)
    centerStep = quotient(difference(lastCenterY firstCenterY) sub1(n))
    firstTop = CAD_boxMaxY(firstBox)
    lastBottom = CAD_boxMinY(lastBox)
    innerTotal = 0.0
    for(i 1 difference(n 2)
      item = nth(i items)
      innerTotal = plus(innerTotal CAD_boxHeight(cadr(item)))
    )
    gap = quotient(difference(difference(lastBottom firstTop) innerTotal) sub1(n))
    if(gap < 0.0 then
      axlMsgPut("CAD: Not enough vertical edge space; using center-to-center spacing.")
      useCenterSpacing = t
    )

    targetLeft = CAD_boxMinX(firstBox)
    targetRight = CAD_boxMaxX(firstBox)
    foreach(item items
      box = cadr(item)
      targetLeft = min(targetLeft CAD_boxMinX(box))
      targetRight = max(targetRight CAD_boxMaxX(box))
    )
    targetCenterX = quotient(plus(targetLeft targetRight) 2.0)

    if(ok then
      curBottom = plus(firstTop gap)
      for(i 0 sub1(n)
        item = nth(i items)
        sym = car(item)
        box = cadr(item)
        width = CAD_boxWidth(box)
        height = CAD_boxHeight(box)
        if(useCenterSpacing then
          targetY = plus(firstCenterY times(i centerStep))
        else if(i == 0 || i == sub1(n) then
          targetY = CAD_boxCenterY(box)
        else
          targetY = plus(curBottom quotient(height 2.0))
        ))
        if(alignMode == "LEFT" then
          targetX = plus(targetLeft quotient(width 2.0))
        else if(alignMode == "RIGHT" then
          targetX = difference(targetRight quotient(width 2.0))
        else
          targetX = targetCenterX
        ))
        dx = difference(targetX CAD_boxCenterX(box))
        dy = difference(targetY CAD_boxCenterY(box))
        moved = CAD_moveSymbol(sym dx dy)
        if(!moved then
          ok = nil
        )
        if(!useCenterSpacing && i > 0 && i < sub1(n) then
          curBottom = plus(curBottom height gap)
        )
      )
    )
    ok
  )
)

defun(CAD_distributeHorizontal (items alignMode)
  let((n firstBox lastBox firstRight lastLeft innerTotal gap firstCenterX lastCenterX centerStep targetTop targetBottom targetCenterY curLeft i item sym box width height targetX targetY dx dy moved ok useCenterSpacing)
    ok = t
    useCenterSpacing = nil
    n = length(items)
    firstBox = cadr(car(items))
    lastBox = cadr(nth(sub1(n) items))
    firstCenterX = CAD_boxCenterX(firstBox)
    lastCenterX = CAD_boxCenterX(lastBox)
    centerStep = quotient(difference(lastCenterX firstCenterX) sub1(n))
    firstRight = CAD_boxMaxX(firstBox)
    lastLeft = CAD_boxMinX(lastBox)
    innerTotal = 0.0
    for(i 1 difference(n 2)
      item = nth(i items)
      innerTotal = plus(innerTotal CAD_boxWidth(cadr(item)))
    )
    gap = quotient(difference(difference(lastLeft firstRight) innerTotal) sub1(n))
    if(gap < 0.0 then
      axlMsgPut("CAD: Not enough horizontal edge space; using center-to-center spacing.")
      useCenterSpacing = t
    )

    targetBottom = CAD_boxMinY(firstBox)
    targetTop = CAD_boxMaxY(firstBox)
    foreach(item items
      box = cadr(item)
      targetBottom = min(targetBottom CAD_boxMinY(box))
      targetTop = max(targetTop CAD_boxMaxY(box))
    )
    targetCenterY = quotient(plus(targetBottom targetTop) 2.0)

    if(ok then
      curLeft = plus(firstRight gap)
      for(i 0 sub1(n)
        item = nth(i items)
        sym = car(item)
        box = cadr(item)
        width = CAD_boxWidth(box)
        height = CAD_boxHeight(box)
        if(useCenterSpacing then
          targetX = plus(firstCenterX times(i centerStep))
        else if(i == 0 || i == sub1(n) then
          targetX = CAD_boxCenterX(box)
        else
          targetX = plus(curLeft quotient(width 2.0))
        ))
        if(alignMode == "TOP" then
          targetY = difference(targetTop quotient(height 2.0))
        else if(alignMode == "BOTTOM" then
          targetY = plus(targetBottom quotient(height 2.0))
        else
          targetY = targetCenterY
        ))
        dx = difference(targetX CAD_boxCenterX(box))
        dy = difference(targetY CAD_boxCenterY(box))
        moved = CAD_moveSymbol(sym dx dy)
        if(!moved then
          ok = nil
        )
        if(!useCenterSpacing && i > 0 && i < sub1(n) then
          curLeft = plus(curLeft width gap)
        )
      )
    )
    ok
  )
)

defun(CAD_alignTwoVertical (items alignMode)
  let((boxA boxB targetLeft targetRight targetCenter item sym box width targetX dx ok)
    boxA = cadr(car(items))
    boxB = cadr(cadr(items))
    targetLeft = min(CAD_boxMinX(boxA) CAD_boxMinX(boxB))
    targetRight = max(CAD_boxMaxX(boxA) CAD_boxMaxX(boxB))
    targetCenter = quotient(plus(targetLeft targetRight) 2.0)
    ok = t

    foreach(item items
      sym = car(item)
      box = cadr(item)
      width = CAD_boxWidth(box)
      if(alignMode == "LEFT" then
        targetX = plus(targetLeft quotient(width 2.0))
      else if(alignMode == "RIGHT" then
        targetX = difference(targetRight quotient(width 2.0))
      else
        targetX = targetCenter
      ))
      dx = difference(targetX CAD_boxCenterX(box))
      if(!CAD_moveSymbol(sym dx 0.0) then
        ok = nil
      )
    )
    ok
  )
)

defun(CAD_alignTwoHorizontal (items alignMode)
  let((boxA boxB targetBottom targetTop targetCenter item sym box height targetY dy ok)
    boxA = cadr(car(items))
    boxB = cadr(cadr(items))
    targetBottom = min(CAD_boxMinY(boxA) CAD_boxMinY(boxB))
    targetTop = max(CAD_boxMaxY(boxA) CAD_boxMaxY(boxB))
    targetCenter = quotient(plus(targetBottom targetTop) 2.0)
    ok = t

    foreach(item items
      sym = car(item)
      box = cadr(item)
      height = CAD_boxHeight(box)
      if(alignMode == "TOP" then
        targetY = difference(targetTop quotient(height 2.0))
      else if(alignMode == "BOTTOM" then
        targetY = plus(targetBottom quotient(height 2.0))
      else
        targetY = targetCenter
      ))
      dy = difference(targetY CAD_boxCenterY(box))
      if(!CAD_moveSymbol(sym 0.0 dy) then
        ok = nil
      )
    )
    ok
  )
)

defun(CAD_modeLabel (mode)
  cond(
    (mode == "LEFT" "Left align + vertical equal spacing")
    (mode == "RIGHT" "Right align + vertical equal spacing")
    (mode == "CENTERV" "Center align + vertical equal spacing")
    (mode == "TOP" "Top align + horizontal equal spacing")
    (mode == "BOTTOM" "Bottom align + horizontal equal spacing")
    (mode == "CENTERH" "Center align + horizontal equal spacing")
    (t "Unknown mode")
  )
)

defun(CAD_applyMode (objs mode)
  let((items ok mark)
    if(length(objs) < 2 then
      axlMsgPut("CAD: Select at least 2 package symbols.")
    else
      mark = axlDBTransactionStart()
      if(mode == "LEFT" || mode == "RIGHT" || mode == "CENTERV" then
        items = CAD_buildItems(objs "Y")
        if(length(items) == 2 then
          ok = CAD_alignTwoVertical(items mode)
        else
          ok = CAD_distributeVertical(items mode)
        )
      else
        items = CAD_buildItems(objs "X")
        if(length(items) == 2 then
          ok = CAD_alignTwoHorizontal(items mode)
        else
          ok = CAD_distributeHorizontal(items mode)
        )
      )
      if(ok then
        axlDBTransactionCommit(mark)
        axlMsgPut(sprintf(nil "CAD: Done - %s, %d component(s)." CAD_modeLabel(mode) length(objs)))
      else
        axlDBTransactionRollback(mark)
        axlMsgPut("CAD: Move failed. No changes were kept.")
      )
    )
  )
)

defun(CAD_pickAndApply ()
  let((objs mode keepGoing result pendingCommand)
    if(CAD_activeMode then
      CAD_running = t
      keepGoing = t
      CAD_modeChanged = nil
      CAD_enterNeutralAppMode()
      result = errset(
        while(keepGoing && CAD_running && CAD_activeMode
          mode = CAD_activeMode
          objs = CAD_promptSymbols()
          if(length(objs) > 0 then
            CAD_modeChanged = nil
            CAD_applyMode(objs CAD_activeMode)
          else
            if(CAD_modeChanged then
              CAD_modeChanged = nil
              axlMsgPut(strcat("CAD: Switched to " CAD_modeLabel(CAD_activeMode) "."))
            else
              keepGoing = nil
              axlMsgPut("CAD: Active mode stopped.")
            )
          )
        )
        t
      )
      CAD_running = nil
      CAD_cleanupSelectState()
      CAD_restoreAppMode()
      if(CAD_pendingModeCommand then
        pendingCommand = CAD_pendingModeCommand
        CAD_pendingModeCommand = nil
      )
      if(!result then
        axlMsgPut("CAD: Active mode stopped by error. State reset.")
      )
      if(pendingCommand then
        errset(axlShell(pendingCommand) t)
      )
    else
      axlMsgPut("CAD: Choose a mode button first.")
    )
  )
)

defun(CAD_startMode (mode)
  if(CAD_running then
    axlMsgPut(strcat("CAD: Selection is active in " CAD_modeLabel(CAD_activeMode) ". Use the right-click menu to switch modes, or finish/cancel this selection before using form buttons."))
  else
    CAD_cleanupSelectState()
    CAD_setActiveMode(mode)
    CAD_pickAndApply()
  )
)

defun(CAD_startLeft ()
  CAD_startMode("LEFT")
)

defun(CAD_startRight ()
  CAD_startMode("RIGHT")
)

defun(CAD_startCenterV ()
  CAD_startMode("CENTERV")
)

defun(CAD_startTop ()
  CAD_startMode("TOP")
)

defun(CAD_startBottom ()
  CAD_startMode("BOTTOM")
)

defun(CAD_startCenterH ()
  CAD_startMode("CENTERH")
)

defun(CAD_formAction (form)
  case(form->curField
    ("Left_button" axlShell("component align left"))
    ("Right_button" axlShell("component align right"))
    ("CenterV_button" axlShell("component align center vertical"))
    ("Top_button" axlShell("component align top"))
    ("Bottom_button" axlShell("component align bottom"))
    ("CenterH_button" axlShell("component align center horizontal"))
  )
)

defun(CAD_openForm ()
  CAD_cleanupSelectState()
  if(CAD_form then
    axlFormClose(CAD_form)
    CAD_form = nil
  )
  CAD_form = axlFormCreate((gensym) CAD_FORM_FILE nil 'CAD_formAction t)
  if(CAD_form then
    axlFormTitle(CAD_form "Component Align / Distribute")
    axlFormDisplay(CAD_form)
    axlMsgPut("CAD: Component Align / Distribute opened. Choose a mode button.")
  else
    axlMsgPut(strcat("CAD: Cannot open form file: " CAD_FORM_FILE))
  )
)

defun(CAD_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "component align distribute")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Component Align/Distribute..." "component align distribute")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

CAD_addMenu()
axlMsgPut("Component Align/Distribute SKILL loaded.")
