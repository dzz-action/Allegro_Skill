; component_align_spread_distribute.il
; Align selected package symbols and distribute them with equal edge spacing.
; If the selected outer symbols are too close, expand the run so symbols do not overlap.

CASD_FORM_FILE = "C:/User Files/Cadence/Allegro/component_align_spread/component_align_spread_distribute.form"
CASD_form = nil
CASD_activeMode = nil
CASD_running = nil
CASD_savedAppMode = nil
CASD_modeChanged = nil
CASD_pendingModeCommand = nil
CASD_MIN_GAP = 3.0

if(!boundp('CAD_LOADED) || !CAD_LOADED then
  load("C:/User Files/Cadence/Allegro/component_align_distribute/component_align_distribute.il")
)

axlCmdRegister("component align spread" 'CASD_openForm ?cmdType "interactive")
axlCmdRegister("component spread left" 'CASD_startLeft ?cmdType "interactive")
axlCmdRegister("component spread right" 'CASD_startRight ?cmdType "interactive")
axlCmdRegister("component spread center vertical" 'CASD_startCenterV ?cmdType "interactive")
axlCmdRegister("component spread top" 'CASD_startTop ?cmdType "interactive")
axlCmdRegister("component spread bottom" 'CASD_startBottom ?cmdType "interactive")
axlCmdRegister("component spread center horizontal" 'CASD_startCenterH ?cmdType "interactive")

defun(CASD_enterNeutralAppMode ()
  let((modeResult)
    CASD_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then
      CASD_savedAppMode = car(modeResult)
    )
    if(stringp(CASD_savedAppMode) then
      errset(axlUIAppMode('none) t)
    )
  )
)

defun(CASD_restoreAppMode ()
  if(stringp(CASD_savedAppMode) then
    errset(axlUIAppMode('set CASD_savedAppMode) t)
  )
  CASD_savedAppMode = nil
)

defun(CASD_cleanupSelectState ()
  axlUIPopupSet(nil)
  axlCancelEnterFun()
  axlClearSelSet()
  errset(axlCloseFindFilter() t)
)

defun(CASD_setActiveMode (mode)
  CASD_activeMode = mode
  CASD_modeChanged = t
  axlMsgPut(strcat("CASD: Mode active - " CASD_modeLabel(mode) "."))
)

defun(CASD_popupSwitchMode (mode command)
  CASD_setActiveMode(mode)
  CASD_pendingModeCommand = command
  CASD_running = nil
  axlCancelEnterFun()
)

defun(CASD_popupSetLeft ()
  CASD_popupSwitchMode("LEFT" "component spread left")
)

defun(CASD_popupSetRight ()
  CASD_popupSwitchMode("RIGHT" "component spread right")
)

defun(CASD_popupSetCenterV ()
  CASD_popupSwitchMode("CENTERV" "component spread center vertical")
)

defun(CASD_popupSetTop ()
  CASD_popupSwitchMode("TOP" "component spread top")
)

defun(CASD_popupSetBottom ()
  CASD_popupSwitchMode("BOTTOM" "component spread bottom")
)

defun(CASD_popupSetCenterH ()
  CASD_popupSwitchMode("CENTERH" "component spread center horizontal")
)

defun(CASD_setGap (gap)
  CASD_MIN_GAP = gap
  axlMsgPut(sprintf(nil "CASD: Target edge gap changed to %.1f." CASD_MIN_GAP))
)

defun(CASD_popupSetGap1 ()
  CASD_setGap(1.0)
)

defun(CASD_popupSetGap2 ()
  CASD_setGap(2.0)
)

defun(CASD_popupSetGap3 ()
  CASD_setGap(3.0)
)

defun(CASD_popupSetGap4 ()
  CASD_setGap(4.0)
)

defun(CASD_popupSetGap5 ()
  CASD_setGap(5.0)
)

defun(CASD_popupGapLabel (gap)
  if(CASD_MIN_GAP == gap then
    sprintf(nil "*Change Gap %.0f" gap)
  else
    sprintf(nil "Change Gap %.0f" gap)
  )
)

defun(CASD_popupModeLabel (mode label)
  if(CASD_activeMode == mode then
    strcat("*" label)
  else
    label
  )
)

defun(CASD_promptSymbols ()
  let((popup sel objs)
    CASD_cleanupSelectState()
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("symbols")
      ?onButtons list("symbols")
    )

    popup = axlUIPopupDefine(nil
      list(
        list("Done" 'axlFinishEnterFun)
        list(CASD_popupModeLabel("LEFT" "Left align + vertical no-overlap spacing") 'CASD_popupSetLeft)
        list(CASD_popupModeLabel("RIGHT" "Right align + vertical no-overlap spacing") 'CASD_popupSetRight)
        list(CASD_popupModeLabel("CENTERV" "Vertical align + vertical no-overlap spacing") 'CASD_popupSetCenterV)
        list(CASD_popupModeLabel("TOP" "Top align + horizontal no-overlap spacing") 'CASD_popupSetTop)
        list(CASD_popupModeLabel("BOTTOM" "Bottom align + horizontal no-overlap spacing") 'CASD_popupSetBottom)
        list(CASD_popupModeLabel("CENTERH" "Horizontal align + horizontal no-overlap spacing") 'CASD_popupSetCenterH)
        list(CASD_popupGapLabel(1.0) 'CASD_popupSetGap1)
        list(CASD_popupGapLabel(2.0) 'CASD_popupSetGap2)
        list(CASD_popupGapLabel(3.0) 'CASD_popupSetGap3)
        list(CASD_popupGapLabel(4.0) 'CASD_popupSetGap4)
        list(CASD_popupGapLabel(5.0) 'CASD_popupSetGap5)
        list("Cancel" 'axlCancelEnterFun)
      )
    )
    axlUIPopupSet(popup)

    sel = axlGetSelSet(axlSelect(?groupMode nil ?prompt "Select package symbols, window-select is OK, then right-click Done."))
    objs = CAD_symbolsFromList(sel)
    axlMsgPut(sprintf(nil "CASD: Raw selected %d object(s), usable symbol(s) %d." length(sel) length(objs)))
    CASD_cleanupSelectState()
    objs
  )
)

defun(CASD_distributeVertical (items alignMode)
  let((n firstBox firstTop gap targetLeft targetRight targetCenterX curBottom i item sym box width height targetX targetY dx dy moved ok)
    ok = t
    n = length(items)
    firstBox = cadr(car(items))
    firstTop = CAD_boxMaxY(firstBox)
    gap = CASD_MIN_GAP

    targetLeft = CAD_boxMinX(firstBox)
    targetRight = CAD_boxMaxX(firstBox)
    foreach(item items
      box = cadr(item)
      targetLeft = min(targetLeft CAD_boxMinX(box))
      targetRight = max(targetRight CAD_boxMaxX(box))
    )
    targetCenterX = quotient(plus(targetLeft targetRight) 2.0)

    curBottom = firstTop
    for(i 0 sub1(n)
      item = nth(i items)
      sym = car(item)
      box = cadr(item)
      width = CAD_boxWidth(box)
      height = CAD_boxHeight(box)
      if(i == 0 then
        targetY = CAD_boxCenterY(box)
      else
        curBottom = plus(curBottom gap)
        targetY = plus(curBottom quotient(height 2.0))
      )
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
      if(i > 0 then
        curBottom = plus(curBottom height)
      )
    )

    axlMsgPut(sprintf(nil "CASD: Vertical target edge gap %.1f." gap))
    ok
  )
)

defun(CASD_distributeHorizontal (items alignMode)
  let((n firstBox firstRight gap targetTop targetBottom targetCenterY curLeft i item sym box width height targetX targetY dx dy moved ok)
    ok = t
    n = length(items)
    firstBox = cadr(car(items))
    firstRight = CAD_boxMaxX(firstBox)
    gap = CASD_MIN_GAP

    targetBottom = CAD_boxMinY(firstBox)
    targetTop = CAD_boxMaxY(firstBox)
    foreach(item items
      box = cadr(item)
      targetBottom = min(targetBottom CAD_boxMinY(box))
      targetTop = max(targetTop CAD_boxMaxY(box))
    )
    targetCenterY = quotient(plus(targetBottom targetTop) 2.0)

    curLeft = firstRight
    for(i 0 sub1(n)
      item = nth(i items)
      sym = car(item)
      box = cadr(item)
      width = CAD_boxWidth(box)
      height = CAD_boxHeight(box)
      if(i == 0 then
        targetX = CAD_boxCenterX(box)
      else
        curLeft = plus(curLeft gap)
        targetX = plus(curLeft quotient(width 2.0))
      )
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
      if(i > 0 then
        curLeft = plus(curLeft width)
      )
    )

    axlMsgPut(sprintf(nil "CASD: Horizontal target edge gap %.1f." gap))
    ok
  )
)

defun(CASD_modeLabel (mode)
  cond(
    (mode == "LEFT" "Left align + vertical no-overlap spacing")
    (mode == "RIGHT" "Right align + vertical no-overlap spacing")
    (mode == "CENTERV" "Vertical align + vertical no-overlap spacing")
    (mode == "TOP" "Top align + horizontal no-overlap spacing")
    (mode == "BOTTOM" "Bottom align + horizontal no-overlap spacing")
    (mode == "CENTERH" "Horizontal align + horizontal no-overlap spacing")
    (t "Unknown mode")
  )
)

defun(CASD_applyMode (objs mode)
  let((items ok mark)
    if(length(objs) < 2 then
      axlMsgPut("CASD: Select at least 2 package symbols.")
    else
      mark = axlDBTransactionStart()
      if(mode == "LEFT" || mode == "RIGHT" || mode == "CENTERV" then
        items = CAD_buildItems(objs "Y")
        ok = CASD_distributeVertical(items mode)
      else
        items = CAD_buildItems(objs "X")
        ok = CASD_distributeHorizontal(items mode)
      )
      if(ok then
        axlDBTransactionCommit(mark)
        axlMsgPut(sprintf(nil "CASD: Done - %s, %d component(s)." CASD_modeLabel(mode) length(objs)))
      else
        axlDBTransactionRollback(mark)
        axlMsgPut("CASD: Move failed. No changes were kept.")
      )
    )
  )
)

defun(CASD_pickAndApply ()
  let((objs mode keepGoing result pendingCommand)
    if(CASD_activeMode then
      CASD_running = t
      keepGoing = t
      CASD_modeChanged = nil
      CASD_enterNeutralAppMode()
      result = errset(
        while(keepGoing && CASD_running && CASD_activeMode
          mode = CASD_activeMode
          objs = CASD_promptSymbols()
          if(length(objs) > 0 then
            CASD_modeChanged = nil
            CASD_applyMode(objs mode)
          else
            if(CASD_modeChanged then
              CASD_modeChanged = nil
              axlMsgPut(strcat("CASD: Switched to " CASD_modeLabel(CASD_activeMode) "."))
            else
              keepGoing = nil
              axlMsgPut("CASD: Active mode stopped.")
            )
          )
        )
        t
      )
      CASD_running = nil
      CASD_cleanupSelectState()
      CASD_restoreAppMode()
      if(CASD_pendingModeCommand then
        pendingCommand = CASD_pendingModeCommand
        CASD_pendingModeCommand = nil
      )
      if(!result then
        axlMsgPut("CASD: Active mode stopped by error. State reset.")
      )
      if(pendingCommand then
        errset(axlShell(pendingCommand) t)
      )
    else
      axlMsgPut("CASD: Choose a mode button first.")
    )
  )
)

defun(CASD_startMode (mode)
  if(CASD_running then
    axlMsgPut(strcat("CASD: Selection is active in " CASD_modeLabel(CASD_activeMode) ". Use the right-click menu to switch modes, or finish/cancel this selection before using form buttons."))
  else
    CASD_cleanupSelectState()
    CASD_setActiveMode(mode)
    CASD_pickAndApply()
  )
)

defun(CASD_startLeft ()
  CASD_startMode("LEFT")
)

defun(CASD_startRight ()
  CASD_startMode("RIGHT")
)

defun(CASD_startCenterV ()
  CASD_startMode("CENTERV")
)

defun(CASD_startTop ()
  CASD_startMode("TOP")
)

defun(CASD_startBottom ()
  CASD_startMode("BOTTOM")
)

defun(CASD_startCenterH ()
  CASD_startMode("CENTERH")
)

defun(CASD_formAction (form)
  case(form->curField
    ("Left_button" axlShell("component spread left"))
    ("Right_button" axlShell("component spread right"))
    ("CenterV_button" axlShell("component spread center vertical"))
    ("Top_button" axlShell("component spread top"))
    ("Bottom_button" axlShell("component spread bottom"))
    ("CenterH_button" axlShell("component spread center horizontal"))
  )
)

defun(CASD_openForm ()
  CASD_cleanupSelectState()
  if(CASD_form then
    axlFormClose(CASD_form)
    CASD_form = nil
  )
  CASD_form = axlFormCreate((gensym) CASD_FORM_FILE nil 'CASD_formAction t)
  if(CASD_form then
    axlFormTitle(CASD_form "Component Align / Spread")
    axlFormDisplay(CASD_form)
    axlMsgPut("CASD: Component Align / Spread opened. Choose a mode button.")
  else
    axlMsgPut(strcat("CASD: Cannot open form file: " CASD_FORM_FILE))
  )
)

defun(CASD_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "component align spread")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Component Align/Spread..." "component align spread")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

CASD_addMenu()
axlMsgPut("Component Align/Spread SKILL loaded.")
