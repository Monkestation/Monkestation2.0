/// A marking players can stack on any limb from the Markings tab of character preferences
/datum/limb_marking
	/// Shown in the menu, and the key saved in DNA and savefiles. Has to be unique
	var/name
	var/icon
	/// Each piece is named [icon_state]_[zone], with optional _m/_f and digitigrade_ variants, and [icon_state]_[l|r]_hand for hands
	var/icon_state
	/// A color, or LIMB_MARKING_COLOR_PRIMARY / LIMB_MARKING_COLOR_SECONDARY to start from the character's mutant colors
	var/default_color = COLOR_WHITE
	/// Every icon state in our icon, shared with the other markings in the same file. Filled in by SSaccessories
	var/list/icon_states

/// Whether we have any sprite for this body zone
/datum/limb_marking/proc/fits_zone(zone)
	if(icon_states["[icon_state]_[zone]"] || icon_states["[icon_state]_[zone]_m"] || icon_states["[icon_state]_[zone]_f"] || icon_states["[icon_state]_digitigrade_[zone]"])
		return TRUE
	switch(zone)
		if(BODY_ZONE_L_ARM)
			return !!icon_states["[icon_state]_[BODY_ZONE_PRECISE_L_HAND]"]
		if(BODY_ZONE_R_ARM)
			return !!icon_states["[icon_state]_[BODY_ZONE_PRECISE_R_HAND]"]
	return FALSE

/// The state we draw on the limb itself, or null if we have none for it
/datum/limb_marking/proc/limb_state(obj/item/bodypart/limb)
	var/zone = limb.body_zone
	if((limb.bodyshape & BODYSHAPE_DIGITIGRADE) && icon_states["[icon_state]_digitigrade_[zone]"])
		return "[icon_state]_digitigrade_[zone]"
	var/gender = limb.is_dimorphic ? limb.limb_gender : "m"
	for(var/state in list("[icon_state]_[zone]_[gender]", "[icon_state]_[zone]", "[icon_state]_[zone]_m"))
		if(icon_states[state])
			return state
	return null

/// The state we draw on an arm's hand, or null
/datum/limb_marking/proc/hand_state(obj/item/bodypart/limb)
	if(isnull(limb.aux_zone))
		return null
	var/state = "[icon_state]_[limb.aux_zone]"
	return icon_states[state] ? state : null

/// Cleans limb marking data from a savefile or a preset: drops anything malformed, unknown, spriteless for its zone or repeated, and keeps MAX_LIMB_MARKINGS per zone
/proc/sanitize_limb_markings(list/raw)
	var/list/clean = list()
	if(!islist(raw))
		return clean
	for(var/zone in BODY_ZONES_ALL)
		var/list/raw_entries = raw[zone]
		if(!islist(raw_entries))
			continue
		var/list/offered = SSaccessories.limb_markings_by_zone[zone]
		var/list/entries = list()
		var/list/seen = list()
		for(var/list/entry as anything in raw_entries)
			if(!islist(entry))
				continue
			var/marking_name = entry["name"]
			if(!istext(marking_name) || !offered[marking_name] || seen[marking_name])
				continue
			seen[marking_name] = TRUE
			entries += list(list("name" = marking_name, "color" = sanitize_hexcolor(entry["color"], default = COLOR_WHITE), "glow" = !!entry["glow"]))
			if(length(entries) >= MAX_LIMB_MARKINGS)
				break
		if(length(entries))
			clean[zone] = entries
	return clean

/// The color a freshly added copy of this marking starts with
/datum/limb_marking/proc/starting_color(primary, secondary)
	switch(default_color)
		if(LIMB_MARKING_COLOR_PRIMARY)
			return sanitize_hexcolor(primary, default = COLOR_WHITE)
		if(LIMB_MARKING_COLOR_SECONDARY)
			return sanitize_hexcolor(secondary, default = COLOR_WHITE)
	return default_color
