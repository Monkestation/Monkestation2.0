/// One picture per limb marking for the Markings page, keyed by sanitize_css_class_name(marking name)
/datum/asset/spritesheet_batched/limb_markings
	name = "limb_markings"
	early = TRUE

/datum/asset/spritesheet_batched/limb_markings/create_spritesheets()
	var/static/list/body_states = list("human_chest_m", "human_head_m", "human_l_arm", "human_r_arm", "human_l_hand", "human_r_hand", "human_l_leg", "human_r_leg")
	var/datum/universal_icon/body = uni_icon('icons/blanks/32x32.dmi', "nothing")
	for(var/state in body_states)
		body.blend_icon(uni_icon('icons/mob/human/bodyparts_greyscale.dmi', state), ICON_OVERLAY)
	body.blend_color("#9a9a9a", ICON_MULTIPLY)

	for(var/marking_name, marking_datum in SSaccessories.limb_markings)
		var/datum/limb_marking/marking = marking_datum
		var/datum/universal_icon/thumbnail = body.copy()
		var/tint = (marking.default_color == LIMB_MARKING_COLOR_PRIMARY || marking.default_color == LIMB_MARKING_COLOR_SECONDARY) ? "#e0a040" : marking.default_color
		var/head_only = TRUE
		for(var/zone in BODY_ZONES_ALL)
			if(zone != BODY_ZONE_HEAD && marking.fits_zone(zone))
				head_only = FALSE
			for(var/state in thumbnail_states(marking, zone))
				thumbnail.blend_icon(uni_icon(marking.icon, state, color = tint), ICON_OVERLAY)
		// a face marking is a few pixels at full size, so zoom in on the head like the moth antennae previews do
		if(head_only)
			thumbnail.scale(64, 64)
			thumbnail.crop(15, 64 - 31, 15 + 31, 64)
		insert_icon(sanitize_css_class_name(marking_name), thumbnail)

/// The states of this marking a male, non-digitigrade body would show for this zone, falling back to digitigrade legs
/datum/asset/spritesheet_batched/limb_markings/proc/thumbnail_states(datum/limb_marking/marking, zone)
	. = list()
	for(var/state in list("[marking.icon_state]_[zone]_m", "[marking.icon_state]_[zone]", "[marking.icon_state]_digitigrade_[zone]"))
		if(marking.icon_states[state])
			. += state
			break
	var/hand_state = (zone == BODY_ZONE_L_ARM) ? "[marking.icon_state]_[BODY_ZONE_PRECISE_L_HAND]" : (zone == BODY_ZONE_R_ARM ? "[marking.icon_state]_[BODY_ZONE_PRECISE_R_HAND]" : null)
	if(hand_state && marking.icon_states[hand_state])
		. += hand_state
