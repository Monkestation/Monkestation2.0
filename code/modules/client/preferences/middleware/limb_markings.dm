/// Handles the Markings page, where players stack limb markings on each limb
/datum/preference_middleware/limb_markings
	action_delegations = list(
		"add_limb_marking" = PROC_REF(add_limb_marking),
		"change_limb_marking" = PROC_REF(change_limb_marking),
		"color_limb_marking" = PROC_REF(color_limb_marking),
		"toggle_limb_marking_glow" = PROC_REF(toggle_limb_marking_glow),
		"remove_limb_marking" = PROC_REF(remove_limb_marking),
		"move_limb_marking" = PROC_REF(move_limb_marking),
		"apply_limb_marking_preset" = PROC_REF(apply_limb_marking_preset),
	)

/datum/preference_middleware/limb_markings/get_ui_assets()
	return list(
		get_asset_datum(/datum/asset/spritesheet_batched/limb_markings),
	)

/datum/preference_middleware/limb_markings/get_constant_data()
	var/list/by_zone = list()
	for(var/zone in BODY_ZONES_ALL)
		by_zone[zone] = sort_list(assoc_to_keys(SSaccessories.limb_markings_by_zone[zone]))
	var/list/icons = list()
	for(var/marking_name in SSaccessories.limb_markings)
		icons[marking_name] = sanitize_css_class_name(marking_name)
	return list(
		"markings_by_zone" = by_zone,
		"icons" = icons,
		"presets" = sort_list(assoc_to_keys(GLOB.limb_marking_presets)),
		"max_per_zone" = MAX_LIMB_MARKINGS,
	)

/datum/preference_middleware/limb_markings/get_ui_data(mob/user)
	return list(
		"limb_markings" = preferences.limb_markings,
	)

/// The entries on a zone, or null if the zone isn't a real one
/datum/preference_middleware/limb_markings/proc/zone_entries(zone)
	if(!(zone in BODY_ZONES_ALL))
		return null
	return preferences.limb_markings[zone] || list()

/// Whether index is a whole number pointing into entries
/datum/preference_middleware/limb_markings/proc/valid_index(list/entries, index)
	return isnum(index) && round(index) == index && index >= 1 && index <= length(entries)

/// Whether this marking can go on this zone next to what's already there
/datum/preference_middleware/limb_markings/proc/can_place(zone, list/entries, marking_name)
	if(!istext(marking_name) || !SSaccessories.limb_markings_by_zone[zone][marking_name])
		return FALSE
	for(var/list/entry as anything in entries)
		if(entry["name"] == marking_name)
			return FALSE
	return TRUE

/// A fresh entry for this marking, colored the way the character's mutant colors say
/datum/preference_middleware/limb_markings/proc/new_entry(marking_name)
	var/datum/limb_marking/marking = SSaccessories.limb_markings[marking_name]
	var/primary = preferences.read_preference(/datum/preference/color/mutant_color)
	var/secondary = preferences.read_preference(/datum/preference/color/mutant_color_secondary)
	return list("name" = marking_name, "color" = marking.starting_color(primary, secondary), "glow" = FALSE)

/datum/preference_middleware/limb_markings/proc/markings_changed()
	preferences.character_preview_view?.update_body()
	return TRUE

/datum/preference_middleware/limb_markings/proc/add_limb_marking(list/params, mob/user)
	var/zone = params["zone"]
	var/list/entries = zone_entries(zone)
	if(isnull(entries) || length(entries) >= MAX_LIMB_MARKINGS || !can_place(zone, entries, params["name"]))
		return FALSE
	entries += list(new_entry(params["name"]))
	preferences.limb_markings[zone] = entries
	return markings_changed()

/datum/preference_middleware/limb_markings/proc/change_limb_marking(list/params, mob/user)
	var/zone = params["zone"]
	var/list/entries = zone_entries(zone)
	var/index = params["index"]
	if(isnull(entries) || !valid_index(entries, index) || !can_place(zone, entries, params["name"]))
		return FALSE
	var/list/old_entry = entries[index]
	entries[index] = list("name" = params["name"], "color" = old_entry["color"], "glow" = old_entry["glow"])
	return markings_changed()

/datum/preference_middleware/limb_markings/proc/toggle_limb_marking_glow(list/params, mob/user)
	var/list/entries = zone_entries(params["zone"])
	var/index = params["index"]
	if(isnull(entries) || !valid_index(entries, index))
		return FALSE
	var/list/old_entry = entries[index]
	entries[index] = list("name" = old_entry["name"], "color" = old_entry["color"], "glow" = !old_entry["glow"])
	return markings_changed()

/datum/preference_middleware/limb_markings/proc/remove_limb_marking(list/params, mob/user)
	var/zone = params["zone"]
	var/list/entries = zone_entries(zone)
	var/index = params["index"]
	if(isnull(entries) || !valid_index(entries, index))
		return FALSE
	entries.Cut(index, index + 1)
	if(length(entries))
		preferences.limb_markings[zone] = entries
	else
		preferences.limb_markings -= zone
	return markings_changed()

/datum/preference_middleware/limb_markings/proc/move_limb_marking(list/params, mob/user)
	var/list/entries = zone_entries(params["zone"])
	var/index = params["index"]
	if(isnull(entries) || !valid_index(entries, index))
		return FALSE
	var/other_index = params["up"] ? index - 1 : index + 1
	if(!valid_index(entries, other_index))
		return FALSE
	entries.Swap(index, other_index)
	return markings_changed()

/datum/preference_middleware/limb_markings/proc/apply_limb_marking_preset(list/params, mob/user)
	var/list/preset = GLOB.limb_marking_presets[params["preset"]]
	if(!istext(params["preset"]) || !islist(preset))
		return FALSE
	var/list/new_markings = list()
	for(var/zone in BODY_ZONES_ALL)
		var/list/entries = list()
		for(var/marking_name in preset)
			if(SSaccessories.limb_markings_by_zone[zone][marking_name])
				entries += list(new_entry(marking_name))
		if(length(entries))
			new_markings[zone] = entries
	preferences.limb_markings = sanitize_limb_markings(new_markings)
	return markings_changed()

/datum/preference_middleware/limb_markings/proc/color_limb_marking(list/params, mob/user)
	var/zone = params["zone"]
	var/list/entries = zone_entries(zone)
	var/index = params["index"]
	if(isnull(entries) || !valid_index(entries, index))
		return FALSE
	INVOKE_ASYNC(src, PROC_REF(pick_color), user, zone, entries[index])
	return FALSE

/// Asks for a new color, then writes it only if the entry we asked about is still there: it gets replaced when the marking is swapped and the slot is reloaded on a switch
/datum/preference_middleware/limb_markings/proc/pick_color(mob/user, zone, list/asked_entry)
	var/new_color = tgui_color_picker(user, "Pick a color for [asked_entry["name"]].", "Marking color", asked_entry["color"])
	if(isnull(new_color) || QDELETED(src) || isnull(preferences))
		return
	var/list/entries = preferences.limb_markings[zone]
	for(var/index in 1 to length(entries))
		if(entries[index] != asked_entry)
			continue
		entries[index] = list("name" = asked_entry["name"], "color" = sanitize_hexcolor(new_color, default = COLOR_WHITE), "glow" = asked_entry["glow"])
		markings_changed()
		SStgui.update_uis(preferences)
		return
