/datum/asset/simple/tgui
	keep_local_name = TRUE
	assets = list(
		"tgui.bundle.js" = file("tgui/public/tgui.bundle.js"),
		"tgui-vendor.bundle.js" = file("tgui/public/tgui-vendor.bundle.js"),
		"tgui-interfaces.bundle.js" = file("tgui/public/tgui-interfaces.bundle.js"),
		"tgui.bundle.css" = file("tgui/public/tgui.bundle.css"),
	)
	var/ready = FALSE

/datum/asset/simple/tgui/New()
	var/file_list = flist("tgui/public/")
	for(var/_file in file_list)
		if(endswith(_file, ".ttf"))
			assets[_file] = file("tgui/public/[_file]")
	. = ..()

/datum/asset/simple/tgui_panel
	keep_local_name = TRUE
	assets = list(
		"tgui-panel.bundle.js" = file("tgui/public/tgui-panel.bundle.js"),
		"tgui-panel.bundle.css" = file("tgui/public/tgui-panel.bundle.css"),
	)

/// Source maps for the tgui bundles, so crash screens can show real file:line stacks.
/// CDN transport only: there the client fetches a map once it crashes, while plain BYOND transfer would push megabytes of map to every player up front.
/datum/asset/simple/tgui_source_maps
	keep_local_name = TRUE

/datum/asset/simple/tgui_source_maps/New()
	if(istype(SSassets.transport, /datum/asset_transport/webroot))
		for(var/map_name in list("tgui.bundle.js.map", "tgui-vendor.bundle.js.map", "tgui-interfaces.bundle.js.map", "tgui-panel.bundle.js.map"))
			if(fexists("tgui/public/[map_name]"))
				assets[map_name] = file("tgui/public/[map_name]")
	return ..()
