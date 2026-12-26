; TextAlignSpread.il
; Align selected text objects and spread them with a target edge-to-edge gap.

TAS_FORM_FILE = "C:/User Files/Cadence/Allegro/text_align_spread/TextAlignSpread.form"
TAS_form = nil
TAS_activeMode = nil
TAS_running = nil
TAS_savedAppMode = nil
TAS_modeChanged = nil
TAS_pendingModeCommand = nil
TAS_TARGET_GAP = 0.0

axlCmdRegister("text align spread" 'TAS_openForm ?cmdType "interactive")
axlCmdRegister("TextAlignSpread" 'TAS_openForm ?cmdType "interactive")
axlCmdRegister("text spread left" 'TAS_startLeft ?cmdType "interactive")
axlCmdRegister("text spread right" 'TAS_startRight ?cmdType "interactive")
axlCmdRegister("text spread center vertical" 'TAS_startCenterV ?cmdType "interactive")
axlCmdRegister("text spread top" 'TAS_startTop ?cmdType "interactive")
axlCmdRegister("text spread bottom" 'TAS_startBottom ?cmdType "interactive")
axlCmdRegister("text spread center horizontal" 'TAS_startCenterH ?cmdType "interactive")

defun(TAS_ptX (pt)
  car(pt)
)

defun(TAS_ptY (pt)
  cadr(pt)
)

defun(TAS_boxMinX (box)
  TAS_ptX(car(box))
)

defun(TAS_boxMinY (box)
  TAS_ptY(car(box))
)

defun(TAS_boxMaxX (box)
  TAS_ptX(cadr(box))
)

defun(TAS_boxMaxY (box)
  TAS_ptY(cadr(box))
)

defun(TAS_boxWidth (box)
  difference(TAS_boxMaxX(box) TAS_boxMinX(box))
)

defun(TAS_boxHeight (box)
  difference(TAS_boxMaxY(box) TAS_boxMinY(box))
)

defun(TAS_boxCenterX (box)
  quotient(plus(TAS_boxMinX(box) TAS_boxMaxX(box)) 2.0)
)

defun(TAS_boxCenterY (box)
  quotient(plus(TAS_boxMinY(box) TAS_boxMaxY(box)) 2.0)
)

defun(TAS_lessByCenterX (a b)
  lessp(TAS_boxCenterX(cadr(a)) TAS_boxCenterX(cadr(b)))
)

defun(TAS_lessByCenterY (a b)
  lessp(TAS_boxCenterY(cadr(a)) TAS_boxCenterY(cadr(b)))
)

defun(TAS_objectExtents (obj)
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

defun(TAS_textObject (obj)
  let((objTypeValue box)
    if(obj then
      objTypeValue = errset(obj->objType t)
      if(objTypeValue && car(objTypeValue) == "text" then
        box = TAS_objectExtents(obj)
        if(box then
          obj
        else
          nil
        )
      else
        nil
      )
    else
      nil
    )
  )
)

defun(TAS_textsFromList (sel)
  let((objs obj txt)
    objs = nil
    foreach(obj sel
      txt = TAS_textObject(obj)
      if(txt && !member(txt objs) then
        objs = cons(txt objs)
      )
    )
    reverse(objs)
  )
)

defun(TAS_buildItems (objs sortAxis)
  let((items obj box)
    items = nil
    foreach(obj objs
      box = TAS_objectExtents(obj)
      if(box then
        items = cons(list(obj box) items)
      )
    )
    if(sortAxis == "X" then
      sort(items 'TAS_lessByCenterX)
    else
      sort(items 'TAS_lessByCenterY)
    )
  )
)

defun(TAS_moveText (txt dx dy)
  let((ok)
    ok = errset(axlTransformObject(txt ?move list(dx dy)) t)
    ok
  )
)

defun(TAS_enterNeutralAppMode ()
  let((modeResult)
    TAS_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then
      TAS_savedAppMode = car(modeResult)
    )
    if(stringp(TAS_savedAppMode) then
      errset(axlUIAppMode('none) t)
    )
  )
)

defun(TAS_restoreAppMode ()
  if(stringp(TAS_savedAppMode) then
    errset(axlUIAppMode('set TAS_savedAppMode) t)
  )
  TAS_savedAppMode = nil
)

defun(TAS_cleanupSelectState ()
  axlUIPopupSet(nil)
  axlCancelEnterFun()
  axlClearSelSet()
  errset(axlCloseFindFilter() t)
)

defun(TAS_setActiveMode (mode)
  TAS_activeMode = mode
  TAS_modeChanged = t
  axlMsgPut(strcat("TAS: Mode active - " TAS_modeLabel(mode) "."))
)

defun(TAS_popupSwitchMode (mode command)
  TAS_setActiveMode(mode)
  TAS_pendingModeCommand = command
  TAS_running = nil
  axlCancelEnterFun()
)

defun(TAS_popupSetLeft ()
  TAS_popupSwitchMode("LEFT" "text spread left")
)

defun(TAS_popupSetRight ()
  TAS_popupSwitchMode("RIGHT" "text spread right")
)

defun(TAS_popupSetCenterV ()
  TAS_popupSwitchMode("CENTERV" "text spread center vertical")
)

defun(TAS_popupSetTop ()
  TAS_popupSwitchMode("TOP" "text spread top")
)

defun(TAS_popupSetBottom ()
  TAS_popupSwitchMode("BOTTOM" "text spread bottom")
)

defun(TAS_popupSetCenterH ()
  TAS_popupSwitchMode("CENTERH" "text spread center horizontal")
)

defun(TAS_setGap (gap)
  TAS_TARGET_GAP = gap
  axlMsgPut(sprintf(nil "TAS: Target edge gap changed to %.1f." TAS_TARGET_GAP))
)

defun(TAS_popupSetGap0 ()
  TAS_setGap(0.0)
)

defun(TAS_popupSetGap1 ()
  TAS_setGap(1.0)
)

defun(TAS_popupSetGap2 ()
  TAS_setGap(2.0)
)

defun(TAS_popupSetGap3 ()
  TAS_setGap(3.0)
)

defun(TAS_popupSetGap4 ()
  TAS_setGap(4.0)
)

defun(TAS_popupSetGap5 ()
  TAS_setGap(5.0)
)

defun(TAS_popupGapLabel (gap)
  if(TAS_TARGET_GAP == gap then
    sprintf(nil "*Change Gap %.0f" gap)
  else
    sprintf(nil "Change Gap %.0f" gap)
  )
)

defun(TAS_popupModeLabel (mode label)
  if(TAS_activeMode == mode then
    strcat("*" label)
  else
    label
  )
)

defun(TAS_promptTexts ()
  let((popup sel objs)
    TAS_cleanupSelectState()
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("text")
      ?onButtons list("text")
    )

    popup = axlUIPopupDefine(nil
      list(
        list("Done" 'axlFinishEnterFun)
        list(TAS_popupModeLabel("LEFT" "Left align + vertical text spacing") 'TAS_popupSetLeft)
        list(TAS_popupModeLabel("RIGHT" "Right align + vertical text spacing") 'TAS_popupSetRight)
        list(TAS_popupModeLabel("CENTERV" "Center align + vertical text spacing") 'TAS_popupSetCenterV)
        list(TAS_popupModeLabel("TOP" "Top align + horizontal text spacing") 'TAS_popupSetTop)
        list(TAS_popupModeLabel("BOTTOM" "Bottom align + horizontal text spacing") 'TAS_popupSetBottom)
        list(TAS_popupModeLabel("CENTERH" "Center align + horizontal text spacing") 'TAS_popupSetCenterH)
        list(TAS_popupGapLabel(0.0) 'TAS_popupSetGap0)
        list(TAS_popupGapLabel(1.0) 'TAS_popupSetGap1)
        list(TAS_popupGapLabel(2.0) 'TAS_popupSetGap2)
        list(TAS_popupGapLabel(3.0) 'TAS_popupSetGap3)
        list(TAS_popupGapLabel(4.0) 'TAS_popupSetGap4)
        list(TAS_popupGapLabel(5.0) 'TAS_popupSetGap5)
        list("Cancel" 'axlCancelEnterFun)
      )
    )
    axlUIPopupSet(popup)

    sel = axlGetSelSet(axlSelect(?groupMode nil ?prompt "Select text objects, window-select is OK, then right-click Done."))
    objs = TAS_textsFromList(sel)
    axlMsgPut(sprintf(nil "TAS: Raw selected %d object(s), usable text object(s) %d." length(sel) length(objs)))
    TAS_cleanupSelectState()
    objs
  )
)

defun(TAS_distributeVertical (items alignMode)
  let((n firstBox firstTop gap targetLeft targetRight targetCenterX curBottom i item txt box width height targetX targetY dx dy moved ok)
    ok = t
    n = length(items)
    firstBox = cadr(car(items))
    firstTop = TAS_boxMaxY(firstBox)
    gap = TAS_TARGET_GAP

    targetLeft = TAS_boxMinX(firstBox)
    targetRight = TAS_boxMaxX(firstBox)
    foreach(item items
      box = cadr(item)
      targetLeft = min(targetLeft TAS_boxMinX(box))
      targetRight = max(targetRight TAS_boxMaxX(box))
    )
    targetCenterX = quotient(plus(targetLeft targetRight) 2.0)

    curBottom = firstTop
    for(i 0 sub1(n)
      item = nth(i items)
      txt = car(item)
      box = cadr(item)
      width = TAS_boxWidth(box)
      height = TAS_boxHeight(box)
      if(i == 0 then
        targetY = TAS_boxCenterY(box)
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
      dx = difference(targetX TAS_boxCenterX(box))
      dy = difference(targetY TAS_boxCenterY(box))
      moved = TAS_moveText(txt dx dy)
      if(!moved then
        ok = nil
      )
      if(i > 0 then
        curBottom = plus(curBottom height)
      )
    )

    axlMsgPut(sprintf(nil "TAS: Vertical target edge gap %.1f." gap))
    ok
  )
)

defun(TAS_distributeHorizontal (items alignMode)
  let((n firstBox firstRight gap targetTop targetBottom targetCenterY curLeft i item txt box width height targetX targetY dx dy moved ok)
    ok = t
    n = length(items)
    firstBox = cadr(car(items))
    firstRight = TAS_boxMaxX(firstBox)
    gap = TAS_TARGET_GAP

    targetBottom = TAS_boxMinY(firstBox)
    targetTop = TAS_boxMaxY(firstBox)
    foreach(item items
      box = cadr(item)
      targetBottom = min(targetBottom TAS_boxMinY(box))
      targetTop = max(targetTop TAS_boxMaxY(box))
    )
    targetCenterY = quotient(plus(targetBottom targetTop) 2.0)

    curLeft = firstRight
    for(i 0 sub1(n)
      item = nth(i items)
      txt = car(item)
      box = cadr(item)
      width = TAS_boxWidth(box)
      height = TAS_boxHeight(box)
      if(i == 0 then
        targetX = TAS_boxCenterX(box)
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
      dx = difference(targetX TAS_boxCenterX(box))
      dy = difference(targetY TAS_boxCenterY(box))
      moved = TAS_moveText(txt dx dy)
      if(!moved then
        ok = nil
      )
      if(i > 0 then
        curLeft = plus(curLeft width)
      )
    )

    axlMsgPut(sprintf(nil "TAS: Horizontal target edge gap %.1f." gap))
    ok
  )
)

defun(TAS_modeLabel (mode)
  cond(
    (mode == "LEFT" "Left align + vertical text spacing")
    (mode == "RIGHT" "Right align + vertical text spacing")
    (mode == "CENTERV" "Center align + vertical text spacing")
    (mode == "TOP" "Top align + horizontal text spacing")
    (mode == "BOTTOM" "Bottom align + horizontal text spacing")
    (mode == "CENTERH" "Center align + horizontal text spacing")
    (t "Unknown mode")
  )
)

defun(TAS_applyMode (objs mode)
  let((items ok mark)
    if(length(objs) < 2 then
      axlMsgPut("TAS: Select at least 2 text objects.")
    else
      mark = axlDBTransactionStart()
      if(mode == "LEFT" || mode == "RIGHT" || mode == "CENTERV" then
        items = TAS_buildItems(objs "Y")
        ok = TAS_distributeVertical(items mode)
      else
        items = TAS_buildItems(objs "X")
        ok = TAS_distributeHorizontal(items mode)
      )
      if(ok then
        axlDBTransactionCommit(mark)
        axlMsgPut(sprintf(nil "TAS: Done - %s, %d text object(s)." TAS_modeLabel(mode) length(objs)))
      else
        axlDBTransactionRollback(mark)
        axlMsgPut("TAS: Move failed. No changes were kept.")
      )
    )
  )
)

defun(TAS_pickAndApply ()
  let((objs mode keepGoing result pendingCommand)
    if(TAS_activeMode then
      TAS_running = t
      keepGoing = t
      TAS_modeChanged = nil
      TAS_enterNeutralAppMode()
      result = errset(
        while(keepGoing && TAS_running && TAS_activeMode
          mode = TAS_activeMode
          objs = TAS_promptTexts()
          if(length(objs) > 0 then
            TAS_modeChanged = nil
            TAS_applyMode(objs mode)
          else
            if(TAS_modeChanged then
              TAS_modeChanged = nil
              axlMsgPut(strcat("TAS: Switched to " TAS_modeLabel(TAS_activeMode) "."))
            else
              keepGoing = nil
              axlMsgPut("TAS: Active mode stopped.")
            )
          )
        )
        t
      )
      TAS_running = nil
      TAS_cleanupSelectState()
      TAS_restoreAppMode()
      if(TAS_pendingModeCommand then
        pendingCommand = TAS_pendingModeCommand
        TAS_pendingModeCommand = nil
      )
      if(!result then
        axlMsgPut("TAS: Active mode stopped by error. State reset.")
      )
      if(pendingCommand then
        errset(axlShell(pendingCommand) t)
      )
    else
      axlMsgPut("TAS: Choose a mode button first.")
    )
  )
)

defun(TAS_startMode (mode)
  if(TAS_running then
    axlMsgPut(strcat("TAS: Selection is active in " TAS_modeLabel(TAS_activeMode) ". Use the right-click menu to switch modes, or finish/cancel this selection before using form buttons."))
  else
    TAS_cleanupSelectState()
    TAS_setActiveMode(mode)
    TAS_pickAndApply()
  )
)

defun(TAS_startLeft ()
  TAS_startMode("LEFT")
)

defun(TAS_startRight ()
  TAS_startMode("RIGHT")
)

defun(TAS_startCenterV ()
  TAS_startMode("CENTERV")
)

defun(TAS_startTop ()
  TAS_startMode("TOP")
)

defun(TAS_startBottom ()
  TAS_startMode("BOTTOM")
)

defun(TAS_startCenterH ()
  TAS_startMode("CENTERH")
)

defun(TAS_formAction (form)
  case(form->curField
    ("Left_button" axlShell("text spread left"))
    ("Right_button" axlShell("text spread right"))
    ("CenterV_button" axlShell("text spread center vertical"))
    ("Top_button" axlShell("text spread top"))
    ("Bottom_button" axlShell("text spread bottom"))
    ("CenterH_button" axlShell("text spread center horizontal"))
  )
)

defun(TAS_openForm ()
  TAS_cleanupSelectState()
  if(TAS_form then
    axlFormClose(TAS_form)
    TAS_form = nil
  )
  TAS_form = axlFormCreate((gensym) TAS_FORM_FILE nil 'TAS_formAction t)
  if(TAS_form then
    axlFormTitle(TAS_form "Text Align / Spread")
    axlFormDisplay(TAS_form)
    axlMsgPut("TAS: Text Align / Spread opened. Choose a mode button.")
  else
    axlMsgPut(strcat("TAS: Cannot open form file: " TAS_FORM_FILE))
  )
)

defun(TAS_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "text align spread")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Text Align/Spread..." "text align spread")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

TAS_addMenu()
axlMsgPut("Text Align/Spread SKILL loaded.")
