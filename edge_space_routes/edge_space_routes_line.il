; edge_space_routes_line.il
; Set line-selected Allegro route segments to a fixed edge-to-edge spacing.
;
; UI:
;   Skill-Tools -> Edge Space Routes...
;
; Commands are still registered internally so the menu can open the form.

ESBT_FORM_FILE = "C:/User Files/Cadence/Allegro/edge_space_routes/edge_space_routes_line.form"
ESBT_form = nil
ESBT_cachedRoutes = nil
ESBT_failureReasons = nil
ESBT_autoSelecting = nil
ESBT_useCachedRoutesOnce = nil
ESBT_lastLineSkippedHidden = 0
ESBT_lastPromptHadLine = nil
; Set only by a line-selection pass. This is the route crossed nearest to p1.
ESBT_lineAnchorRoute = nil
ESBT_savedAppMode = nil
ESBT_ROUTE_SCAN_STEP = 5.0
ESBT_EDGE_GAP_MIL = 12.0

axlCmdRegister("edge space routes" 'ESBT_openForm ?cmdType "interactive")
axlCmdRegister("edge space routes line select" 'ESBT_beginSelectFromForm ?cmdType "interactive")

defun(ESBT_enterNeutralAppMode ()
  let((modeResult)
    ESBT_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then
      ESBT_savedAppMode = car(modeResult)
    )
    if(stringp(ESBT_savedAppMode) then
      errset(axlUIAppMode('none) t)
    )
  )
)

defun(ESBT_restoreAppMode ()
  if(stringp(ESBT_savedAppMode) then
    errset(axlUIAppMode('set ESBT_savedAppMode) t)
  )
  ESBT_savedAppMode = nil
)

defun(ESBT_openForm ()
  if(ESBT_form then
    axlFormClose(ESBT_form)
    ESBT_form = nil
  )

  ESBT_form = axlFormCreate((gensym) ESBT_FORM_FILE nil 'ESBT_formAction t)
  if(ESBT_form then
    axlFormTitle(ESBT_form "Edge Space Routes Line")
    axlFormSetField(ESBT_form "gap_mil" sprintf(nil "%.3f" ESBT_EDGE_GAP_MIL))
    axlFormDisplay(ESBT_form)
    axlMsgPut(sprintf(nil "ESBT: Auto Line Select started. Edge gap %.3f mil. Draw a selection line, right-click Done, or Cancel/empty to stop." ESBT_EDGE_GAP_MIL))
    axlShell("edge space routes line select")
  else
    axlMsgPut(strcat("ESBT: Cannot open form file: " ESBT_FORM_FILE))
  )
)

defun(ESBT_formAction (form)
  case(form->curField
    ("gap_mil"
      if(ESBT_setGapFromString(form->curValue) then
        axlMsgPut(sprintf(nil "ESBT: Edge-to-edge gap changed to %.3f mil." ESBT_EDGE_GAP_MIL))
      else
        axlMsgPut("ESBT: Gap must be a non-negative number in mil.")
      )
    )
    ("Select_button"
      axlShell("edge space routes line select")
    )
  )
)

defun(ESBT_beginSelectFromForm ()
  let((result)
    if(ESBT_autoSelecting then
      axlMsgPut("ESBT: Clearing stale select state before Line Select.")
      ESBT_autoSelecting = nil
    )
    axlMsgPut("ESBT: Line Select loop started.")
    ESBT_enterNeutralAppMode()
    result = errset(ESBT_selectAndAutoLoop() t)
    ESBT_restoreAppMode()
    ESBT_autoSelecting = nil
    if(!result then
      axlMsgPut("ESBT: Line Select loop stopped by error. State reset.")
    )
  )
)

defun(ESBT_enterDirectLineEndPoint (p1)
  let((rbResult pointResult p2)
    errset(axlClearDynamics() t)
    rbResult = errset(axlAddSimpleRbandDynamics(p1 "directline" ?origin p1 ?var_point list(0.0 0.0)) t)
    if(!rbResult then
      errset(axlAddSimpleRbandDynamics(p1 "directline") t)
    )
    pointResult = errset(axlEnterPoint(?prompts list("Pick end point of the selection line.")) t)
    errset(axlClearDynamics() t)
    if(pointResult then
      p2 = car(pointResult)
    else
      p2 = nil
    )
    p2
  )
)

defun(ESBT_promptLine ()
  let((popup p1 p2)
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("noall" "clinesegs" "linesegs")
      ?onButtons list("noall" "clinesegs" "linesegs")
    )

    popup = axlUIPopupDefine(nil
      list(
        list("Done" 'axlFinishEnterFun)
        list("Cancel" 'axlCancelEnterFun)
      )
    )
    axlUIPopupSet(popup)

    p1 = axlEnterPoint(?prompts list("Pick start point of the selection line."))
    if(p1 then
      p2 = ESBT_enterDirectLineEndPoint(p1)
    )

    if(ESBT_validPoint(p1) && ESBT_validPoint(p2) &&
       ESBT_pointLength(ESBT_pointSub(p2 p1)) > 0.000001 then
      list(p1 p2)
    else
      nil
    )
  )
)

defun(ESBT_promptRoutes ()
  let((line objs)
    ESBT_lastPromptHadLine = nil
    ESBT_lineAnchorRoute = nil
    line = ESBT_promptLine()
    if(line then
      ESBT_lastPromptHadLine = t
      objs = ESBT_routeObjectsCrossingLine(car(line) cadr(line))
    else
      objs = nil
    )
    ESBT_cachedRoutes = objs
    objs
  )
)

defun(ESBT_selectRoutes ()
  let((objs count)
    objs = ESBT_promptRoutes()
    count = length(objs)

    if(count > 0 then
      axlMsgPut(sprintf(nil "ESBT: Selected %d usable route segment(s)." count))
    else
      axlMsgPut("ESBT: No route segments were selected.")
    )
  )
)

defun(ESBT_selectAndAutoOnce ()
  let((objs msg)
    if(!ESBT_autoSelecting then
      ESBT_autoSelecting = t

      objs = ESBT_promptRoutes()
      if(length(objs) > 0 then
        axlMsgPut(sprintf(nil "ESBT: Selected %d usable route segment(s). Running edge spacing..." length(objs)))
        msg = ESBT_distributeObjects(objs nil)
        if(msg then
          axlMsgPut(strcat("ESBT: " msg))
        )
      else
        if(ESBT_lastPromptHadLine then
          axlMsgPut("ESBT: No route segments crossed. Draw another selection line.")
        else
          axlMsgPut("ESBT: Line Select canceled or empty.")
        )
      )

      ESBT_autoSelecting = nil
    )
  )
)

defun(ESBT_selectAndAutoLoop ()
  let((objs msg keepGoing)
    if(!ESBT_autoSelecting then
      ESBT_autoSelecting = t
      keepGoing = t

      while(keepGoing
        objs = ESBT_promptRoutes()
        if(length(objs) > 0 then
          axlMsgPut(sprintf(nil "ESBT: Selected %d usable route segment(s). Running edge spacing..." length(objs)))
          msg = ESBT_distributeObjects(objs nil)
          if(msg then
            axlMsgPut(strcat("ESBT: " msg))
          )
        else
          if(ESBT_lastPromptHadLine then
            axlMsgPut("ESBT: No route segments crossed. Draw another selection line.")
          else
            axlMsgPut("ESBT: Line Select stopped.")
            keepGoing = nil
          )
        )
      )

      ESBT_autoSelecting = nil
    )
  )
)

defun(ESBT_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "edge space routes")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Edge Space Routes Line..." "edge space routes")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

defun(ESBT_distributeAuto ()
  ESBT_distribute(nil)
)

defun(ESBT_distributeX ()
  ESBT_distribute("X")
)

defun(ESBT_distributeY ()
  ESBT_distribute("Y")
)

defun(ESBT_ptX (pt)
  car(pt)
)

defun(ESBT_ptY (pt)
  cadr(pt)
)

defun(ESBT_validPoint (pt)
  if(pt && listp(pt) && numberp(ESBT_ptX(pt)) && numberp(ESBT_ptY(pt)) then
    t
  else
    nil
  )
)

defun(ESBT_validSegmentEnds (ends)
  if(ends && ESBT_validPoint(car(ends)) && ESBT_validPoint(cadr(ends)) then
    t
  else
    nil
  )
)

defun(ESBT_boxMinX (box)
  ESBT_ptX(car(box))
)

defun(ESBT_boxMinY (box)
  ESBT_ptY(car(box))
)

defun(ESBT_boxMaxX (box)
  ESBT_ptX(cadr(box))
)

defun(ESBT_boxMaxY (box)
  ESBT_ptY(cadr(box))
)

defun(ESBT_boxCenterX (box)
  quotient(plus(ESBT_boxMinX(box) ESBT_boxMaxX(box)) 2.0)
)

defun(ESBT_boxCenterY (box)
  quotient(plus(ESBT_boxMinY(box) ESBT_boxMaxY(box)) 2.0)
)

defun(ESBT_segmentBox (seg)
  let((ends p1 p2)
    ends = seg->startEnd
    if(ESBT_validSegmentEnds(ends) then
      p1 = car(ends)
      p2 = cadr(ends)
      list(
        list(min(ESBT_ptX(p1) ESBT_ptX(p2)) min(ESBT_ptY(p1) ESBT_ptY(p2)))
        list(max(ESBT_ptX(p1) ESBT_ptX(p2)) max(ESBT_ptY(p1) ESBT_ptY(p2)))
      )
    else
      nil
    )
  )
)

defun(ESBT_objectBox (obj)
  let((box)
    box = nil
    if(obj && obj->objType == "line" then
      box = ESBT_segmentBox(obj)
    )
    if(!box && obj then
      box = axlDBGetExtents(obj nil)
    )
    box
  )
)

defun(ESBT_axisCenter (box axis)
  if(axis == "X" then
    ESBT_boxCenterX(box)
  else
    ESBT_boxCenterY(box)
  )
)

defun(ESBT_axisMovePoint (axis delta)
  if(axis == "X" then
    list(delta 0.0)
  else
    list(0.0 delta)
  )
)

defun(ESBT_pointAdd (a b)
  list(plus(ESBT_ptX(a) ESBT_ptX(b)) plus(ESBT_ptY(a) ESBT_ptY(b)))
)

defun(ESBT_pointSub (a b)
  list(difference(ESBT_ptX(a) ESBT_ptX(b)) difference(ESBT_ptY(a) ESBT_ptY(b)))
)

defun(ESBT_pointScale (pt scale)
  list(times(ESBT_ptX(pt) scale) times(ESBT_ptY(pt) scale))
)

defun(ESBT_pointDot (a b)
  plus(times(ESBT_ptX(a) ESBT_ptX(b)) times(ESBT_ptY(a) ESBT_ptY(b)))
)

defun(ESBT_pointCross (a b)
  difference(times(ESBT_ptX(a) ESBT_ptY(b)) times(ESBT_ptY(a) ESBT_ptX(b)))
)

defun(ESBT_pointLength (pt)
  sqrt(plus(times(ESBT_ptX(pt) ESBT_ptX(pt)) times(ESBT_ptY(pt) ESBT_ptY(pt))))
)

defun(ESBT_pointDistance (a b)
  ESBT_pointLength(ESBT_pointSub(a b))
)

defun(ESBT_pointUnit (pt)
  let((len)
    len = ESBT_pointLength(pt)
    if(len < 0.000001 then
      nil
    else
      ESBT_pointScale(pt quotient(1.0 len))
    )
  )
)

defun(ESBT_lineIntersection (p r q s)
  let((den tVal)
    den = ESBT_pointCross(r s)
    if(abs(den) < 0.000001 then
      nil
    else
      tVal = quotient(ESBT_pointCross(ESBT_pointSub(q p) s) den)
      ESBT_pointAdd(p ESBT_pointScale(r tVal))
    )
  )
)

defun(ESBT_segmentUnitDir (seg)
  let((ends)
    ends = seg->startEnd
    if(ESBT_validSegmentEnds(ends) then
      ESBT_pointUnit(ESBT_pointSub(cadr(ends) car(ends)))
    else
      nil
    )
  )
)

defun(ESBT_segmentIsDiagonal (seg)
  let((ends dx dy)
    ends = seg->startEnd
    if(ESBT_validSegmentEnds(ends) then
      dx = abs(difference(ESBT_ptX(cadr(ends)) ESBT_ptX(car(ends))))
      dy = abs(difference(ESBT_ptY(cadr(ends)) ESBT_ptY(car(ends))))
    )
    if(numberp(dx) && numberp(dy) && dx > 0.000001 && dy > 0.000001 then
      t
    else
      nil
    )
  )
)

defun(ESBT_segmentParallelToDir (seg dir)
  let((segDir)
    segDir = ESBT_segmentUnitDir(seg)
    if(segDir && dir && abs(ESBT_pointCross(segDir dir)) < 0.001 then
      t
    else
      nil
    )
  )
)

defun(ESBT_allSegmentsParallel (objs dir)
  let((ok obj)
    ok = t
    foreach(obj objs
      if(!ESBT_segmentParallelToDir(obj dir) then
        ok = nil
      )
    )
    ok
  )
)

defun(ESBT_segmentNormal (seg)
  let((ends dx dy normal)
    ends = seg->startEnd
    normal = nil
    if(ESBT_validSegmentEnds(ends) then
      dx = difference(ESBT_ptX(cadr(ends)) ESBT_ptX(car(ends)))
      dy = difference(ESBT_ptY(cadr(ends)) ESBT_ptY(car(ends)))
      if(abs(dx) > 0.000001 && abs(dy) > 0.000001 then
        if(times(dx dy) < 0.0 then
          normal = ESBT_pointUnit(list(abs(dy) abs(dx)))
        else
          normal = ESBT_pointUnit(list(difference(0.0 abs(dy)) abs(dx)))
        )
      )
    )
    normal
  )
)

defun(ESBT_boxCenterPoint (box)
  list(ESBT_boxCenterX(box) ESBT_boxCenterY(box))
)

defun(ESBT_pointMovedOnAxis (pt axis delta)
  if(axis == "X" then
    list(plus(ESBT_ptX(pt) delta) ESBT_ptY(pt))
  else
    list(ESBT_ptX(pt) plus(ESBT_ptY(pt) delta))
  )
)

defun(ESBT_pointMovedAlongSegment (pt farPt axis delta)
  let((dx dy s)
    dx = difference(ESBT_ptX(farPt) ESBT_ptX(pt))
    dy = difference(ESBT_ptY(farPt) ESBT_ptY(pt))

    if(axis == "X" then
      if(abs(dx) < 0.000001 then
        ; Segment is vertical in X ??can't slide; fall back to axial move
        ESBT_pointMovedOnAxis(pt axis delta)
      else
        s = quotient(delta dx)
        list(plus(ESBT_ptX(pt) delta) plus(ESBT_ptY(pt) times(s dy)))
      )
    else
      if(abs(dy) < 0.000001 then
        ; Segment is horizontal in Y ??can't slide; fall back to axial move
        ESBT_pointMovedOnAxis(pt axis delta)
      else
        s = quotient(delta dy)
        list(plus(ESBT_ptX(pt) times(s dx)) plus(ESBT_ptY(pt) delta))
      )
    )
  )
)

defun(ESBT_pointsEqual (a b)
  if(a && b && abs(difference(ESBT_ptX(a) ESBT_ptX(b))) < 0.000001 && abs(difference(ESBT_ptY(a) ESBT_ptY(b))) < 0.000001 then
    t
  else
    nil
  )
)

defun(ESBT_appendPointIfNew (pts pt)
  if(pts && ESBT_pointsEqual(car(reverse(pts)) pt) then
    pts
  else
    append(pts list(pt))
  )
)

defun(ESBT_needsDogleg (a b)
  let((dx dy)
    dx = abs(difference(ESBT_ptX(b) ESBT_ptX(a)))
    dy = abs(difference(ESBT_ptY(b) ESBT_ptY(a)))
    if(dx > 0.000001 && dy > 0.000001 && abs(difference(dx dy)) > 0.000001 then
      t
    else
      nil
    )
  )
)

defun(ESBT_appendDoglegIfNeeded (pts fixed moved)
  if(ESBT_validPoint(fixed) && ESBT_validPoint(moved) && ESBT_needsDogleg(fixed moved) then
    ESBT_appendPointIfNew(pts list(ESBT_ptX(moved) ESBT_ptY(fixed)))
  else
    pts
  )
)

defun(ESBT_legalLineAngle (a b)
  let((dx dy)
    dx = abs(difference(ESBT_ptX(b) ESBT_ptX(a)))
    dy = abs(difference(ESBT_ptY(b) ESBT_ptY(a)))
    if(dx <= 0.000001 || dy <= 0.000001 || abs(difference(dx dy)) <= 0.000001 then
      t
    else
      nil
    )
  )
)

defun(ESBT_validateRebuildSegments (vertices widths)
  let((reason segCount i startPt endPt segWidth)
    reason = nil
    segCount = sub1(length(vertices))
    i = 0
    while(!reason && lessp(i segCount)
      startPt = nth(i vertices)
      endPt = nth(plus(i 1) vertices)
      segWidth = nth(min(i sub1(length(widths))) widths)
      if(!ESBT_validPoint(startPt) || !ESBT_validPoint(endPt) then
        reason = sprintf(nil "invalid endpoint while rebuilding segment %d" i)
      else if(ESBT_pointDistance(startPt endPt) > 0.000001 then
        if(!numberp(segWidth) || segWidth <= 0.0 then
          reason = sprintf(nil "invalid width while rebuilding segment %d" i)
        else if(!ESBT_legalLineAngle(startPt endPt) then
          reason = sprintf(nil "illegal angle while rebuilding segment %d" i)
        ))
      ))
      i = plus(i 1)
    )
    reason
  )
)

defun(ESBT_addFailureReason (reason)
  if(reason && !member(reason ESBT_failureReasons) then
    ESBT_failureReasons = append(ESBT_failureReasons list(reason))
  )
)

defun(ESBT_failureReasonText ()
  let((text reason)
    text = ""
    foreach(reason ESBT_failureReasons
      text = strcat(text "\n- " reason)
    )
    text
  )
)

defun(ESBT_setOnlineDrc (enabled)
  let((oldValue)
    oldValue = axlDBControl('drcEnable)
    axlDBControl('drcEnable enabled)
    oldValue
  )
)

defun(ESBT_lessByCenter (a b)
  lessp(cadr(a) cadr(b))
)

; Each item is (route intersection-position). The position is measured from
; the selection line's first point, so its first item is the route crossed first.
defun(ESBT_lessByCrossingPosition (a b)
  lessp(cadr(a) cadr(b))
)

defun(ESBT_crossingPosition (p1 p2 hitPt)
  let((lineVec lineLenSq)
    lineVec = ESBT_pointSub(p2 p1)
    lineLenSq = ESBT_pointDot(lineVec lineVec)
    if(lineLenSq > 0.000001 then
      quotient(ESBT_pointDot(ESBT_pointSub(hitPt p1) lineVec) lineLenSq)
    else
      0.0
    )
  )
)

defun(ESBT_routeObject (obj)
  if(obj && obj->objType == "line" && obj->isEtch && ESBT_validSegmentEnds(obj->startEnd) then
    obj
  else
    nil
  )
)

defun(ESBT_routeObjectsFromList (sel)
  let((objs obj routeObj box)
    objs = nil

    foreach(obj sel
      routeObj = ESBT_routeObject(obj)
      box = ESBT_objectBox(routeObj)
      if(routeObj && box && !member(routeObj objs) then
        objs = cons(routeObj objs)
      )
    )

    reverse(objs)
  )
)

defun(ESBT_valueBetween (v a b)
  let((lo hi tol)
    tol = 0.000001
    lo = min(a b)
    hi = max(a b)
    if(!lessp(v difference(lo tol)) && !greaterp(v plus(hi tol)) then
      t
    else
      nil
    )
  )
)

defun(ESBT_pointOnSegment (pt a b)
  if(abs(ESBT_pointCross(ESBT_pointSub(b a) ESBT_pointSub(pt a))) < 0.000001 &&
     ESBT_valueBetween(ESBT_ptX(pt) ESBT_ptX(a) ESBT_ptX(b)) &&
     ESBT_valueBetween(ESBT_ptY(pt) ESBT_ptY(a) ESBT_ptY(b)) then
    t
  else
    nil
  )
)

defun(ESBT_segmentsIntersect (a b c d)
  let((ab cd ac ad ca cb o1 o2 o3 o4)
    ab = ESBT_pointSub(b a)
    cd = ESBT_pointSub(d c)
    ac = ESBT_pointSub(c a)
    ad = ESBT_pointSub(d a)
    ca = ESBT_pointSub(a c)
    cb = ESBT_pointSub(b c)

    o1 = ESBT_pointCross(ab ac)
    o2 = ESBT_pointCross(ab ad)
    o3 = ESBT_pointCross(cd ca)
    o4 = ESBT_pointCross(cd cb)

    if((o1 > 0.000001 && o2 < -0.000001 || o1 < -0.000001 && o2 > 0.000001) &&
       (o3 > 0.000001 && o4 < -0.000001 || o3 < -0.000001 && o4 > 0.000001) then
      t
    else if(abs(o1) < 0.000001 && ESBT_pointOnSegment(c a b) then
      t
    else if(abs(o2) < 0.000001 && ESBT_pointOnSegment(d a b) then
      t
    else if(abs(o3) < 0.000001 && ESBT_pointOnSegment(a c d) then
      t
    else if(abs(o4) < 0.000001 && ESBT_pointOnSegment(b c d) then
      t
    else
      nil
    )))))
  )
)

defun(ESBT_collectRouteSegmentsFromPath (pathObj)
  let((objs seg)
    objs = nil
    if(pathObj && pathObj->objType == "path" && pathObj->isEtch then
      foreach(seg pathObj->segments
        if(ESBT_routeObject(seg) then
          objs = cons(seg objs)
        )
      )
    )
    objs
  )
)

defun(ESBT_collectRouteSegmentsFromBranch (branch)
  let((objs child)
    objs = nil
    if(branch then
      foreach(child branch->children
        if(child->objType == "path" then
          objs = append(ESBT_collectRouteSegmentsFromPath(child) objs)
        else if(child->children then
          objs = append(ESBT_collectRouteSegmentsFromBranch(child) objs)
        ))
      )
    )
    objs
  )
)

defun(ESBT_allRouteSegments ()
  let((design objs net branch)
    design = axlDBGetDesign()
    objs = nil
    if(design then
      foreach(net design->nets
        foreach(branch net->branches
          objs = append(ESBT_collectRouteSegmentsFromBranch(branch) objs)
        )
      )
    )
    objs
  )
)

defun(ESBT_segmentIntersectionPoint (a b c d)
  let((ab cd den tVal pt)
    ab = ESBT_pointSub(b a)
    cd = ESBT_pointSub(d c)
    den = ESBT_pointCross(ab cd)
    if(abs(den) < 0.000001 then
      if(ESBT_pointOnSegment(c a b) then
        c
      else if(ESBT_pointOnSegment(d a b) then
        d
      else if(ESBT_pointOnSegment(a c d) then
        a
      else if(ESBT_pointOnSegment(b c d) then
        b
      else
        nil
      ))))
    else
      tVal = quotient(ESBT_pointCross(ESBT_pointSub(c a) cd) den)
      pt = ESBT_pointAdd(a ESBT_pointScale(ab tVal))
      if(ESBT_pointOnSegment(pt a b) && ESBT_pointOnSegment(pt c d) then
        pt
      else
        nil
      )
    )
  )
)

defun(ESBT_visibleRouteAtPointMatches (seg pt)
  let((sel objs obj found)
    found = nil
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("noall" "clinesegs" "linesegs")
      ?onButtons list("noall" "clinesegs" "linesegs")
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    objs = ESBT_routeObjectsFromList(sel)
    foreach(obj objs
      if(obj == seg then
        found = t
      )
    )
    axlClearSelSet()
    found
  )
)

defun(ESBT_visibleRoutesAtPoint (pt)
  let((sel objs)
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("noall" "clinesegs" "linesegs")
      ?onButtons list("noall" "clinesegs" "linesegs")
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    objs = ESBT_routeObjectsFromList(sel)
    axlClearSelSet()
    objs
  )
)

defun(ESBT_visibleRoutesAlongLine (p1 p2)
  let((objs dir len step dist pt obj)
    objs = nil
    dir = ESBT_pointUnit(ESBT_pointSub(p2 p1))
    len = ESBT_pointLength(ESBT_pointSub(p2 p1))
    if(dir && len > 0.000001 then
      step = ESBT_ROUTE_SCAN_STEP
      if(lessp(step quotient(len 400.0)) then
        step = quotient(len 400.0)
      )
      dist = 0.0
      while(dist <= len
        pt = ESBT_pointAdd(p1 ESBT_pointScale(dir dist))
        foreach(obj ESBT_visibleRoutesAtPoint(pt)
          if(!member(obj objs) then
            objs = cons(obj objs)
          )
        )
        dist = plus(dist step)
      )
      foreach(obj ESBT_visibleRoutesAtPoint(p2)
        if(!member(obj objs) then
          objs = cons(obj objs)
        )
      )
    )
    reverse(objs)
  )
)

defun(ESBT_routeObjectsCrossingLine (p1 p2)
  let((objs selected ordered result seg ends hitPt obj)
    objs = ESBT_allRouteSegments()
    foreach(obj ESBT_visibleRoutesAlongLine(p1 p2)
      if(!member(obj objs) then
        objs = cons(obj objs)
      )
    )
    selected = nil
    ESBT_lastLineSkippedHidden = 0
    foreach(seg objs
      ends = seg->startEnd
      if(ESBT_validSegmentEnds(ends) &&
         ESBT_segmentsIntersect(p1 p2 car(ends) cadr(ends)) then
        hitPt = ESBT_segmentIntersectionPoint(p1 p2 car(ends) cadr(ends))
        if(hitPt && ESBT_visibleRouteAtPointMatches(seg hitPt) then
          selected = cons(list(seg ESBT_crossingPosition(p1 p2 hitPt)) selected)
        else
          ESBT_lastLineSkippedHidden = plus(ESBT_lastLineSkippedHidden 1)
        )
      )
    )
    if(ESBT_lastLineSkippedHidden > 0 then
      axlMsgPut(sprintf(nil "ESBT: Skipped %d crossed segment(s) that are not selectable at the current visibility/filter state." ESBT_lastLineSkippedHidden))
    )
    ordered = sort(selected 'ESBT_lessByCrossingPosition)
    if(ordered then
      ; Keep this separately from the route list: later spacing is sorted by
      ; geometry, while the anchor must follow the direction the user drew.
      ESBT_lineAnchorRoute = car(car(ordered))
    )
    result = nil
    foreach(item ordered
      result = cons(car(item) result)
    )
    reverse(result)
  )
)

defun(ESBT_segmentIndexInPath (seg pathSegs)
  let((i found pathSeg)
    i = 0
    found = nil

    foreach(pathSeg pathSegs
      if(!found && pathSeg == seg then
        found = i
      )
      i = plus(i 1)
    )

    found
  )
)

defun(ESBT_rebuildPathWithMovedSegment_legacy (seg moveVec)
  let((parent pathSegs pathSeg idx n i segObj segEnds
       vertices widths newVertices layer netObj netName created ok oldStart oldEnd
       movedStart movedEnd reason segCount segVertices startPt endPt segWidth
       selectedDir prevDir nextDir intersect)
    parent = seg->parent
    ok = t
    reason = nil

    if(!parent || parent->objType != "path" || !parent->isEtch then
      ok = nil
      reason = "selected segment parent is not an editable etch path"
    )
    if(ok then
      pathSegs = parent->segments
      idx = ESBT_segmentIndexInPath(seg pathSegs)
      n = length(pathSegs)

      if(idx == nil then
        ok = nil
        reason = "selected segment was not found in parent path segments"
      )
    )

    if(ok then
      vertices = nil
      widths = nil
      i = 0

      foreach(segObj pathSegs
        if(segObj->objType != "line" then
          ok = nil
          reason = "parent path contains arc/non-line segments"
        )

        if(ok then
          segEnds = segObj->startEnd
          if(!ESBT_validSegmentEnds(segEnds) then
            ok = nil
            reason = "parent path contains a line segment with invalid endpoints"
          else
            if(i == 0 then
              vertices = list(car(segEnds))
            )
            vertices = append(vertices list(cadr(segEnds)))
            widths = append(widths list(segObj->width))
            i = plus(i 1)
          )
        )
      )
    )

    if(ok then
      oldStart = nth(idx vertices)
      oldEnd = nth(plus(idx 1) vertices)

      ; Only slide shared vertices along the adjacent segment's direction when the
      ; selected segment itself is axis-aligned (horizontal/vertical).  For diagonal
      ; selected segments, axial endpoint movement preserves the segment's own angle.
      segDx = difference(ESBT_ptX(oldEnd) ESBT_ptX(oldStart))
      segDy = difference(ESBT_ptY(oldEnd) ESBT_ptY(oldStart))
      if(abs(segDx) < 0.000001 || abs(segDy) < 0.000001 then
        ; Axis-aligned selected segment ??slide shared vertices along adjacent segment direction
        if(idx > 0 then
          movedStart = ESBT_pointMovedAlongSegment(oldStart nth(sub1(idx) vertices) axis delta)
        else
          movedStart = ESBT_pointMovedOnAxis(oldStart axis delta)
        )
        if(idx < sub1(n) then
          movedEnd = ESBT_pointMovedAlongSegment(oldEnd nth(plus(idx 2) vertices) axis delta)
        else
          movedEnd = ESBT_pointMovedOnAxis(oldEnd axis delta)
        )
      else
        ; Diagonal selected segment ??move endpoints axially (original behavior)
        movedStart = ESBT_pointMovedOnAxis(oldStart axis delta)
        movedEnd = ESBT_pointMovedOnAxis(oldEnd axis delta)
      )

      newVertices = nil

      if(idx == 0 then
        ; Terminal endpoint follows the moved segment; do not create a short reconnect stub.
        newVertices = nil
      else
        for(i 0 sub1(idx)
          newVertices = ESBT_appendPointIfNew(newVertices nth(i vertices))
        )
      )

      newVertices = ESBT_appendPointIfNew(newVertices movedStart)
      newVertices = ESBT_appendPointIfNew(newVertices movedEnd)

      if(idx == sub1(n) then
        ; Terminal endpoint follows the moved segment; do not create a short reconnect stub.
        newVertices = newVertices
      else
        for(i plus(idx 2) n
          newVertices = ESBT_appendPointIfNew(newVertices nth(i vertices))
        )
      )

      layer = parent->layer
      netObj = parent->net
      netName = nil
      if(netObj && netObj != "" then
        netName = netObj->name
      )

      ok = axlDBCloak('axlDeleteObject(parent) '(shape ignoreFixed disableDisplay))
      if(ok then
        ; Create each segment individually, preserving its original width
        segCount = sub1(length(newVertices))
        i = 0
        while(ok && lessp(i segCount)
          startPt = nth(i newVertices)
          endPt = nth(plus(i 1) newVertices)
          segWidth = nth(i widths)
          segVertices = list(startPt endPt)

          if(netName then
            created = axlDBCloak('axlDBCreateLine(segVertices segWidth layer netName) '(shape ignoreFixed disableDisplay))
          else
            created = axlDBCloak('axlDBCreateLine(segVertices segWidth layer) '(shape ignoreFixed disableDisplay))
          )

          if(!created then
            ok = nil
            reason = sprintf(nil "axlDBCreateLine failed for segment %d" i)
          )

          i = plus(i 1)
        )
      else
        reason = "axlDeleteObject failed"
      )
    )

    if(!ok then
      axlMsgPut(sprintf(nil "ESBT: cannot move segment at %L: %s" seg->startEnd reason))
      ESBT_addFailureReason(reason)
    )
    ok
  )
)

defun(ESBT_rebuildPathWithMovedSegment (seg moveVec)
  let((parent pathSegs pathSeg idx n i segObj segEnds
       vertices widths newVertices layer netObj netName created ok oldStart oldEnd
       movedStart movedEnd reason segCount segVertices startPt endPt segWidth
       selectedDir prevDir nextDir intersect selectedLen moveLen prevLen nextLen maxSlide)
    parent = seg->parent
    ok = t
    reason = nil

    if(!parent || parent->objType != "path" || !parent->isEtch then
      ok = nil
      reason = "selected segment parent is not an editable etch path"
    )
    if(ok then
      pathSegs = parent->segments
      idx = ESBT_segmentIndexInPath(seg pathSegs)
      n = length(pathSegs)

      if(idx == nil then
        ok = nil
        reason = "selected segment was not found in parent path segments"
      )
    )

    if(ok then
      vertices = nil
      widths = nil
      i = 0

      foreach(segObj pathSegs
        if(segObj->objType != "line" then
          ok = nil
          reason = "parent path contains arc/non-line segments"
        )

        if(ok then
          segEnds = segObj->startEnd
          if(!ESBT_validSegmentEnds(segEnds) then
            ok = nil
            reason = "parent path contains a line segment with invalid endpoints"
          else
            if(i == 0 then
              vertices = list(car(segEnds))
            )
            vertices = append(vertices list(cadr(segEnds)))
            widths = append(widths list(segObj->width))
            i = plus(i 1)
          )
        )
      )
    )

    if(ok then
      oldStart = nth(idx vertices)
      oldEnd = nth(plus(idx 1) vertices)
      selectedDir = ESBT_pointUnit(ESBT_pointSub(oldEnd oldStart))

      if(!selectedDir then
        ok = nil
        reason = "selected segment has zero length"
      else
        movedStart = ESBT_pointAdd(oldStart moveVec)
        movedEnd = ESBT_pointAdd(oldEnd moveVec)
        selectedLen = ESBT_pointDistance(oldEnd oldStart)
        moveLen = ESBT_pointLength(moveVec)

        if(idx > 0 then
          prevDir = ESBT_pointUnit(ESBT_pointSub(oldStart nth(sub1(idx) vertices)))
          if(prevDir then
            intersect = ESBT_lineIntersection(movedStart selectedDir nth(sub1(idx) vertices) prevDir)
            if(intersect then
              prevLen = ESBT_pointDistance(oldStart nth(sub1(idx) vertices))
              maxSlide = plus(selectedLen plus(prevLen times(4.0 moveLen)))
              if(!greaterp(ESBT_pointDistance(intersect movedStart) max(maxSlide 0.001)) then
                movedStart = intersect
              )
            )
          )
        )

        if(idx < sub1(n) then
          nextDir = ESBT_pointUnit(ESBT_pointSub(oldEnd nth(plus(idx 2) vertices)))
          if(nextDir then
            intersect = ESBT_lineIntersection(movedEnd selectedDir nth(plus(idx 2) vertices) nextDir)
            if(intersect then
              nextLen = ESBT_pointDistance(oldEnd nth(plus(idx 2) vertices))
              maxSlide = plus(selectedLen plus(nextLen times(4.0 moveLen)))
              if(!greaterp(ESBT_pointDistance(intersect movedEnd) max(maxSlide 0.001)) then
                movedEnd = intersect
              )
            )
          )
        )
      )
    )

    if(ok then
      newVertices = nil

      if(idx == 0 then
        newVertices = nil
      else
        for(i 0 sub1(idx)
          newVertices = ESBT_appendPointIfNew(newVertices nth(i vertices))
        )
      )

      newVertices = ESBT_appendPointIfNew(newVertices movedStart)
      newVertices = ESBT_appendPointIfNew(newVertices movedEnd)

      if(idx == sub1(n) then
        newVertices = newVertices
      else
        for(i plus(idx 2) n
          newVertices = ESBT_appendPointIfNew(newVertices nth(i vertices))
        )
      )

      layer = parent->layer
      netObj = parent->net
      netName = nil
      if(netObj && netObj != "" then
        netName = netObj->name
      )

      ok = axlDBCloak('axlDeleteObject(parent) '(shape ignoreFixed disableDisplay))
      if(ok then
        segCount = sub1(length(newVertices))
        i = 0
        while(ok && lessp(i segCount)
          startPt = nth(i newVertices)
          endPt = nth(plus(i 1) newVertices)
          segWidth = nth(min(i sub1(length(widths))) widths)
          segVertices = list(startPt endPt)

          if(!ESBT_validPoint(startPt) || !ESBT_validPoint(endPt) then
            ok = nil
            reason = sprintf(nil "invalid endpoint while rebuilding segment %d" i)
          else if(ESBT_pointDistance(startPt endPt) <= 0.000001 then
            created = t
          else
            if(netName then
              created = axlDBCloak('axlDBCreateLine(segVertices segWidth layer netName) '(shape ignoreFixed disableDisplay))
            else
              created = axlDBCloak('axlDBCreateLine(segVertices segWidth layer) '(shape ignoreFixed disableDisplay))
            )

            if(!created then
              ok = nil
              reason = sprintf(nil "axlDBCreateLine failed for segment %d" i)
            )
          ))

          i = plus(i 1)
        )
      else
        reason = "axlDeleteObject failed"
      )
    )

    if(!ok then
      axlMsgPut(sprintf(nil "ESBT: cannot move segment at %L: %s" seg->startEnd reason))
      ESBT_addFailureReason(reason)
    )
    ok
  )
)

defun(ESBT_selectedRouteObjects ()
  ESBT_routeObjectsFromList(axlGetSelSet())
)

defun(ESBT_pickAxis (items)
  let((minX minY maxX maxY box)
    box = caddar(items)
    minX = ESBT_boxMinX(box)
    minY = ESBT_boxMinY(box)
    maxX = ESBT_boxMaxX(box)
    maxY = ESBT_boxMaxY(box)

    foreach(item items
      box = caddr(item)
      minX = min(minX ESBT_boxMinX(box))
      minY = min(minY ESBT_boxMinY(box))
      maxX = max(maxX ESBT_boxMaxX(box))
      maxY = max(maxY ESBT_boxMaxY(box))
    )

    ; Wide selection usually means horizontal traces, so distribute vertically.
    if(greaterp(difference(maxX minX) difference(maxY minY)) then
      "Y"
    else
      "X"
    )
  )
)

defun(ESBT_pickMode (objs)
  let((firstObj dir normal)
    firstObj = car(objs)
    dir = ESBT_segmentUnitDir(firstObj)
    normal = ESBT_segmentNormal(firstObj)

    if(firstObj && ESBT_segmentIsDiagonal(firstObj) && ESBT_allSegmentsParallel(objs dir) && normal then
      list("N" normal)
    else
      list(ESBT_pickAxis(ESBT_buildItems(objs "X" nil)) nil)
    )
  )
)

defun(ESBT_centerValue (box axis normal)
  if(axis == "N" then
    ESBT_pointDot(ESBT_boxCenterPoint(box) normal)
  else
    ESBT_axisCenter(box axis)
  )
)

defun(ESBT_moveVector (axis normal delta)
  if(axis == "N" then
    ESBT_pointScale(normal delta)
  else
    ESBT_axisMovePoint(axis delta)
  )
)

defun(ESBT_axisLabel (axis)
  if(axis == "N" then
    "diagonal normal"
  else
    axis
  )
)

defun(ESBT_validNumberString (value allowFloat)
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

defun(ESBT_setGapFromString (value)
  let((gap)
    if(ESBT_validNumberString(value t) then
      gap = atof(value)
      if(gap >= 0.0 then
        ESBT_EDGE_GAP_MIL = gap
        t
      else
        nil
      )
    else
      nil
    )
  )
)

defun(ESBT_milToDesignUnits (valueMil)
  let((units scale)
    scale = 1.0
    units = axlGetParam("paramDesign")->units
    case(units
      ("mils" scale = 1.0)
      ("millimeters" scale = 0.0254)
      (t scale = 1.0)
    )
    times(valueMil scale)
  )
)

defun(ESBT_routeWidth (obj)
  if(obj && numberp(obj->width) then
    obj->width
  else
    0.0
  )
)

defun(ESBT_buildItems (objs axis normal)
  let((items box center)
    items = nil
    foreach(obj objs
      box = ESBT_objectBox(obj)
      if(box then
        center = ESBT_centerValue(box axis normal)
        if(numberp(center) then
          items = cons(list(obj center box) items)
        )
      )
    )
    sort(items 'ESBT_lessByCenter)
  )
)

defun(ESBT_hasDuplicateParents (objs)
  let((parents parent found obj)
    parents = nil
    found = nil

    foreach(obj objs
      parent = obj->parent
      if(parent && member(parent parents) then
        found = t
      )
      if(parent then
        parents = cons(parent parents)
      )
    )

    found
  )
)

defun(ESBT_distribute (requestedAxis)
  let((sel objs)
    sel = axlGetSelSet()
    objs = ESBT_selectedRouteObjects()
    if(length(objs) == 0 && ESBT_cachedRoutes then
      objs = ESBT_cachedRoutes
    )
    if(length(objs) == 0 then
      objs = ESBT_promptRoutes()
      sel = axlGetSelSet()
    )
    ESBT_distributeObjectsWithSel(objs requestedAxis length(sel))
  )
)

defun(ESBT_distributeObjects (objs requestedAxis)
  ESBT_distributeObjectsWithSel(objs requestedAxis length(objs))
)

defun(ESBT_distributeObjectsWithSel (objs requestedAxis selectedCount)
  let((axis normal mode items orderedItems n edgeGap mark i item obj center target delta moveVec moved failures oldDrc prevTarget prevWidth width anchor firstItem direction)
    objs = ESBT_routeObjectsFromList(objs)

    if(ESBT_hasDuplicateParents(objs) then
      "Select only one straight segment from each cline/path. Multiple selected segments from the same cline cannot be rebuilt safely."
    else if(length(objs) < 2 then
      if(selectedCount == 0 then
        "No objects are selected. Select at least 2 straight route segments, then click the button again."
      else
        sprintf(nil "Selected %d object(s), but fewer than 2 usable route segments were found. Use segment selection and pick straight cline segments, not whole clines." selectedCount)
      )
    else
      if(requestedAxis then
        axis = requestedAxis
        normal = nil
      else
        mode = ESBT_pickMode(objs)
        axis = car(mode)
        normal = cadr(mode)
      )

      items = ESBT_buildItems(objs axis normal)
      n = length(items)
      if(n < 2 then
        sprintf(nil "Only %d selected route segment(s) have usable endpoints. Select at least 2 straight route segments." n)
       else
         edgeGap = ESBT_milToDesignUnits(ESBT_EDGE_GAP_MIL)
         anchor = ESBT_lineAnchorRoute
         firstItem = car(items)
         ; Keep the first route crossed by the selection line fixed. If it is
         ; at the high-coordinate end of the geometric sort, process backwards
         ; and subtract spacing from that fixed first crossing.
         if(anchor && eq(car(firstItem) anchor) then
           orderedItems = items
           direction = 1.0
         else
           orderedItems = reverse(items)
           direction = -1.0
         )
         prevTarget = cadr(car(orderedItems))
         prevWidth = ESBT_routeWidth(car(car(orderedItems)))

        mark = axlDBTransactionStart()
        failures = 0
        ESBT_failureReasons = nil
        oldDrc = ESBT_setOnlineDrc(nil)

        for(i 0 sub1(n)
           item = nth(i orderedItems)
          obj = car(item)
          center = cadr(item)
          width = ESBT_routeWidth(obj)
          if(i == 0 then
            target = center
          else
             target = plus(prevTarget times(direction plus(quotient(plus(prevWidth width) 2.0) edgeGap)))
          )
          delta = difference(target center)

          if(abs(delta) > 0.000001 then
            moveVec = ESBT_moveVector(axis normal delta)
            moved = ESBT_rebuildPathWithMovedSegment(obj moveVec)
            if(!moved then
              failures = plus(failures 1)
            )
          )
          prevTarget = target
          prevWidth = width
        )

        if(failures > 0 then
          axlDBTransactionRollback(mark)
          ESBT_setOnlineDrc(oldDrc)
          sprintf(nil "%d segment(s) could not be moved. No changes were kept.%s" failures ESBT_failureReasonText())
        else
          axlDBTransactionCommit(mark)
          ESBT_setOnlineDrc(oldDrc)
          ESBT_cachedRoutes = nil
          ESBT_lineAnchorRoute = nil
          sprintf(nil "Done: set %d selected route segment(s) to %.3f mil edge gap along %s." n ESBT_EDGE_GAP_MIL ESBT_axisLabel(axis))
        )
      )
    )
    )
  )
)

ESBT_addMenu()
axlMsgPut("Edge Space Routes Line SKILL loaded.")

