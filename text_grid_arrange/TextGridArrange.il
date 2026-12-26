; TextGridArrange.il
; Arrange selected text objects into a rows/columns grid.

TGA_FORM_FILE = "C:/User Files/Cadence/Allegro/text_grid_arrange/TextGridArrange.form"
TGA_form = nil
TGA_savedAppMode = nil
TGA_ROWS = 5
TGA_COLS = 5
TGA_X_GAP = 5.0
TGA_Y_GAP = 0.0
TGA_FORCE_HORIZONTAL = t

axlCmdRegister("text grid arrange" 'TGA_openForm ?cmdType "interactive")
axlCmdRegister("TextGridArrange" 'TGA_openForm ?cmdType "interactive")
axlCmdRegister("text grid arrange rows" 'TGA_arrangeRowsFirst ?cmdType "interactive")
axlCmdRegister("text grid arrange cols" 'TGA_arrangeColsFirst ?cmdType "interactive")

defun(TGA_ptX (pt)
  car(pt)
)

defun(TGA_ptY (pt)
  cadr(pt)
)

defun(TGA_boxMinX (box)
  TGA_ptX(car(box))
)

defun(TGA_boxMinY (box)
  TGA_ptY(car(box))
)

defun(TGA_boxMaxX (box)
  TGA_ptX(cadr(box))
)

defun(TGA_boxMaxY (box)
  TGA_ptY(cadr(box))
)

defun(TGA_boxWidth (box)
  difference(TGA_boxMaxX(box) TGA_boxMinX(box))
)

defun(TGA_boxHeight (box)
  difference(TGA_boxMaxY(box) TGA_boxMinY(box))
)

defun(TGA_boxCenterX (box)
  quotient(plus(TGA_boxMinX(box) TGA_boxMaxX(box)) 2.0)
)

defun(TGA_boxCenterY (box)
  quotient(plus(TGA_boxMinY(box) TGA_boxMaxY(box)) 2.0)
)

defun(TGA_objectExtents (obj)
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

defun(TGA_textObject (obj)
  let((objTypeValue box)
    if(obj then
      objTypeValue = errset(obj->objType t)
      if(objTypeValue && car(objTypeValue) == "text" then
        box = TGA_objectExtents(obj)
        if(box then obj else nil)
      else
        nil
      )
    else
      nil
    )
  )
)

defun(TGA_textsFromList (sel)
  let((objs obj txt)
    objs = nil
    foreach(obj sel
      txt = TGA_textObject(obj)
      if(txt && !member(txt objs) then
        objs = cons(txt objs)
      )
    )
    reverse(objs)
  )
)

defun(TGA_lessReadingOrder (a b)
  let((boxA boxB yDelta)
    boxA = cadr(a)
    boxB = cadr(b)
    yDelta = difference(TGA_boxCenterY(boxA) TGA_boxCenterY(boxB))
    if(abs(yDelta) < 0.001 then
      lessp(TGA_boxCenterX(boxA) TGA_boxCenterX(boxB))
    else
      greaterp(TGA_boxCenterY(boxA) TGA_boxCenterY(boxB))
    )
  )
)

defun(TGA_lessColumnOrder (a b)
  let((boxA boxB xDelta)
    boxA = cadr(a)
    boxB = cadr(b)
    xDelta = difference(TGA_boxCenterX(boxA) TGA_boxCenterX(boxB))
    if(abs(xDelta) < 0.001 then
      greaterp(TGA_boxCenterY(boxA) TGA_boxCenterY(boxB))
    else
      lessp(TGA_boxCenterX(boxA) TGA_boxCenterX(boxB))
    )
  )
)

defun(TGA_buildItems (objs fillMode)
  let((items obj box)
    items = nil
    foreach(obj objs
      box = TGA_objectExtents(obj)
      if(box then
        items = cons(list(obj box) items)
      )
    )
    if(fillMode == "COLS" then
      sort(items 'TGA_lessColumnOrder)
    else
      sort(items 'TGA_lessReadingOrder)
    )
  )
)

defun(TGA_moveText (txt dx dy)
  let((ok)
    ok = errset(axlTransformObject(txt ?move list(dx dy)) t)
    ok
  )
)

defun(TGA_rotateText (txt delta origin)
  let((ok)
    ok = errset(axlTransformObject(txt ?angle delta ?origin origin) t)
    if(!ok then
      ok = errset(axlTransformObject(txt ?rotate delta ?origin origin) t)
    )
    ok
  )
)

defun(TGA_textRotation (txt)
  let((result)
    result = errset(txt->rotation t)
    if(result && numberp(car(result)) then
      car(result)
    else
      0.0
    )
  )
)

defun(TGA_normalizeAngle (angle)
  while(angle < 0.0
    angle = plus(angle 360.0)
  )
  while(angle >= 360.0
    angle = difference(angle 360.0)
  )
  angle
)

defun(TGA_makeTextHorizontal (txt)
  let((box angle delta origin ok)
    ok = t
    box = TGA_objectExtents(txt)
    if(box then
      angle = TGA_normalizeAngle(TGA_textRotation(txt))
      delta = nil
      if(angle > 45.0 && angle <= 135.0 then
        delta = -90.0
      else if(angle > 225.0 && angle <= 315.0 then
        delta = 90.0
      ))
      if(delta then
        origin = list(TGA_boxCenterX(box) TGA_boxCenterY(box))
        ok = TGA_rotateText(txt delta origin)
      )
    )
    ok
  )
)

defun(TGA_makeTextsHorizontal (objs)
  let((ok obj)
    ok = t
    foreach(obj objs
      if(!TGA_makeTextHorizontal(obj) then
        ok = nil
      )
    )
    ok
  )
)

defun(TGA_enterNeutralAppMode ()
  let((modeResult)
    TGA_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then
      TGA_savedAppMode = car(modeResult)
    )
    if(stringp(TGA_savedAppMode) then
      errset(axlUIAppMode('none) t)
    )
  )
)

defun(TGA_restoreAppMode ()
  if(stringp(TGA_savedAppMode) then
    errset(axlUIAppMode('set TGA_savedAppMode) t)
  )
  TGA_savedAppMode = nil
)

defun(TGA_cleanupSelectState ()
  axlUIPopupSet(nil)
  axlCancelEnterFun()
  axlClearSelSet()
  errset(axlCloseFindFilter() t)
)

defun(TGA_ceilDiv (n d)
  if(d <= 0 then
    0
  else
    quotient(plus(n sub1(d)) d)
  )
)

defun(TGA_validNumberString (value allowFloat)
  if(stringp(value) then
    if(strlen(value) == 0 then
      nil
    else
      if(allowFloat then
        !rexMatchp("[^0-9.+-]+" value) && rexMatchp("[0-9]+" value)
      else
        !rexMatchp("[^0-9]+" value) && rexMatchp("[0-9]+" value)
      )
    )
  else
    nil
  )
)

defun(TGA_readFormValues ()
  t
)

defun(TGA_promptTexts ()
  let((popup sel objs)
    TGA_cleanupSelectState()
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("text")
      ?onButtons list("text")
    )
    popup = axlUIPopupDefine(nil
      list(
        list("Done" 'axlFinishEnterFun)
        list("Cancel" 'axlCancelEnterFun)
      )
    )
    axlUIPopupSet(popup)
    sel = axlGetSelSet(axlSelect(?groupMode nil ?prompt "Select text objects, window-select is OK, then right-click Done."))
    objs = TGA_textsFromList(sel)
    axlMsgPut(sprintf(nil "TGA: Raw selected %d object(s), usable text object(s) %d." length(sel) length(objs)))
    TGA_cleanupSelectState()
    objs
  )
)

defun(TGA_applyGrid (objs fillMode)
  let((items n rows cols capacity anchorLeft anchorTop maxWidth maxHeight xStep yStep i row col item txt box width height targetX targetY dx dy ok moved mark)
    ok = t
    if(length(objs) < 1 then
      axlMsgPut("TGA: Select at least 1 text object.")
    else
      mark = axlDBTransactionStart()
      if(TGA_FORCE_HORIZONTAL then
        ok = TGA_makeTextsHorizontal(objs)
      )
      items = TGA_buildItems(objs fillMode)
      n = length(items)
      rows = TGA_ROWS
      cols = TGA_COLS
      if(rows <= 0 && cols <= 0 then
        rows = 1
        cols = n
      else if(rows <= 0 then
        rows = TGA_ceilDiv(n cols)
      else if(cols <= 0 then
        cols = TGA_ceilDiv(n rows)
      )))
      capacity = times(rows cols)
      if(capacity < n then
        if(fillMode == "COLS" then
          cols = TGA_ceilDiv(n rows)
        else
          rows = TGA_ceilDiv(n cols)
        )
        axlMsgPut(sprintf(nil "TGA: Grid expanded to %d row(s) x %d col(s)." rows cols))
      )

      anchorLeft = TGA_boxMinX(cadr(car(items)))
      anchorTop = TGA_boxMaxY(cadr(car(items)))
      maxWidth = 0.0
      maxHeight = 0.0
      foreach(item items
        box = cadr(item)
        anchorLeft = min(anchorLeft TGA_boxMinX(box))
        anchorTop = max(anchorTop TGA_boxMaxY(box))
        maxWidth = max(maxWidth TGA_boxWidth(box))
        maxHeight = max(maxHeight TGA_boxHeight(box))
      )
      xStep = plus(maxWidth TGA_X_GAP)
      yStep = plus(maxHeight TGA_Y_GAP)

      row = 0
      col = 0
      if(ok then
        for(i 0 sub1(n)
          item = nth(i items)
          txt = car(item)
          box = cadr(item)
          width = TGA_boxWidth(box)
          height = TGA_boxHeight(box)
          targetX = plus(plus(anchorLeft times(col xStep)) quotient(width 2.0))
          targetY = difference(difference(anchorTop times(row yStep)) quotient(height 2.0))
          dx = difference(targetX TGA_boxCenterX(box))
          dy = difference(targetY TGA_boxCenterY(box))
          moved = TGA_moveText(txt dx dy)
          if(!moved then
            ok = nil
          )
          if(fillMode == "COLS" then
            row = plus(row 1)
            if(row >= rows then
              row = 0
              col = plus(col 1)
            )
          else
            col = plus(col 1)
            if(col >= cols then
              col = 0
              row = plus(row 1)
            )
          )
        )
      )
      if(ok then
        axlDBTransactionCommit(mark)
        axlMsgPut(sprintf(nil "TGA: Done - %d text object(s), %d row(s) x %d col(s), X gap %.3f, Y gap %.3f." n rows cols TGA_X_GAP TGA_Y_GAP))
      else
        axlDBTransactionRollback(mark)
        axlMsgPut("TGA: Move failed. No changes were kept.")
      )
    )
  )
)

defun(TGA_promptAndApply (fillMode)
  let((objs)
    objs = TGA_promptTexts()
    if(length(objs) > 0 then
      TGA_applyGrid(objs fillMode)
    )
    t
  )
)

defun(TGA_run (fillMode)
  let((result)
    if(TGA_readFormValues() then
      TGA_enterNeutralAppMode()
      result = errset(TGA_promptAndApply(fillMode) t)
      TGA_cleanupSelectState()
      TGA_restoreAppMode()
      if(!result then
        axlMsgPut("TGA: Stopped by error. State reset.")
      )
    )
  )
)

defun(TGA_arrangeRowsFirst ()
  TGA_run("ROWS")
)

defun(TGA_arrangeColsFirst ()
  TGA_run("COLS")
)

defun(TGA_formAction (form)
  case(form->curField
    ("rows"
      if(TGA_validNumberString(form->curValue nil) then
        TGA_ROWS = atoi(form->curValue)
      else
        axlMsgPut("TGA: Rows must be an integer.")
      )
    )
    ("cols"
      if(TGA_validNumberString(form->curValue nil) then
        TGA_COLS = atoi(form->curValue)
      else
        axlMsgPut("TGA: Cols must be an integer.")
      )
    )
    ("x_gap"
      if(TGA_validNumberString(form->curValue t) then
        TGA_X_GAP = atof(form->curValue)
      else
        axlMsgPut("TGA: X Gap must be a number.")
      )
    )
    ("y_gap"
      if(TGA_validNumberString(form->curValue t) then
        TGA_Y_GAP = atof(form->curValue)
      else
        axlMsgPut("TGA: Y Gap must be a number.")
      )
    )
    ("horizontal" TGA_FORCE_HORIZONTAL = form->curValue)
    ("RowMajor_button" axlShell("text grid arrange rows"))
    ("ColMajor_button" axlShell("text grid arrange cols"))
  )
)

defun(TGA_openForm ()
  TGA_cleanupSelectState()
  if(TGA_form then
    axlFormClose(TGA_form)
    TGA_form = nil
  )
  TGA_form = axlFormCreate((gensym) TGA_FORM_FILE nil 'TGA_formAction t)
  if(TGA_form then
    axlFormTitle(TGA_form "Text Grid Arrange")
    axlFormSetField(TGA_form "rows" sprintf(nil "%d" TGA_ROWS))
    axlFormSetField(TGA_form "cols" sprintf(nil "%d" TGA_COLS))
    axlFormSetField(TGA_form "x_gap" sprintf(nil "%.3f" TGA_X_GAP))
    axlFormSetField(TGA_form "y_gap" sprintf(nil "%.3f" TGA_Y_GAP))
    axlFormSetField(TGA_form "horizontal" TGA_FORCE_HORIZONTAL)
    axlFormDisplay(TGA_form)
    axlMsgPut("TGA: Text Grid Arrange opened. Set rows/cols/gaps, then choose Rows First or Cols First.")
  else
    axlMsgPut(strcat("TGA: Cannot open form file: " TGA_FORM_FILE))
  )
)

defun(TGA_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "text grid arrange")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Text Grid Arrange..." "text grid arrange")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

TGA_addMenu()
axlMsgPut("Text Grid Arrange SKILL loaded.")
