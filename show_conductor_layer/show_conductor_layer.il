; Show one conductor layer by its index, or all conductors and the outline with 0.

defun(SCL_showConductorLayer (@rest args)
  prog((layerIndex conductorLayers selectedLayers layerName)
    unless(length(args) == 1 && (car(args) == "0" || rexMatchp("^[1-9][0-9]*$" car(args)))
      axlMsgPut("Usage: show conductor layer <layer number or 0 for all>")
      return(nil)
    )

    layerIndex = atoi(car(args))
    conductorLayers = setof(layer axlXSectionGet(nil 'all) layer->conductor)
    when(null(conductorLayers) || layerIndex < 0 || layerIndex > length(conductorLayers)
      return(nil)
    )

    if(layerIndex == 0 then
      selectedLayers = conductorLayers
      axlVisibleLayer("BOARD GEOMETRY/DESIGN_OUTLINE" t)
      axlVisibleLayer("BOARD GEOMETRY/OUTLINE" t)
    else
      selectedLayers = list(nth(layerIndex - 1 conductorLayers))
      layerName = car(selectedLayers)->name
      unless(axlLayerGet(strcat("ETCH/" layerName))
        axlMsgPut(sprintf(nil "Cannot display conductor layer %s." layerName))
        return(nil)
      )
      axlVisibleDesign(nil)
    )

    foreach(layer selectedLayers
      foreach(layerClass '("ETCH/" "PIN/" "VIA CLASS/" "PLAN/" "DRC ERROR CLASS/")
        axlVisibleLayer(strcat(layerClass layer->name) t)
      )
    )
    axlVisibleUpdate(nil)
    if(layerIndex == 0 then
      axlMsgPut("Showing all conductor layers and the board outline.")
    else
      axlMsgPut(sprintf(nil "Showing only conductor layer %d: %s" layerIndex layerName))
    )
    return(t)
  )
)

axlCmdRegister("show conductor layer" 'SCL_showConductorLayer ?cmdType "general")
