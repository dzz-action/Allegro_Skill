; cut_line_copper.il
; Draw a visible cut line and use it to cut visible cline segments and copper shapes.

VCL_FORM_FILE = "C:/User Files/Cadence/Allegro/cut_line_copper/cut_line_copper.form"
VCL_form = nil
VCL_CUT_WIDTH = 6.0
VCL_MARKER_WIDTH = 2.0
VCL_MARKER_LAYER = "BOARD GEOMETRY/CUT_LINE"
VCL_ROUTE_SCAN_STEP = 5.0
VCL_endpointRouteCache = nil
VCL_lastMarker = nil
VCL_markerObjects = nil
VCL_markerP1 = nil
VCL_markerP2 = nil
VCL_savedAppMode = nil

axlCmdRegister("cut line copper" 'VCL_openForm ?cmdType "interactive")
axlCmdRegister("cut line copper start" 'VCL_run ?cmdType "interactive")

defun(VCL_enterNeutralAppMode ()
  let((modeResult)
    VCL_savedAppMode = nil
    modeResult = errset(axlUIAppMode('mode) t)
    if(modeResult then
      VCL_savedAppMode = car(modeResult)
    )
    if(stringp(VCL_savedAppMode) then
      errset(axlUIAppMode('none) t)
    )
  )
)

defun(VCL_restoreAppMode ()
  if(stringp(VCL_savedAppMode) then
    errset(axlUIAppMode('set VCL_savedAppMode) t)
  )
  VCL_savedAppMode = nil
)

defun(VCL_ptX (pt)
  car(pt)
)

defun(VCL_ptY (pt)
  cadr(pt)
)

defun(VCL_validPoint (pt)
  if(pt && listp(pt) && numberp(VCL_ptX(pt)) && numberp(VCL_ptY(pt)) then
    t
  else
    nil
  )
)

defun(VCL_validSegmentEnds (ends)
  if(ends && VCL_validPoint(car(ends)) && VCL_validPoint(cadr(ends)) then
    t
  else
    nil
  )
)

defun(VCL_pointAdd (a b)
  list(plus(VCL_ptX(a) VCL_ptX(b)) plus(VCL_ptY(a) VCL_ptY(b)))
)

defun(VCL_pointSub (a b)
  list(difference(VCL_ptX(a) VCL_ptX(b)) difference(VCL_ptY(a) VCL_ptY(b)))
)

defun(VCL_pointScale (pt scale)
  list(times(VCL_ptX(pt) scale) times(VCL_ptY(pt) scale))
)

defun(VCL_pointDot (a b)
  plus(times(VCL_ptX(a) VCL_ptX(b)) times(VCL_ptY(a) VCL_ptY(b)))
)

defun(VCL_pointCross (a b)
  difference(times(VCL_ptX(a) VCL_ptY(b)) times(VCL_ptY(a) VCL_ptX(b)))
)

defun(VCL_pointLength (pt)
  sqrt(plus(times(VCL_ptX(pt) VCL_ptX(pt)) times(VCL_ptY(pt) VCL_ptY(pt))))
)

defun(VCL_pointUnit (pt)
  let((len)
    len = VCL_pointLength(pt)
    if(len < 0.000001 then
      nil
    else
      VCL_pointScale(pt quotient(1.0 len))
    )
  )
)

defun(VCL_valueBetween (v a b)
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

defun(VCL_pointOnSegment (pt a b)
  if(abs(VCL_pointCross(VCL_pointSub(b a) VCL_pointSub(pt a))) < 0.000001 &&
     VCL_valueBetween(VCL_ptX(pt) VCL_ptX(a) VCL_ptX(b)) &&
     VCL_valueBetween(VCL_ptY(pt) VCL_ptY(a) VCL_ptY(b)) then
    t
  else
    nil
  )
)

defun(VCL_boxMinX (box)
  VCL_ptX(car(box))
)

defun(VCL_boxMinY (box)
  VCL_ptY(car(box))
)

defun(VCL_boxMaxX (box)
  VCL_ptX(cadr(box))
)

defun(VCL_boxMaxY (box)
  VCL_ptY(cadr(box))
)

defun(VCL_boxDiagonalLength (box)
  VCL_pointLength(
    list(
      difference(VCL_boxMaxX(box) VCL_boxMinX(box))
      difference(VCL_boxMaxY(box) VCL_boxMinY(box))
    )
  )
)

defun(VCL_pointsClose (a b)
  if(VCL_validPoint(a) && VCL_validPoint(b) &&
     VCL_pointLength(VCL_pointSub(a b)) < 0.001 then
    t
  else
    nil
  )
)

defun(VCL_segmentIntersectionPoint (a b c d)
  let((ab cd den tVal pt)
    ab = VCL_pointSub(b a)
    cd = VCL_pointSub(d c)
    den = VCL_pointCross(ab cd)
    if(abs(den) < 0.000001 then
      if(VCL_pointOnSegment(c a b) then
        c
      else if(VCL_pointOnSegment(d a b) then
        d
      else if(VCL_pointOnSegment(a c d) then
        a
      else if(VCL_pointOnSegment(b c d) then
        b
      else
        nil
      ))))
    else
      tVal = quotient(VCL_pointCross(VCL_pointSub(c a) cd) den)
      pt = VCL_pointAdd(a VCL_pointScale(ab tVal))
      if(VCL_pointOnSegment(pt a b) && VCL_pointOnSegment(pt c d) then
        pt
      else
        nil
      )
    )
  )
)

defun(VCL_routeObject (obj)
  if(obj && obj->objType == "line" && obj->isEtch && VCL_validSegmentEnds(obj->startEnd) then
    obj
  else
    nil
  )
)

defun(VCL_routeObjectsFromList (sel)
  let((objs obj routeObj)
    objs = nil
    foreach(obj sel
      routeObj = VCL_routeObject(obj)
      if(routeObj && !member(routeObj objs) then
        objs = cons(routeObj objs)
      )
    )
    reverse(objs)
  )
)

defun(VCL_netObjectOfObject (obj)
  let((netValue parentValue netObj parentObj)
    netValue = nil
    parentValue = nil
    netObj = nil
    parentObj = nil
    if(obj then
      netValue = errset(obj->net t)
      if(netValue then
        netObj = car(netValue)
      )
      if(!netObj || netObj == "" then
        parentValue = errset(obj->parent t)
        if(parentValue then
          parentObj = car(parentValue)
          if(parentObj then
            netValue = errset(parentObj->net t)
            if(netValue then
              netObj = car(netValue)
            )
          )
        )
      )
    )
    netObj
  )
)

defun(VCL_netNameOfObject (obj)
  let((netObj)
    netObj = VCL_netObjectOfObject(obj)
    if(netObj && netObj != "" then
      netObj->name
    else
      nil
    )
  )
)

defun(VCL_sameNetName (a b)
  if(a && b && a == b then
    t
  else
    nil
  )
)

defun(VCL_createRouteLineWithNet (points width layer netObj netName)
  let((created)
    created = nil
    if(netObj && netObj != "" then
      created = axlDBCloak('axlDBCreateLine(points width layer netObj) '(shape ignoreFixed disableDisplay))
    )
    if(!created && netName then
      created = axlDBCloak('axlDBCreateLine(points width layer netName) '(shape ignoreFixed disableDisplay))
    )
    created
  )
)

defun(VCL_collectRouteSegmentsFromPath (pathObj)
  let((objs seg)
    objs = nil
    if(pathObj && pathObj->objType == "path" && pathObj->isEtch then
      foreach(seg pathObj->segments
        if(VCL_routeObject(seg) then
          objs = cons(seg objs)
        )
      )
    )
    objs
  )
)

defun(VCL_collectRouteSegmentsFromBranch (branch)
  let((objs child)
    objs = nil
    if(branch then
      foreach(child branch->children
        if(child->objType == "path" then
          objs = append(VCL_collectRouteSegmentsFromPath(child) objs)
        else if(child->children then
          objs = append(VCL_collectRouteSegmentsFromBranch(child) objs)
        ))
      )
    )
    objs
  )
)

defun(VCL_allRouteSegments ()
  let((design objs net branch)
    design = axlDBGetDesign()
    objs = nil
    if(design then
      foreach(net design->nets
        foreach(branch net->branches
          objs = append(VCL_collectRouteSegmentsFromBranch(branch) objs)
        )
      )
    )
    objs
  )
)

defun(VCL_routeSegmentTouchesPoint (seg pt)
  let((ends)
    ends = seg->startEnd
    if(VCL_validSegmentEnds(ends) &&
       (VCL_pointsClose(car(ends) pt) || VCL_pointsClose(cadr(ends) pt)) then
      t
    else
      nil
    )
  )
)

defun(VCL_sameNetRouteAtEndpoint (seg pt netName)
  let((found obj objs)
    found = nil
    if(VCL_endpointRouteCache then
      objs = VCL_endpointRouteCache
    else
      objs = VCL_allRouteSegments()
    )
    foreach(obj objs
      if(obj != seg &&
         VCL_routeSegmentTouchesPoint(obj pt) &&
         VCL_sameNetName(VCL_netNameOfObject(obj) netName) then
        found = t
      )
    )
    found
  )
)

defun(VCL_sameNetSelectableAtPoint (seg pt netName)
  let((sel obj found)
    found = nil
    axlClearSelSet()
    errset(
      axlSetFindFilter(
        ?enabled list("noall" "clinesegs" "linesegs" "pins" "vias")
        ?onButtons list("noall" "clinesegs" "linesegs" "pins" "vias")
      )
      t
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    foreach(obj sel
      if(obj != seg && VCL_sameNetName(VCL_netNameOfObject(obj) netName) then
        found = t
      )
    )
    axlClearSelSet()
    found
  )
)

defun(VCL_routeEndpointConnectedToNet (seg pt netName)
  if(netName &&
     (VCL_sameNetRouteAtEndpoint(seg pt netName) ||
      VCL_sameNetSelectableAtPoint(seg pt netName)) then
    t
  else
    nil
  )
)

defun(VCL_visibleRouteAtPointMatches (seg pt)
  let((sel objs obj found)
    found = nil
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("noall" "clinesegs" "linesegs")
      ?onButtons list("noall" "clinesegs" "linesegs")
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    objs = VCL_routeObjectsFromList(sel)
    foreach(obj objs
      if(obj == seg then
        found = t
      )
    )
    axlClearSelSet()
    found
  )
)

defun(VCL_visibleRoutesAtPoint (pt)
  let((sel objs)
    axlClearSelSet()
    axlSetFindFilter(
      ?enabled list("noall" "clinesegs" "linesegs")
      ?onButtons list("noall" "clinesegs" "linesegs")
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    objs = VCL_routeObjectsFromList(sel)
    axlClearSelSet()
    objs
  )
)

defun(VCL_visibleRoutesAlongLine (p1 p2)
  let((objs dir len step dist pt obj)
    objs = nil
    dir = VCL_pointUnit(VCL_pointSub(p2 p1))
    len = VCL_pointLength(VCL_pointSub(p2 p1))
    if(dir && len > 0.000001 then
      step = VCL_ROUTE_SCAN_STEP
      if(lessp(step quotient(len 400.0)) then
        step = quotient(len 400.0)
      )
      dist = 0.0
      while(dist <= len
        pt = VCL_pointAdd(p1 VCL_pointScale(dir dist))
        foreach(obj VCL_visibleRoutesAtPoint(pt)
          if(!member(obj objs) then
            objs = cons(obj objs)
          )
        )
        dist = plus(dist step)
      )
      foreach(obj VCL_visibleRoutesAtPoint(p2)
        if(!member(obj objs) then
          objs = cons(obj objs)
        )
      )
    )
    reverse(objs)
  )
)

defun(VCL_routesCrossingLine (p1 p2)
  let((objs selected seg ends hitPt obj)
    objs = VCL_allRouteSegments()
    foreach(obj VCL_visibleRoutesAlongLine(p1 p2)
      if(!member(obj objs) then
        objs = cons(obj objs)
      )
    )
    VCL_endpointRouteCache = objs
    selected = nil
    foreach(seg objs
      ends = seg->startEnd
      hitPt = VCL_segmentIntersectionPoint(p1 p2 car(ends) cadr(ends))
      if(hitPt && !member(seg selected) && VCL_visibleRouteAtPointMatches(seg hitPt) then
        selected = cons(list(seg hitPt) selected)
      )
    )
    reverse(selected)
  )
)

defun(VCL_cutRouteSegment (seg hitPt cutWidth)
  let((ends startPt endPt dir len routeCutWidth half tVal leftEnd rightStart layer netObj netName width ok created1 created2 startConnected endConnected keepLeft keepRight)
    ok = nil
    ends = seg->startEnd
    startPt = car(ends)
    endPt = cadr(ends)
    dir = VCL_pointUnit(VCL_pointSub(endPt startPt))
    len = VCL_pointLength(VCL_pointSub(endPt startPt))
    width = seg->width
    if(width && width > 0.0 then
      routeCutWidth = width
    else
      routeCutWidth = cutWidth
    )
    half = quotient(routeCutWidth 2.0)

    if(dir && len > plus(routeCutWidth 0.000001) then
      tVal = VCL_pointDot(VCL_pointSub(hitPt startPt) dir)
      if(tVal > half && tVal < difference(len half) then
        leftEnd = VCL_pointAdd(startPt VCL_pointScale(dir difference(tVal half)))
        rightStart = VCL_pointAdd(startPt VCL_pointScale(dir plus(tVal half)))
        layer = seg->layer
        netObj = VCL_netObjectOfObject(seg)
        netName = VCL_netNameOfObject(seg)
        startConnected = VCL_routeEndpointConnectedToNet(seg startPt netName)
        endConnected = VCL_routeEndpointConnectedToNet(seg endPt netName)
        keepLeft = t
        keepRight = t
        if(netName && startConnected && !endConnected then
          keepRight = nil
        )
        if(netName && endConnected && !startConnected then
          keepLeft = nil
        )

        if(!netName then
          if(axlDBCloak('axlDeleteObject(seg) '(shape ignoreFixed disableDisplay)) then
            ok = t
          )
        else
          if(axlDBCloak('axlDeleteObject(seg) '(shape ignoreFixed disableDisplay)) then
            ok = nil
            created1 = nil
            created2 = nil

            if(keepLeft && VCL_pointLength(VCL_pointSub(leftEnd startPt)) > 0.000001 then
              created1 = VCL_createRouteLineWithNet(list(startPt leftEnd) width layer netObj netName)
            else
              created1 = t
            )

            if(keepRight && VCL_pointLength(VCL_pointSub(endPt rightStart)) > 0.000001 then
              created2 = VCL_createRouteLineWithNet(list(rightStart endPt) width layer netObj netName)
            else
              created2 = t
            )

            if(created1 && created2 then
              ok = t
            )
          )
        )
      else
        ok = nil
      )
    else
      ok = nil
    )
    ok
  )
)

defun(VCL_shapesFromSelection ()
  let((sel objs obj shapeObj)
    sel = axlGetSelSet()
    objs = nil
    foreach(obj sel
      shapeObj = nil
      if(obj && (obj->objType == "shape" || obj->objType == "shapeBoundary") then
        shapeObj = obj
      )
      if(shapeObj && !member(shapeObj objs) then
        objs = cons(shapeObj objs)
      )
    )
    reverse(objs)
  )
)

defun(VCL_shapesAlongLine (p1 p2)
  let((dir len step count i pt shapes shape found)
    shapes = nil
    dir = VCL_pointUnit(VCL_pointSub(p2 p1))
    len = VCL_pointLength(VCL_pointSub(p2 p1))
    if(dir && len > 0.000001 then
      step = max(quotient(VCL_CUT_WIDTH 2.0) 5.0)
      count = max(2 fix(quotient(len step)))
      axlSetFindFilter(
        ?enabled list("noall" "shapes")
        ?onButtons list("noall" "shapes")
      )
      for(i 0 count
        pt = VCL_pointAdd(p1 VCL_pointScale(dir quotient(times(len i) count)))
        axlClearSelSet()
        axlAddSelectPoint(pt)
        foreach(shape VCL_shapesFromSelection()
          found = member(shape shapes)
          if(!found then
            shapes = cons(shape shapes)
          )
        )
      )
      axlClearSelSet()
    )
    reverse(shapes)
  )
)

defun(VCL_cutPolygonPoints (p1 p2 width)
  let((dir normal half)
    dir = VCL_pointUnit(VCL_pointSub(p2 p1))
    if(dir then
      half = quotient(width 2.0)
      normal = list(times(-1.0 VCL_ptY(dir)) VCL_ptX(dir))
      list(
        VCL_pointAdd(p1 VCL_pointScale(normal half))
        VCL_pointAdd(p2 VCL_pointScale(normal half))
        VCL_pointAdd(p2 VCL_pointScale(normal times(-1.0 half)))
        VCL_pointAdd(p1 VCL_pointScale(normal times(-1.0 half)))
        VCL_pointAdd(p1 VCL_pointScale(normal half))
      )
    else
      nil
    )
  )
)

defun(VCL_extendedCutLineForShape (shape p1 p2 cutWidth)
  let((target box dir len mid extend)
    target = shape
    if(shape && shape->shapeBoundary then
      target = shape->shapeBoundary
    )

    dir = VCL_pointUnit(VCL_pointSub(p2 p1))
    if(target && dir then
      box = axlDBGetExtents(target nil)
      if(box then
        len = VCL_boxDiagonalLength(box)
        mid = VCL_pointScale(VCL_pointAdd(p1 p2) 0.5)
        extend = plus(len times(cutWidth 4.0))
        list(
          VCL_pointAdd(mid VCL_pointScale(dir times(-1.0 extend)))
          VCL_pointAdd(mid VCL_pointScale(dir extend))
        )
      else
        list(p1 p2)
      )
    else
      list(p1 p2)
    )
  )
)

defun(VCL_shapeBoundaryObject (shape)
  if(shape && shape->shapeBoundary then
    shape->shapeBoundary
  else
    shape
  )
)

defun(VCL_shapeLayer (shape)
  let((target layerValue)
    target = VCL_shapeBoundaryObject(shape)
    layerValue = errset(target->layer t)
    if(layerValue then
      car(layerValue)
    else
      nil
    )
  )
)

defun(VCL_shapeNetName (shape)
  let((target netValue netObj)
    target = VCL_shapeBoundaryObject(shape)
    netValue = errset(target->net t)
    if(!netValue && shape then
      netValue = errset(shape->net t)
    )
    if(netValue then
      netObj = car(netValue)
      if(netObj && netObj != "" then
        netObj->name
      else
        nil
      )
    else
      nil
    )
  )
)

defun(VCL_shapeIsDynamic (shape)
  let((target dynValue)
    target = VCL_shapeBoundaryObject(shape)
    dynValue = errset(target->isDynamic t)
    if(shape && shape->shapeBoundary then
      t
    else if(dynValue && car(dynValue) then
      t
    else
      nil
    ))
  )
)

defun(VCL_halfPlanePolygonPoints (p1 p2 side shape cutWidth)
  let((target box dir normal len extend mid offset farP1 farP2)
    target = VCL_shapeBoundaryObject(shape)
    dir = VCL_pointUnit(VCL_pointSub(p2 p1))
    if(target && dir then
      box = axlDBGetExtents(target nil)
      if(box then
        len = VCL_boxDiagonalLength(box)
        extend = plus(times(len 2.0) times(cutWidth 8.0))
        mid = VCL_pointScale(VCL_pointAdd(p1 p2) 0.5)
        normal = list(times(-1.0 VCL_ptY(dir)) VCL_ptX(dir))
        offset = VCL_pointScale(normal times(side quotient(cutWidth 2.0)))
        farP1 = VCL_pointAdd(mid VCL_pointScale(dir times(-1.0 extend)))
        farP2 = VCL_pointAdd(mid VCL_pointScale(dir extend))
        list(
          VCL_pointAdd(farP1 offset)
          VCL_pointAdd(farP2 offset)
          VCL_pointAdd(VCL_pointAdd(farP2 VCL_pointScale(normal times(side extend))) offset)
          VCL_pointAdd(VCL_pointAdd(farP1 VCL_pointScale(normal times(side extend))) offset)
          VCL_pointAdd(farP1 offset)
        )
      else
        nil
      )
    else
      nil
    )
  )
)

defun(VCL_pathFromPoints (pts)
  let((rpath pt restPts)
    rpath = nil
    if(pts then
      rpath = axlPathStart(list(car(pts)))
      restPts = cdr(pts)
      foreach(pt restPts
        axlPathLine(rpath nil pt)
      )
    )
    rpath
  )
)

defun(VCL_polyFromPoints (pts)
  let((rpath polyResult)
    rpath = VCL_pathFromPoints(pts)
    if(rpath then
      polyResult = errset(axlPolyFromDB(rpath) t)
      if(polyResult && car(polyResult) then
        car(car(polyResult))
      else
        nil
      )
    else
      nil
    )
  )
)

defun(VCL_polysFromShapeSide (shape p1 p2 side cutWidth)
  let((target shapePolyResult shapePoly halfPts halfPoly opResult)
    target = VCL_shapeBoundaryObject(shape)
    if(target then
      shapePolyResult = errset(axlPolyFromDB(target) t)
      if(shapePolyResult && car(shapePolyResult) then
        shapePoly = car(car(shapePolyResult))
        halfPts = VCL_halfPlanePolygonPoints(p1 p2 side shape cutWidth)
        halfPoly = VCL_polyFromPoints(halfPts)
        if(shapePoly && halfPoly then
          opResult = errset(axlPolyOperation(shapePoly halfPoly 'AND) t)
          if(opResult then
            car(opResult)
          else
            nil
          )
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

defun(VCL_createdShapeObjectFromResult (ret)
  let((result typeCheck)
    if(ret then
      result = car(ret)
      if(result then
        typeCheck = errset(result->objType t)
        if(typeCheck then
          result
        else if(listp(result) then
          car(result)
        else
          nil
        ))
      else
        nil
      )
    else
      nil
    )
  )
)

defun(VCL_createShapesFromPolys (polys dynamicFlag layer netName)
  let((created count ret poly shapeObj)
    count = 0
    foreach(poly polys
      if(poly then
        if(netName then
          ret = errset(axlDBCreateShape(poly t layer netName) t)
        else
          ret = errset(axlDBCreateShape(poly t layer) t)
        )
        if(ret && car(ret) then
          count = plus(count 1)
          shapeObj = VCL_createdShapeObjectFromResult(ret)
          if(dynamicFlag && shapeObj then
            errset(axlShapeDynamicUpdate(shapeObj t) t)
          )
        )
      )
    )
    count
  )
)

defun(VCL_splitShapeWithCutLine (shape p1 p2 cutWidth)
  let((target layer netName dynamicFlag leftPolys rightPolys createdLeft createdRight ok)
    ok = nil
    target = VCL_shapeBoundaryObject(shape)
    layer = VCL_shapeLayer(shape)
    netName = VCL_shapeNetName(shape)
    dynamicFlag = VCL_shapeIsDynamic(shape)

    if(target && layer then
      leftPolys = VCL_polysFromShapeSide(shape p1 p2 1 cutWidth)
      rightPolys = VCL_polysFromShapeSide(shape p1 p2 -1 cutWidth)
      if(length(leftPolys) > 0 && length(rightPolys) > 0 then
        if(axlDBCloak('axlDeleteObject(target) '(shape ignoreFixed disableDisplay)) then
          createdLeft = VCL_createShapesFromPolys(leftPolys dynamicFlag layer netName)
          createdRight = VCL_createShapesFromPolys(rightPolys dynamicFlag layer netName)
          if(createdLeft > 0 && createdRight > 0 then
            ok = t
          )
        )
      )
    )
    ok
  )
)

defun(VCL_addMarkerObject (obj)
  if(obj && !member(obj VCL_markerObjects) then
    VCL_markerObjects = cons(obj VCL_markerObjects)
    VCL_lastMarker = obj
  )
)

defun(VCL_saveCreatedMarkerObjects (created)
  let((result typeCheck obj)
    if(created then
      result = car(created)
      if(result then
        typeCheck = errset(result->objType t)
        if(typeCheck then
          VCL_addMarkerObject(result)
        else if(listp(result) then
          foreach(obj result
            VCL_addMarkerObject(obj)
          )
        else
          VCL_addMarkerObject(result)
        ))
      )
    )
  )
)

defun(VCL_drawMarker (p1 p2)
  let((layerExists)
    VCL_markerObjects = nil
    VCL_lastMarker = nil
    VCL_markerP1 = p1
    VCL_markerP2 = p2
    layerExists = errset(axlIsLayer(VCL_MARKER_LAYER) t)
    if(!layerExists || !car(layerExists) then
      errset(axlLayerCreateNonConductor(VCL_MARKER_LAYER) t)
    )
    errset(axlVisibleLayer(VCL_MARKER_LAYER t) t)
    errset(axlVisibleUpdate(t) t)
    errset(axlDBCreateLine(list(p1 p2) VCL_MARKER_WIDTH VCL_MARKER_LAYER) t)
  )
)

defun(VCL_objectOnMarkerLayer (obj)
  let((layerValue)
    layerValue = errset(obj->layer t)
    if(layerValue && car(layerValue) == VCL_MARKER_LAYER then
      t
    else
      nil
    )
  )
)

defun(VCL_markerLineObject (obj)
  let((ends)
    if(obj && VCL_objectOnMarkerLayer(obj) then
      if(obj->objType == "line" then
        ends = obj->startEnd
        if(VCL_validSegmentEnds(ends) then
          if((VCL_pointsClose(car(ends) VCL_markerP1) && VCL_pointsClose(cadr(ends) VCL_markerP2)) ||
             (VCL_pointsClose(car(ends) VCL_markerP2) && VCL_pointsClose(cadr(ends) VCL_markerP1)) ||
             (VCL_pointOnSegment(car(ends) VCL_markerP1 VCL_markerP2) &&
              VCL_pointOnSegment(cadr(ends) VCL_markerP1 VCL_markerP2)) then
            t
          else
            nil
          )
        else
          t
        )
      else
        t
      )
    else
      nil
    )
  )
)

defun(VCL_collectMarkerObjectsAtPoint (pt allMode)
  let((sel objs obj)
    objs = nil
    axlClearSelSet()
    if(allMode then
      axlSetFindFilter(?enabled list("all") ?onButtons list("all"))
    else
      axlSetFindFilter(
        ?enabled list("noall" "lines")
        ?onButtons list("noall" "lines")
      )
    )
    axlAddSelectPoint(pt)
    sel = axlGetSelSet()
    foreach(obj sel
      if(VCL_markerLineObject(obj) && !member(obj objs) then
        objs = cons(obj objs)
      )
    )
    axlClearSelSet()
    objs
  )
)

defun(VCL_findMarkerObjectsByLineMode (allMode)
  let((objs dir len count i pt found obj)
    objs = nil
    if(VCL_validPoint(VCL_markerP1) && VCL_validPoint(VCL_markerP2) then
      dir = VCL_pointUnit(VCL_pointSub(VCL_markerP2 VCL_markerP1))
      len = VCL_pointLength(VCL_pointSub(VCL_markerP2 VCL_markerP1))
      if(dir && len > 0.000001 then
        count = 12
        for(i 0 count
          pt = VCL_pointAdd(VCL_markerP1 VCL_pointScale(dir quotient(times(len i) count)))
          foreach(obj VCL_collectMarkerObjectsAtPoint(pt allMode)
            found = member(obj objs)
            if(!found then
              objs = cons(obj objs)
            )
          )
        )
      )
    )
    objs
  )
)

defun(VCL_findMarkerObjectsByLine ()
  let((objs)
    objs = VCL_findMarkerObjectsByLineMode(nil)
    if(length(objs) == 0 then
      objs = VCL_findMarkerObjectsByLineMode(t)
    )
    objs
  )
)

defun(VCL_enterDirectLineEndPoint (p1)
  let((rbResult pointResult p2)
    errset(axlClearDynamics() t)
    rbResult = errset(axlAddSimpleRbandDynamics(p1 "directline" ?origin p1 ?var_point list(0.0 0.0)) t)
    if(!rbResult then
      errset(axlAddSimpleRbandDynamics(p1 "directline") t)
    )
    pointResult = errset(axlEnterPoint(?prompts list("Pick end point of visible cut line.")) t)
    errset(axlClearDynamics() t)
    if(pointResult then
      p2 = car(pointResult)
    else
      p2 = nil
    )
    p2
  )
)

defun(VCL_deleteMarker ()
  let((marker markers deleted)
    markers = VCL_findMarkerObjectsByLine()
    foreach(marker markers
      deleted = errset(axlDeleteObject(marker) t)
      if(!deleted || !car(deleted) then
        errset(axlDBCloak('axlDeleteObject(marker) '(shape ignoreFixed disableDisplay)) t)
      )
    )
    VCL_markerObjects = nil
    VCL_lastMarker = nil
    VCL_markerP1 = nil
    VCL_markerP2 = nil
    errset(axlVisibleUpdate(t) t)
  )
)

defun(VCL_promptLine ()
  let((p1 p2)
    p1 = axlEnterPoint(?prompts list("Pick start point of visible cut line."))
    if(p1 then
      p2 = VCL_enterDirectLineEndPoint(p1)
    )
    if(VCL_validPoint(p1) && VCL_validPoint(p2) &&
       VCL_pointLength(VCL_pointSub(p2 p1)) > 0.000001 then
      list(p1 p2)
    else
      nil
    )
  )
)

defun(VCL_cutOnce (line)
  let((p1 p2 routes shapes mark routeCuts routeFails shapeCuts shapeFails item seg hitPt oldDrc)
    p1 = car(line)
    p2 = cadr(line)
    VCL_endpointRouteCache = nil
    VCL_drawMarker(p1 p2)
    routes = VCL_routesCrossingLine(p1 p2)
    shapes = VCL_shapesAlongLine(p1 p2)
    VCL_deleteMarker()

    if(length(routes) == 0 && length(shapes) == 0 then
      axlMsgPut("VCL: No visible route segments or shapes were crossed by the cut line.")
    else
      mark = axlDBTransactionStart()
      oldDrc = axlDBControl('drcEnable)
      axlDBControl('drcEnable nil)
      routeCuts = 0
      routeFails = 0
      shapeCuts = 0
      shapeFails = 0

      foreach(item routes
        seg = car(item)
        hitPt = cadr(item)
        if(VCL_cutRouteSegment(seg hitPt VCL_CUT_WIDTH) then
          routeCuts = plus(routeCuts 1)
        else
          routeFails = plus(routeFails 1)
        )
      )

      foreach(shape shapes
        if(VCL_splitShapeWithCutLine(shape p1 p2 VCL_CUT_WIDTH) then
          shapeCuts = plus(shapeCuts 1)
        else
          shapeFails = plus(shapeFails 1)
        )
      )

      if(routeFails > 0 || shapeFails > 0 then
        axlDBTransactionRollback(mark)
        axlDBControl('drcEnable oldDrc)
        axlMsgPut(sprintf(nil "VCL: Cut failed. Rolled back. Route failures: %d, shape failures: %d." routeFails shapeFails))
      else
        axlDBTransactionCommit(mark)
        axlDBControl('drcEnable oldDrc)
        axlMsgPut(sprintf(nil "VCL: Cut complete. Routes cut: %d, copper shapes cut: %d. Shape/fallback cut width: %.3f." routeCuts shapeCuts VCL_CUT_WIDTH))
      )
    )
    VCL_endpointRouteCache = nil
  )
)

defun(VCL_run ()
  let((line keepGoing result)
    keepGoing = t
    axlMsgPut("VCL: Continuous cut started. Cancel or enter an empty cut line to stop.")
    VCL_enterNeutralAppMode()
    result = errset(
      while(keepGoing
        line = VCL_promptLine()
        if(line then
          VCL_cutOnce(line)
        else
          keepGoing = nil
          VCL_deleteMarker()
          axlMsgPut("VCL: Continuous cut stopped.")
        )
      )
      t
    )
    VCL_restoreAppMode()
    if(!result then
      VCL_deleteMarker()
      axlMsgPut("VCL: Continuous cut stopped by error. State reset.")
    )
  )
)

defun(VCL_formAction (form)
  case(form->curField
    ("Start_button"
      axlShell("cut line copper start")
    )
  )
)

defun(VCL_openForm ()
  if(VCL_form then
    axlFormClose(VCL_form)
    VCL_form = nil
  )

  VCL_form = axlFormCreate((gensym) VCL_FORM_FILE nil 'VCL_formAction t)
  if(VCL_form then
    axlFormTitle(VCL_form "Cut Line/Copper")
    axlFormDisplay(VCL_form)
    axlMsgPut("VCL: Cut Line/Copper opened. Pick two points to cut visible routes and copper.")
    axlShell("cut line copper start")
  else
    axlMsgPut(strcat("VCL: Cannot open form file: " VCL_FORM_FILE))
  )
)

defun(VCL_addMenu ()
  let((item routeMenu)
    if(!boundp('ESROUTES_UNIFIED_MENU) || !ESROUTES_UNIFIED_MENU then
      item = axlUIMenuFind(nil "cut line copper")
      if(!item then
        routeMenu = '(
          (popup "Skill-Tools")
          ("Cut Line/Copper..." "cut line copper")
        )
        axlUIMenuRegister(-1 routeMenu)
      )
    )
  )
)

VCL_addMenu()
axlMsgPut("Cut Line/Copper SKILL loaded.")
