; equal_space_routes_line.il
; Distribute line-selected Allegro route segments with equal center-to-center spacing.
;
; UI:
;   Skill-Tools -> Equal Space Routes...
;
; Commands are still registered internally so the menu can open the form.

ESLT_FORM_FILE = "C:/User Files/Cadence/Allegro/equal_space_routes/equal_space_routes_line.form"
ESLT_form = nil
ESLT_cachedRoutes = nil
ESLT_failureReasons = nil
ESLT_autoSelecting = nil
ESLT_useCachedRoutesOnce = nil
ESLT_lastLineSkippedHidden = 0
ESLT_lastPromptHadLine = nil
ESLT_savedAppMode = nil
ESLT_ROUTE_SCAN_STEP = 5.0

axlCmdRegister("equal space routes" 'ESLT_openForm ?cmdType "interactive")
axlCmdRegister("equal space routes line select" 'ESLT_beginSelectFromForm ?cmdType "interactive")

defun(ESLT_enterNeutralAppMode ()
  let((modeResult)
    ESLT_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then
      ESLT_savedAppMode = car(modeResult)
    )
    if(stringp(ESLT_savedAppMode) then
      errset(axlUIAppMode('none) t)
    )
  )
)

defun(ESLT_restoreAppMode ()
  if(stringp(ESLT_savedAppMode) then
    errset(axlUIAppMode('set ESLT_savedAppMode) t)
  )
  ESLT_savedAppMode = nil
)

defun(ESLT_openForm ()
  if(ESLT_form then
    axlFormClose(ESLT_form)
    ESLT_form = nil
  )

  ESLT_form = axlFormCreate((gensym) ESLT_FORM_FILE nil 'ESLT_formAction t)
  if(ESLT_form then
    axlFormTitle(ESLT_form "Equal Space Routes Line")
    axlFormDisplay(ESLT_form)
    axlMsgPut("ESLT: Auto Line Select started. Draw a selection line, right-click Done, or Cancel/empty to stop.")
    axlShell("equal space routes line select")
  else
    axlMsgPut(strcat("ESLT: Cannot open form file: " ESLT_FORM_FILE))
  )
)

defun(ESLT_formAction (form)
  case(form->curField
    ("Select_button"
      axlShell("equal space routes line select")
    )
  )
)

defun(ESLT_beginSelectFromForm ()
  let((result)
    if(ESLT_autoSelecting then
      axlMsgPut("ESLT: Clearing stale select state before Line Select.")
      ESLT_autoSelecting = nil
    )
    axlMsgPut("ESLT: Line Select loop started.")
    ESLT_enterNeutralAppMode()
    result = errset(ESLT_selectAndAutoLoop() t)
    ESLT_restoreAppMode()
    ESLT_autoSelecting = nil
    if(!result then
      axlMsgPut("ESLT: Line Select loop stopped by error. State reset.")
    )
  )
)

defun(ESLT_enterDirectLineEndPoint (p1)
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

defun(ESLT_promptLine ()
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
      p2 = ESLT_enterDirectLineEndPoint(p1)
    )

    if(ESLT_validPoint(p1) && ESLT_validPoint(p2) &&
       ESLT_pointLength(ESLT_pointSub(p2 p1)) > 0.000001 then
      list(p1 p2)
    else
      nil
    )
  )
)

defun(ESLT_promptRoutes ()
  let((line objs)
    ESLT_lastPromptHadLine = nil
    line = ESLT_promptLine()
    if(line then
      ESLT_lastPromptHadLine = t
      objs = ESLT_routeObjectsCrossingLine(car(line) cadr(line))
    else
      objs = nil
    )
    ESLT_cachedRoutes = objs
    objs
  )
)

defun(ESLT_selectRoutes ()
  let((objs count)
    objs = ESLT_promptRoutes()
    count = length(objs)

    if(count > 0 then
      axlMsgPut(sprintf(nil "ESLT: Selected %d usable route segment(s)." count))
    else
      axlMsgPut("ESLT: No route segments were selected.")
    )
  )
)

defun(ESLT_selectAndAutoOnce ()
  let((objs msg)
    if(!ESLT_autoSelecting then
      ESLT_autoSelecting = t

      objs = ESLT_promptRoutes()
      if(length(objs) > 0 then
        axlMsgPut(sprintf(nil "ESLT: Selected %d usable route segment(s). Running automatic spacing..." length(objs)))
        msg = ESLT_distributeObjects(objs nil)
        if(msg then
          axlMsgPut(strcat("ESLT: " msg))
        )
      else
        if(ESLT_lastPromptHadLine then
          axlMsgPut("ESLT: No route segments crossed. Draw another selection line.")
        else
          axlMsgPut("ESLT: Line Select canceled or empty.")
        )
      )

      ESLT_autoSelecting = nil
    )
  )
)

defun(ESLT_selectAndAutoLoop ()
  let((objs msg keepGoing)
    if(!ESLT_autoSelecting then
      ESLT_autoSelecting = t
      keepGoing = t

      while(keepGoing
        objs = ESLT_promptRoutes()
        if(length(objs) > 0 then
          axlMsgPut(sprintf(nil "ESLT: Selected %d usable route segment(s). Running automatic spacing..." length(objs)))
          msg = ESLT_distributeObjects(objs nil)
          if(msg then
            axlMsgPut(strcat("ESLT: " msg))
          )
        else
          if(ESLT_lastPromptHadLine then
            axlMsgPut("ESLT: No route segments crossed. Draw another selection line.")
          else
            axlMsgPut("ESLT: Line Select stopped.")
            keepGoing = nil
          )
        )
      )

      ESLT_autoSelecting = nil
    )
  )
)

defun(ESLT_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "equal space routes")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Equal Space Routes Line..." "equal space routes")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

defun(ESLT_distributeAuto ()
  ESLT_distribute(nil)
)

defun(ESLT_distributeX ()
  ESLT_distribute("X")
)

defun(ESLT_distributeY ()
  ESLT_distribute("Y")
)

defun(ESLT_ptX (pt)
  car(pt)
)

defun(ESLT_ptY (pt)
  cadr(pt)
)

defun(ESLT_validPoint (pt)
  if(pt && listp(pt) && numberp(ESLT_ptX(pt)) && numberp(ESLT_ptY(pt)) then
    t
  else
    nil
  )
)

defun(ESLT_validSegmentEnds (ends)
  if(ends && ESLT_validPoint(car(ends)) && ESLT_validPoint(cadr(ends)) then
    t
  else
    nil
  )
)

defun(ESLT_boxMinX (box)
  ESLT_ptX(car(box))
)

defun(ESLT_boxMinY (box)
  ESLT_ptY(car(box))
)

defun(ESLT_boxMaxX (box)
  ESLT_ptX(cadr(box))
)

defun(ESLT_boxMaxY (box)
  ESLT_ptY(cadr(box))
)

defun(ESLT_boxCenterX (box)
  quotient(plus(ESLT_boxMinX(box) ESLT_boxMaxX(box)) 2.0)
)

defun(ESLT_boxCenterY (box)
  quotient(plus(ESLT_boxMinY(box) ESLT_boxMaxY(box)) 2.0)
)

defun(ESLT_segmentBox (seg)
  let((ends p1 p2)
    ends = seg->startEnd
    if(ESLT_validSegmentEnds(ends) then
      p1 = car(ends)
      p2 = cadr(ends)
      list(
        list(min(ESLT_ptX(p1) ESLT_ptX(p2)) min(ESLT_ptY(p1) ESLT_ptY(p2)))
        list(max(ESLT_ptX(p1) ESLT_ptX(p2)) max(ESLT_ptY(p1) ESLT_ptY(p2)))
      )
    else
      nil
    )
  )
)

defun(ESLT_objectBox (obj)
  let((box)
    box = nil
    if(obj && obj->objType == "line" then
      box = ESLT_segmentBox(obj)
    )
    if(!box && obj then
      box = axlDBGetExtents(obj nil)
    )
    box
  )
)

defun(ESLT_axisCenter (box axis)
  if(axis == "X" then
    ESLT_boxCenterX(box)
  else
    ESLT_boxCenterY(box)
  )
)

defun(ESLT_axisMovePoint (axis delta)
  if(axis == "X" then
    list(delta 0.0)
  else
    list(0.0 delta)
  )
)

defun(ESLT_pointAdd (a b)
  list(plus(ESLT_ptX(a) ESLT_ptX(b)) plus(ESLT_ptY(a) ESLT_ptY(b)))
)

defun(ESLT_pointSub (a b)
  list(difference(ESLT_ptX(a) ESLT_ptX(b)) difference(ESLT_ptY(a) ESLT_ptY(b)))
)

defun(ESLT_pointScale (pt scale)
  list(times(ESLT_ptX(pt) scale) times(ESLT_ptY(pt) scale))
)

defun(ESLT_pointDot (a b)
  plus(times(ESLT_ptX(a) ESLT_ptX(b)) times(ESLT_ptY(a) ESLT_ptY(b)))
)

defun(ESLT_pointCross (a b)
  difference(times(ESLT_ptX(a) ESLT_ptY(b)) times(ESLT_ptY(a) ESLT_ptX(b)))
)

defun(ESLT_pointLength (pt)
  sqrt(plus(times(ESLT_ptX(pt) ESLT_ptX(pt)) times(ESLT_ptY(pt) ESLT_ptY(pt))))
)

defun(ESLT_pointDistance (a b)
  ESLT_pointLength(ESLT_pointSub(a b))
)

defun(ESLT_pointUnit (pt)
  let((len)
    len = ESLT_pointLength(pt)
    if(len < 0.000001 then
      nil
    else
      ESLT_pointScale(pt quotient(1.0 len))
    )
  )
)

defun(ESLT_lineIntersection (p r q s)
  let((den tVal)
    den = ESLT_pointCross(r s)
    if(abs(den) < 0.000001 then
      nil
    else
      tVal = quotient(ESLT_pointCross(ESLT_pointSub(q p) s) den)
      ESLT_pointAdd(p ESLT_pointScale(r tVal))
    )
  )
)

defun(ESLT_segmentUnitDir (seg)
  let((ends)
    ends = seg->startEnd
    if(ESLT_validSegmentEnds(ends) then
      ESLT_pointUnit(ESLT_pointSub(cadr(ends) car(ends)))
    else
      nil
    )
  )
)

defun(ESLT_segmentIsDiagonal (seg)
  let((ends dx dy)
    ends = seg->startEnd
    if(ESLT_validSegmentEnds(ends) then
      dx = abs(difference(ESLT_ptX(cadr(ends)) ESLT_ptX(car(ends))))
      dy = abs(difference(ESLT_ptY(cadr(ends)) ESLT_ptY(car(ends))))
    )
    if(numberp(dx) && numberp(dy) && dx > 0.000001 && dy > 0.000001 then
      t
    else
      nil
    )
  )
)

defun(ESLT_segmentParallelToDir (seg dir)
  let((segDir)
    segDir = ESLT_segmentUnitDir(seg)
    if(segDir && dir && abs(ESLT_pointCross(segDir dir)) < 0.001 then
      t
    else
      nil
    )
  )
)

defun(ESLT_allSegmentsParallel (objs dir)
  let((ok obj)
    ok = t
    foreach(obj objs
      if(!ESLT_segmentParallelToDir(obj dir) then
        ok = nil
      )
    )
    ok
  )
)

defun(ESLT_segmentNormal (seg)
  let((ends dx dy normal)
    ends = seg->startEnd
    normal = nil
    if(ESLT_validSegmentEnds(ends) then
      dx = difference(ESLT_ptX(cadr(ends)) ESLT_ptX(car(ends)))
      dy = difference(ESLT_ptY(cadr(ends)) ESLT_ptY(car(ends)))
      if(abs(dx) > 0.000001 && abs(dy) > 0.000001 then
        if(times(dx dy) < 0.0 then
          normal = ESLT_pointUnit(list(abs(dy) abs(dx)))
        else
          normal = ESLT_pointUnit(list(difference(0.0 abs(dy)) abs(dx)))
        )
      )
    )
    normal
  )
)

defun(ESLT_boxCenterPoint (box)
  list(ESLT_boxCenterX(box) ESLT_boxCenterY(box))
)

defun(ESLT_pointMovedOnAxis (pt axis delta)
  if(axis == "X" then
    list(plus(ESLT_ptX(pt) delta) ESLT_ptY(pt))
  else
    list(ESLT_ptX(pt) plus(ESLT_ptY(pt) delta))
  )
)

defun(ESLT_pointMovedAlongSegment (pt farPt axis delta)
  let((dx dy s)
    dx = difference(ESLT_ptX(farPt) ESLT_ptX(pt))
    dy = difference(ESLT_ptY(farPt) ESLT_ptY(pt))

    if(axis == "X" then
      if(abs(dx) < 0.000001 then
        ; Segment is vertical in X ??can't slide; fall back to axial move
        ESLT_pointMovedOnAxis(pt axis delta)
      else
        s = quotient(delta dx)
        list(plus(ESLT_ptX(pt) delta) plus(ESLT_ptY(pt) times(s dy)))
      )
    else
      if(abs(dy) < 0.000001 then
        ; Segment is horizontal in Y ??can't slide; fall back to axial move
        ESLT_pointMovedOnAxis(pt axis delta)
      else
        s = quotient(delta dy)
        list(plus(ESLT_ptX(pt) times(s dx)) plus(ESLT_ptY(pt) delta))
      )
    )
  )
)

defun(ESLT_pointsEqual (a b)
  if(a && b && abs(difference(ESLT_ptX(a) ESLT_ptX(b))) < 0.000001 && abs(difference(ESLT_ptY(a) ESLT_ptY(b))) < 0.000001 then
    t
  else
    nil
  )
)

defun(ESLT_appendPointIfNew (pts pt)
  if(pts && ESLT_pointsEqual(car(reverse(pts)) pt) then
    pts
  else
    append(pts list(pt))
  )
)

defun(ESLT_needsDogleg (a b)
  let((dx dy)
    dx = abs(difference(ESLT_ptX(b) ESLT_ptX(a)))
    dy = abs(difference(ESLT_ptY(b) ESLT_ptY(a)))
    if(dx > 0.000001 && dy > 0.000001 && abs(difference(dx dy)) > 0.000001 then
      t
    else
      nil
    )
  )
)

defun(ESLT_appendDoglegIfNeeded (pts fixed moved)
  if(ESLT_validPoint(fixed) && ESLT_validPoint(moved) && ESLT_needsDogleg(fixed moved) then
    ESLT_appendPointIfNew(pts list(ESLT_ptX(moved) ESLT_ptY(fixed)))
  else
    pts
  )
)

defun(ESLT_legalLineAngle (a b)
  let((dx dy)
    dx = abs(difference(ESLT_ptX(b) ESLT_ptX(a)))
    dy = abs(difference(ESLT_ptY(b) ESLT_ptY(a)))
    if(dx <= 0.000001 || dy <= 0.000001 || abs(difference(dx dy)) <= 0.000001 then
      t
    else
      nil
    )
  )
)

defun(ESLT_validateRebuildSegments (vertices widths)
  let((reason segCount i startPt endPt segWidth)
    reason = nil
    segCount = sub1(length(vertices))
    i = 0
    while(!reason && lessp(i segCount)
      startPt = nth(i vertices)
      endPt = nth(plus(i 1) vertices)
      segWidth = nth(min(i sub1(length(widths))) widths)
      if(!ESLT_validPoint(startPt) || !ESLT_validPoint(endPt) then
        reason = sprintf(nil "invalid endpoint while rebuilding segment %d" i)
      else if(ESLT_pointDistance(startPt endPt) > 0.000001 then
        if(!numberp(segWidth) || segWidth <= 0.0 then
          reason = sprintf(nil "invalid width while rebuilding segment %d" i)
        else if(!ESLT_legalLineAngle(startPt endPt) then
          reason = sprintf(nil "illegal angle while rebuilding segment %d" i)
        ))
      ))
      i = plus(i 1)
    )
    reason
  )
)

defun(ESLT_addFailureReason (reason)
  if(reason && !member(reason ESLT_failureReasons) then
    ESLT_failureReasons = append(ESLT_failureReasons list(reason))
  )
)

defun(ESLT_failureReasonText ()
  let((text reason)
    text = ""
    foreach(reason ESLT_failureReasons
      text = strcat(text "\n- " reason)
    )
    text
  )
)

defun(ESLT_setOnlineDrc (enabled)
  let((oldValue)
    oldValue = axlDBControl('drcEnable)
    axlDBControl('drcEnable enabled)
    oldValue
  )
)

defun(ESLT_lessByCenter (a b)
  lessp(cadr(a) cadr(b))
)

defun(ESLT_routeObject (obj)
  if(obj && obj->objType == "line" && obj->isEtch && ESLT_validSegmentEnds(obj->startEnd) then
    obj
  else
    nil
  )
)

defun(ESLT_routeObjectsFromList (sel)
  let((objs obj routeObj box)
    objs = nil

    foreach(obj sel
      routeObj = ESLT_routeObject(obj)
      box = ESLT_objectBox(routeObj)
      if(routeObj && box && !member(routeObj objs) then
        objs = cons(routeObj objs)
      )
    )

    reverse(objs)
  )
)

defun(ESLT_valueBetween (v a b)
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

defun(ESLT_pointOnSegment (pt a b)
  if(abs(ESLT_pointCross(ESLT_pointSub(b a) ESLT_pointSub(pt a))) < 0.000001 &&
     ESLT_valueBetween(ESLT_ptX(pt) ESLT_ptX(a) ESLT_ptX(b)) &&
     ESLT_valueBetween(ESLT_ptY(pt) ESLT_ptY(a) ESLT_ptY(b)) then
    t
  else
    nil
  )
)

defun(ESLT_segmentsIntersect (a b c d)
  let((ab cd ac ad ca cb o1 o2 o3 o4)
    ab = ESLT_pointSub(b a)
    cd = ESLT_pointSub(d c)
    ac = ESLT_pointSub(c a)
    ad = ESLT_pointSub(d a)
    ca = ESLT_pointSub(a c)
    cb = ESLT_pointSub(b c)

    o1 = ESLT_pointCross(ab ac)
    o2 = ESLT_pointCross(ab ad)
    o3 = ESLT_pointCross(cd ca)
    o4 = ESLT_pointCross(cd cb)

    if((o1 > 0.000001 && o2 < -0.000001 || o1 < -0.000001 && o2 > 0.000001) &&
       (o3 > 0.000001 && o4 < -0.000001 || o3 < -0.000001 && o4 > 0.000001) then
      t
    else if(abs(o1) < 0.000001 && ESLT_pointOnSegment(c a b) then
      t
    else if(abs(o2) < 0.000001 && ESLT_pointOnSegment(d a b) then
      t
    else if(abs(o3) < 0.000001 && ESLT_pointOnSegment(a c d) then
      t
    else if(abs(o4) < 0.000001 && ESLT_pointOnSegment(b c d) then
      t
    else
      nil
    )))))
  )
)

defun(ESLT_collectRouteSegmentsFromPath (pathObj)
  let((objs seg)
    objs = nil
    if(pathObj && pathObj->objType == "path" && pathObj->isEtch then
      foreach(seg pathObj->segments
        if(ESLT_routeObject(seg) then
          objs = cons(seg objs)
        )
      )
    )
    objs
  )
)

defun(ESLT_collectRouteSegmentsFromBranch (branch)
  let((objs child)
    objs = nil
    if(branch then
      foreach(child branch->children
        if(child->objType == "path" then
          objs = append(ESLT_collectRouteSegmentsFromPath(child) objs)
        else if(child->children then
          objs = append(ESLT_collectRouteSegmentsFromBranch(child) objs)
        ))
      )
    )
    objs
  )
)

defun(ESLT_allRouteSegments ()
  let((design objs net branch)
    design = axlDBGetDesign()
    objs = nil
    if(design then
      foreach(net design->nets
        foreach(branch net->branches
          objs = append(ESLT_collectRouteSegmentsFromBranch(branch) objs)
        )
      )
    )
    objs
  )
)

defun(ESLT_segmentIntersectionPoint (a b c d)
  let((ab cd den tVal pt)
    ab = ESLT_pointSub(b a)
    cd = ESLT_pointSub(d c)
    den = ESLT_pointCross(ab cd)
    if(abs(den) < 0.000001 then
      if(ESLT_pointOnSegment(c a b) then
        c
      else if(ESLT_pointOnSegment(d a b) then
        d
      else if(ESLT_pointOnSegment(a c d) then
        a
      else if(ESLT_pointOnSegment(b c d) then
        b
      else
        nil
      ))))
    else
      tVal = quotient(ESLT_pointCross(ESLT_pointSub(c a) cd) den)
      pt = ESLT_pointAdd(a ESLT_pointScale(ab tVal))
      if(ESLT_pointOnSegment(pt a b) && ESLT_pointOnSegment(pt c d) then
        pt
      else
        nil
      )
    )
  )
)

defun(ESLT_visibleRouteAtPointMatches (seg pt)
  let((sel objs obj found)
    found = nil
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("noall" "clinesegs" "linesegs")
      ?onButtons list("noall" "clinesegs" "linesegs")
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    objs = ESLT_routeObjectsFromList(sel)
    foreach(obj objs
      if(obj == seg then
        found = t
      )
    )
    axlClearSelSet()
    found
  )
)

defun(ESLT_visibleRoutesAtPoint (pt)
  let((sel objs)
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("noall" "clinesegs" "linesegs")
      ?onButtons list("noall" "clinesegs" "linesegs")
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    objs = ESLT_routeObjectsFromList(sel)
    axlClearSelSet()
    objs
  )
)

defun(ESLT_visibleRoutesAlongLine (p1 p2)
  let((objs dir len step dist pt obj)
    objs = nil
    dir = ESLT_pointUnit(ESLT_pointSub(p2 p1))
    len = ESLT_pointLength(ESLT_pointSub(p2 p1))
    if(dir && len > 0.000001 then
      step = ESLT_ROUTE_SCAN_STEP
      if(lessp(step quotient(len 400.0)) then
        step = quotient(len 400.0)
      )
      dist = 0.0
      while(dist <= len
        pt = ESLT_pointAdd(p1 ESLT_pointScale(dir dist))
        foreach(obj ESLT_visibleRoutesAtPoint(pt)
          if(!member(obj objs) then
            objs = cons(obj objs)
          )
        )
        dist = plus(dist step)
      )
      foreach(obj ESLT_visibleRoutesAtPoint(p2)
        if(!member(obj objs) then
          objs = cons(obj objs)
        )
      )
    )
    reverse(objs)
  )
)

defun(ESLT_routeObjectsCrossingLine (p1 p2)
  let((objs selected seg ends hitPt obj)
    objs = ESLT_allRouteSegments()
    foreach(obj ESLT_visibleRoutesAlongLine(p1 p2)
      if(!member(obj objs) then
        objs = cons(obj objs)
      )
    )
    selected = nil
    ESLT_lastLineSkippedHidden = 0
    foreach(seg objs
      ends = seg->startEnd
      if(ESLT_validSegmentEnds(ends) &&
         ESLT_segmentsIntersect(p1 p2 car(ends) cadr(ends)) &&
         !member(seg selected) then
        hitPt = ESLT_segmentIntersectionPoint(p1 p2 car(ends) cadr(ends))
        if(hitPt && ESLT_visibleRouteAtPointMatches(seg hitPt) then
          selected = cons(seg selected)
        else
          ESLT_lastLineSkippedHidden = plus(ESLT_lastLineSkippedHidden 1)
        )
      )
    )
    if(ESLT_lastLineSkippedHidden > 0 then
      axlMsgPut(sprintf(nil "ESLT: Skipped %d crossed segment(s) that are not selectable at the current visibility/filter state." ESLT_lastLineSkippedHidden))
    )
    reverse(selected)
  )
)

defun(ESLT_segmentIndexInPath (seg pathSegs)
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

defun(ESLT_rebuildPathWithMovedSegment_legacy (seg moveVec)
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
      idx = ESLT_segmentIndexInPath(seg pathSegs)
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
          if(!ESLT_validSegmentEnds(segEnds) then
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
      segDx = difference(ESLT_ptX(oldEnd) ESLT_ptX(oldStart))
      segDy = difference(ESLT_ptY(oldEnd) ESLT_ptY(oldStart))
      if(abs(segDx) < 0.000001 || abs(segDy) < 0.000001 then
        ; Axis-aligned selected segment ??slide shared vertices along adjacent segment direction
        if(idx > 0 then
          movedStart = ESLT_pointMovedAlongSegment(oldStart nth(sub1(idx) vertices) axis delta)
        else
          movedStart = ESLT_pointMovedOnAxis(oldStart axis delta)
        )
        if(idx < sub1(n) then
          movedEnd = ESLT_pointMovedAlongSegment(oldEnd nth(plus(idx 2) vertices) axis delta)
        else
          movedEnd = ESLT_pointMovedOnAxis(oldEnd axis delta)
        )
      else
        ; Diagonal selected segment ??move endpoints axially (original behavior)
        movedStart = ESLT_pointMovedOnAxis(oldStart axis delta)
        movedEnd = ESLT_pointMovedOnAxis(oldEnd axis delta)
      )

      newVertices = nil

      if(idx == 0 then
        ; Terminal endpoint follows the moved segment; do not create a short reconnect stub.
        newVertices = nil
      else
        for(i 0 sub1(idx)
          newVertices = ESLT_appendPointIfNew(newVertices nth(i vertices))
        )
      )

      newVertices = ESLT_appendPointIfNew(newVertices movedStart)
      newVertices = ESLT_appendPointIfNew(newVertices movedEnd)

      if(idx == sub1(n) then
        ; Terminal endpoint follows the moved segment; do not create a short reconnect stub.
        newVertices = newVertices
      else
        for(i plus(idx 2) n
          newVertices = ESLT_appendPointIfNew(newVertices nth(i vertices))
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
      axlMsgPut(sprintf(nil "ESLT: cannot move segment at %L: %s" seg->startEnd reason))
      ESLT_addFailureReason(reason)
    )
    ok
  )
)

defun(ESLT_rebuildPathWithMovedSegment (seg moveVec)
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
      idx = ESLT_segmentIndexInPath(seg pathSegs)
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
          if(!ESLT_validSegmentEnds(segEnds) then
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
      selectedDir = ESLT_pointUnit(ESLT_pointSub(oldEnd oldStart))

      if(!selectedDir then
        ok = nil
        reason = "selected segment has zero length"
      else
        movedStart = ESLT_pointAdd(oldStart moveVec)
        movedEnd = ESLT_pointAdd(oldEnd moveVec)
        selectedLen = ESLT_pointDistance(oldEnd oldStart)
        moveLen = ESLT_pointLength(moveVec)

        if(idx > 0 then
          prevDir = ESLT_pointUnit(ESLT_pointSub(oldStart nth(sub1(idx) vertices)))
          if(prevDir then
            intersect = ESLT_lineIntersection(movedStart selectedDir nth(sub1(idx) vertices) prevDir)
            if(intersect then
              prevLen = ESLT_pointDistance(oldStart nth(sub1(idx) vertices))
              maxSlide = plus(selectedLen plus(prevLen times(4.0 moveLen)))
              if(!greaterp(ESLT_pointDistance(intersect movedStart) max(maxSlide 0.001)) then
                movedStart = intersect
              )
            )
          )
        )

        if(idx < sub1(n) then
          nextDir = ESLT_pointUnit(ESLT_pointSub(oldEnd nth(plus(idx 2) vertices)))
          if(nextDir then
            intersect = ESLT_lineIntersection(movedEnd selectedDir nth(plus(idx 2) vertices) nextDir)
            if(intersect then
              nextLen = ESLT_pointDistance(oldEnd nth(plus(idx 2) vertices))
              maxSlide = plus(selectedLen plus(nextLen times(4.0 moveLen)))
              if(!greaterp(ESLT_pointDistance(intersect movedEnd) max(maxSlide 0.001)) then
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
          newVertices = ESLT_appendPointIfNew(newVertices nth(i vertices))
        )
      )

      newVertices = ESLT_appendPointIfNew(newVertices movedStart)
      newVertices = ESLT_appendPointIfNew(newVertices movedEnd)

      if(idx == sub1(n) then
        newVertices = newVertices
      else
        for(i plus(idx 2) n
          newVertices = ESLT_appendPointIfNew(newVertices nth(i vertices))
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

          if(!ESLT_validPoint(startPt) || !ESLT_validPoint(endPt) then
            ok = nil
            reason = sprintf(nil "invalid endpoint while rebuilding segment %d" i)
          else if(ESLT_pointDistance(startPt endPt) <= 0.000001 then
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
      axlMsgPut(sprintf(nil "ESLT: cannot move segment at %L: %s" seg->startEnd reason))
      ESLT_addFailureReason(reason)
    )
    ok
  )
)

defun(ESLT_selectedRouteObjects ()
  ESLT_routeObjectsFromList(axlGetSelSet())
)

defun(ESLT_pickAxis (items)
  let((minX minY maxX maxY box)
    box = caddar(items)
    minX = ESLT_boxMinX(box)
    minY = ESLT_boxMinY(box)
    maxX = ESLT_boxMaxX(box)
    maxY = ESLT_boxMaxY(box)

    foreach(item items
      box = caddr(item)
      minX = min(minX ESLT_boxMinX(box))
      minY = min(minY ESLT_boxMinY(box))
      maxX = max(maxX ESLT_boxMaxX(box))
      maxY = max(maxY ESLT_boxMaxY(box))
    )

    ; Wide selection usually means horizontal traces, so distribute vertically.
    if(greaterp(difference(maxX minX) difference(maxY minY)) then
      "Y"
    else
      "X"
    )
  )
)

defun(ESLT_pickMode (objs)
  let((firstObj dir normal)
    firstObj = car(objs)
    dir = ESLT_segmentUnitDir(firstObj)
    normal = ESLT_segmentNormal(firstObj)

    if(firstObj && ESLT_segmentIsDiagonal(firstObj) && ESLT_allSegmentsParallel(objs dir) && normal then
      list("N" normal)
    else
      list(ESLT_pickAxis(ESLT_buildItems(objs "X" nil)) nil)
    )
  )
)

defun(ESLT_centerValue (box axis normal)
  if(axis == "N" then
    ESLT_pointDot(ESLT_boxCenterPoint(box) normal)
  else
    ESLT_axisCenter(box axis)
  )
)

defun(ESLT_moveVector (axis normal delta)
  if(axis == "N" then
    ESLT_pointScale(normal delta)
  else
    ESLT_axisMovePoint(axis delta)
  )
)

defun(ESLT_axisLabel (axis)
  if(axis == "N" then
    "diagonal normal"
  else
    axis
  )
)

defun(ESLT_buildItems (objs axis normal)
  let((items box center)
    items = nil
    foreach(obj objs
      box = ESLT_objectBox(obj)
      if(box then
        center = ESLT_centerValue(box axis normal)
        if(numberp(center) then
          items = cons(list(obj center box) items)
        )
      )
    )
    sort(items 'ESLT_lessByCenter)
  )
)

defun(ESLT_hasDuplicateParents (objs)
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

defun(ESLT_distribute (requestedAxis)
  let((sel objs)
    sel = axlGetSelSet()
    objs = ESLT_selectedRouteObjects()
    if(length(objs) == 0 && ESLT_cachedRoutes then
      objs = ESLT_cachedRoutes
    )
    if(length(objs) == 0 then
      objs = ESLT_promptRoutes()
      sel = axlGetSelSet()
    )
    ESLT_distributeObjectsWithSel(objs requestedAxis length(sel))
  )
)

defun(ESLT_distributeObjects (objs requestedAxis)
  ESLT_distributeObjectsWithSel(objs requestedAxis length(objs))
)

defun(ESLT_distributeObjectsWithSel (objs requestedAxis selectedCount)
  let((axis normal mode items n firstCenter lastCenter step mark i item obj center target delta moveVec moved failures oldDrc)
    objs = ESLT_routeObjectsFromList(objs)

    if(ESLT_hasDuplicateParents(objs) then
      "Select only one straight segment from each cline/path. Multiple selected segments from the same cline cannot be rebuilt safely."
    else if(length(objs) < 3 then
      if(selectedCount == 0 then
        "No objects are selected. Select at least 3 straight route segments, then click the button again."
      else
        sprintf(nil "Selected %d object(s), but fewer than 3 usable route segments were found. Use segment selection and pick straight cline segments, not whole clines." selectedCount)
      )
    else
      if(requestedAxis then
        axis = requestedAxis
        normal = nil
      else
        mode = ESLT_pickMode(objs)
        axis = car(mode)
        normal = cadr(mode)
      )

      items = ESLT_buildItems(objs axis normal)
      n = length(items)
      if(n < 3 then
        sprintf(nil "Only %d selected route segment(s) have usable endpoints. Select at least 3 straight route segments." n)
      else
        firstCenter = cadr(car(items))
        lastCenter = cadr(nth(sub1(n) items))
        step = quotient(difference(lastCenter firstCenter) sub1(n))

        mark = axlDBTransactionStart()
        failures = 0
        ESLT_failureReasons = nil
        oldDrc = ESLT_setOnlineDrc(nil)

        for(i 0 sub1(n)
          item = nth(i items)
          obj = car(item)
          center = cadr(item)
          target = plus(firstCenter times(i step))
          delta = difference(target center)

          if(abs(delta) > 0.000001 then
            moveVec = ESLT_moveVector(axis normal delta)
            moved = ESLT_rebuildPathWithMovedSegment(obj moveVec)
            if(!moved then
              failures = plus(failures 1)
            )
          )
        )

        if(failures > 0 then
          axlDBTransactionRollback(mark)
          ESLT_setOnlineDrc(oldDrc)
          sprintf(nil "%d segment(s) could not be moved. No changes were kept.%s" failures ESLT_failureReasonText())
        else
          axlDBTransactionCommit(mark)
          ESLT_setOnlineDrc(oldDrc)
          ESLT_cachedRoutes = nil
          sprintf(nil "Done: distributed %d selected route segment(s) along %s." n ESLT_axisLabel(axis))
        )
      )
    )
    )
  )
)

ESLT_addMenu()
axlMsgPut("Equal Space Routes Line SKILL loaded.")

