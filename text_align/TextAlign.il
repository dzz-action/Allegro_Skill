; TextAlign.il
; Align selected Allegro text objects without changing their spacing.

TA_FORM_FILE = "C:/User Files/Cadence/Allegro/text_align/TextAlign.form"
TA_form = nil
TA_activeMode = nil
TA_running = nil
TA_savedAppMode = nil
TA_modeChanged = nil
TA_pendingModeCommand = nil

axlCmdRegister("text align" 'TA_openForm ?cmdType "interactive")
axlCmdRegister("TextAlign" 'TA_openForm ?cmdType "interactive")
axlCmdRegister("text align left only" 'TA_startLeft ?cmdType "interactive")
axlCmdRegister("text align right only" 'TA_startRight ?cmdType "interactive")
axlCmdRegister("text align center vertical only" 'TA_startCenterV ?cmdType "interactive")
axlCmdRegister("text align top only" 'TA_startTop ?cmdType "interactive")
axlCmdRegister("text align bottom only" 'TA_startBottom ?cmdType "interactive")
axlCmdRegister("text align center horizontal only" 'TA_startCenterH ?cmdType "interactive")

defun(TA_ptX (pt) car(pt))
defun(TA_ptY (pt) cadr(pt))
defun(TA_boxMinX (box) TA_ptX(car(box)))
defun(TA_boxMinY (box) TA_ptY(car(box)))
defun(TA_boxMaxX (box) TA_ptX(cadr(box)))
defun(TA_boxMaxY (box) TA_ptY(cadr(box)))
defun(TA_boxWidth (box) difference(TA_boxMaxX(box) TA_boxMinX(box)))
defun(TA_boxHeight (box) difference(TA_boxMaxY(box) TA_boxMinY(box)))
defun(TA_boxCenterX (box) quotient(plus(TA_boxMinX(box) TA_boxMaxX(box)) 2.0))
defun(TA_boxCenterY (box) quotient(plus(TA_boxMinY(box) TA_boxMaxY(box)) 2.0))

defun(TA_objectExtents (obj)
  let((result box)
    box = nil
    if(obj then
      result = errset(axlDBGetExtents(obj nil) t)
      if(result then box = car(result))
    )
    box
  )
)

defun(TA_textObject (obj)
  let((objTypeValue)
    if(obj then
      objTypeValue = errset(obj->objType t)
      if(objTypeValue && car(objTypeValue) == "text" && TA_objectExtents(obj) then obj else nil)
    else nil)
  )
)

defun(TA_textsFromList (sel)
  let((objs obj txt)
    objs = nil
    foreach(obj sel
      txt = TA_textObject(obj)
      if(txt && !member(txt objs) then objs = cons(txt objs))
    )
    reverse(objs)
  )
)

defun(TA_buildItems (objs)
  let((items obj box)
    items = nil
    foreach(obj objs
      box = TA_objectExtents(obj)
      if(box then items = cons(list(obj box) items))
    )
    reverse(items)
  )
)

defun(TA_moveText (txt dx dy) errset(axlTransformObject(txt ?move list(dx dy)) t))

defun(TA_enterNeutralAppMode ()
  let((modeResult)
    TA_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then TA_savedAppMode = car(modeResult))
    if(stringp(TA_savedAppMode) then errset(axlUIAppMode('none) t))
  )
)

defun(TA_restoreAppMode ()
  if(stringp(TA_savedAppMode) then errset(axlUIAppMode('set TA_savedAppMode) t))
  TA_savedAppMode = nil
)

defun(TA_cleanupSelectState ()
  axlUIPopupSet(nil)
  axlCancelEnterFun()
  axlClearSelSet()
  errset(axlCloseFindFilter() t)
)

defun(TA_modeLabel (mode)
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

defun(TA_setActiveMode (mode)
  TA_activeMode = mode
  TA_modeChanged = t
  axlMsgPut(strcat("TA: Mode active - " TA_modeLabel(mode) "."))
)

defun(TA_popupSwitchMode (mode command)
  TA_setActiveMode(mode)
  TA_pendingModeCommand = command
  TA_running = nil
  axlCancelEnterFun()
)

defun(TA_popupSetLeft () TA_popupSwitchMode("LEFT" "text align left only"))
defun(TA_popupSetRight () TA_popupSwitchMode("RIGHT" "text align right only"))
defun(TA_popupSetCenterV () TA_popupSwitchMode("CENTERV" "text align center vertical only"))
defun(TA_popupSetTop () TA_popupSwitchMode("TOP" "text align top only"))
defun(TA_popupSetBottom () TA_popupSwitchMode("BOTTOM" "text align bottom only"))
defun(TA_popupSetCenterH () TA_popupSwitchMode("CENTERH" "text align center horizontal only"))

defun(TA_popupModeLabel (mode label)
  if(TA_activeMode == mode then strcat("*" label) else label)
)

defun(TA_promptTexts ()
  let((popup sel objs)
    TA_cleanupSelectState()
    axlClearSelSet()
    axlSetFindFilter(?enabled list("text") ?onButtons list("text"))
    popup = axlUIPopupDefine(nil
      list(
        list("Done" 'axlFinishEnterFun)
        list(TA_popupModeLabel("LEFT" "Left align") 'TA_popupSetLeft)
        list(TA_popupModeLabel("RIGHT" "Right align") 'TA_popupSetRight)
        list(TA_popupModeLabel("CENTERV" "Vertical center align") 'TA_popupSetCenterV)
        list(TA_popupModeLabel("TOP" "Top align") 'TA_popupSetTop)
        list(TA_popupModeLabel("BOTTOM" "Bottom align") 'TA_popupSetBottom)
        list(TA_popupModeLabel("CENTERH" "Horizontal center align") 'TA_popupSetCenterH)
        list("Cancel" 'axlCancelEnterFun)
      )
    )
    axlUIPopupSet(popup)
    sel = axlGetSelSet(axlSelect(?groupMode nil ?prompt "Select text objects, window-select is OK, then right-click Done."))
    objs = TA_textsFromList(sel)
    axlMsgPut(sprintf(nil "TA: Raw selected %d object(s), usable text object(s) %d." length(sel) length(objs)))
    TA_cleanupSelectState()
    objs
  )
)

defun(TA_alignmentBounds (items)
  let((firstBox minX minY maxX maxY item box)
    firstBox = cadr(car(items))
    minX = TA_boxMinX(firstBox)
    minY = TA_boxMinY(firstBox)
    maxX = TA_boxMaxX(firstBox)
    maxY = TA_boxMaxY(firstBox)
    foreach(item items
      box = cadr(item)
      minX = min(minX TA_boxMinX(box))
      minY = min(minY TA_boxMinY(box))
      maxX = max(maxX TA_boxMaxX(box))
      maxY = max(maxY TA_boxMaxY(box))
    )
    list(minX minY maxX maxY)
  )
)

defun(TA_alignItems (items mode)
  let((bounds minX minY maxX maxY centerX centerY item txt box width height targetX targetY dx dy ok)
    bounds = TA_alignmentBounds(items)
    minX = car(bounds)
    minY = cadr(bounds)
    maxX = caddr(bounds)
    maxY = cadddr(bounds)
    centerX = quotient(plus(minX maxX) 2.0)
    centerY = quotient(plus(minY maxY) 2.0)
    ok = t
    foreach(item items
      txt = car(item)
      box = cadr(item)
      width = TA_boxWidth(box)
      height = TA_boxHeight(box)
      targetX = TA_boxCenterX(box)
      targetY = TA_boxCenterY(box)
      if(mode == "LEFT" then targetX = plus(minX quotient(width 2.0)))
      if(mode == "RIGHT" then targetX = difference(maxX quotient(width 2.0)))
      if(mode == "CENTERV" then targetX = centerX)
      if(mode == "TOP" then targetY = difference(maxY quotient(height 2.0)))
      if(mode == "BOTTOM" then targetY = plus(minY quotient(height 2.0)))
      if(mode == "CENTERH" then targetY = centerY)
      dx = difference(targetX TA_boxCenterX(box))
      dy = difference(targetY TA_boxCenterY(box))
      if(!TA_moveText(txt dx dy) then ok = nil)
    )
    ok
  )
)

defun(TA_applyMode (objs mode)
  let((items ok mark)
    if(length(objs) < 2 then
      axlMsgPut("TA: Select at least 2 text objects.")
    else
      items = TA_buildItems(objs)
      if(length(items) < 2 then
        axlMsgPut("TA: Select at least 2 text objects with usable extents.")
      else
        mark = axlDBTransactionStart()
        ok = TA_alignItems(items mode)
        if(ok then
          axlDBTransactionCommit(mark)
          axlMsgPut(sprintf(nil "TA: Done - %s, %d text object(s). Spacing was unchanged." TA_modeLabel(mode) length(items)))
        else
          axlDBTransactionRollback(mark)
          axlMsgPut("TA: Move failed. No changes were kept.")
        )
      )
    )
  )
)

defun(TA_pickAndApply ()
  let((objs keepGoing result pendingCommand)
    if(TA_activeMode then
      TA_running = t
      keepGoing = t
      TA_modeChanged = nil
      TA_enterNeutralAppMode()
      result = errset(
        while(keepGoing && TA_running && TA_activeMode
          objs = TA_promptTexts()
          if(length(objs) > 0 then
            TA_modeChanged = nil
            TA_applyMode(objs TA_activeMode)
          else
            if(TA_modeChanged then
              TA_modeChanged = nil
              axlMsgPut(strcat("TA: Switched to " TA_modeLabel(TA_activeMode) "."))
            else
              keepGoing = nil
              axlMsgPut("TA: Active mode stopped.")
            )
          )
        )
        t
      )
      TA_running = nil
      TA_cleanupSelectState()
      TA_restoreAppMode()
      if(TA_pendingModeCommand then
        pendingCommand = TA_pendingModeCommand
        TA_pendingModeCommand = nil
      )
      if(!result then axlMsgPut("TA: Active mode stopped by error. State reset."))
      if(pendingCommand then errset(axlShell(pendingCommand) t))
    else
      axlMsgPut("TA: Choose a mode button first.")
    )
  )
)

defun(TA_startMode (mode)
  if(TA_running then
    axlMsgPut(strcat("TA: Selection is active in " TA_modeLabel(TA_activeMode) ". Use the right-click menu to switch modes, or finish/cancel this selection before using form buttons."))
  else
    TA_cleanupSelectState()
    TA_setActiveMode(mode)
    TA_pickAndApply()
  )
)

defun(TA_startLeft () TA_startMode("LEFT"))
defun(TA_startRight () TA_startMode("RIGHT"))
defun(TA_startCenterV () TA_startMode("CENTERV"))
defun(TA_startTop () TA_startMode("TOP"))
defun(TA_startBottom () TA_startMode("BOTTOM"))
defun(TA_startCenterH () TA_startMode("CENTERH"))

defun(TA_formAction (form)
  case(form->curField
    ("Left_button" axlShell("text align left only"))
    ("Right_button" axlShell("text align right only"))
    ("CenterV_button" axlShell("text align center vertical only"))
    ("Top_button" axlShell("text align top only"))
    ("Bottom_button" axlShell("text align bottom only"))
    ("CenterH_button" axlShell("text align center horizontal only"))
  )
)

defun(TA_openForm ()
  TA_cleanupSelectState()
  if(TA_form then
    axlFormClose(TA_form)
    TA_form = nil
  )
  TA_form = axlFormCreate((gensym) TA_FORM_FILE nil 'TA_formAction t)
  if(TA_form then
    axlFormTitle(TA_form "Text Align")
    axlFormDisplay(TA_form)
    axlMsgPut("TA: Text Align opened. Choose a mode button.")
  else
    axlMsgPut(strcat("TA: Cannot open form file: " TA_FORM_FILE))
  )
)

defun(TA_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "text align")
      if(!item then
        routeMenu = '((popup "Skill-Tools") ("Text Align..." "text align"))
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

TA_addMenu()
axlMsgPut("Text Align SKILL loaded.")
