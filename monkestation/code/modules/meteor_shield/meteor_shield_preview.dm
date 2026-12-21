#define HUD_METEOR_SHIELD_PREVIEW "meteor_shield_preview"
#define TURF_NEWLY_COVERED (1 << 0)
#define TURF_ALREADY_COVERED (1 << 1)
#define TURF_OBSCURED (1 << 2)
#define TURF_SOLID (1 << 3)
#define TURF_OTHER_SAT (1 << 4)
#define PREVIEW_SCALE 3

/atom/movable/screen/meteor_sat_turf_preview
	icon_state = ""
	layer = MINIMAP_IMAGE_LAYER
	screen_loc = "CENTER-1.5,CENTER-1.5"
	alpha = 196
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/datum/weakref/source_weakref
	var/turf/center
	var/view_range
	var/check_sight = TRUE
	var/alist/turf_coverage = alist()

/atom/movable/screen/meteor_sat_turf_preview/Initialize(mapload, datum/hud/hud_owner, atom/source, view_range)
	. = ..()
	if(!isatom(source) || QDELING(source))
		CRASH("Tried to create [type] with an invalid source!")
		return INITIALIZE_HINT_QDEL
	center = get_turf(source)
	if(!center)
		return INITIALIZE_HINT_QDEL
	source_weakref = WEAKREF(source)
	if(istype(source, /obj/machinery/satellite/meteor_shield))
		var/obj/machinery/satellite/meteor_shield/sat = source
		src.view_range = isnum(view_range) ? view_range : sat.kill_range
		check_sight = sat.check_sight
		var/mob/our_mob = get_mob()
		if(our_mob)
			RegisterSignal(our_mob, COMSIG_MOVABLE_MOVED, PROC_REF(on_viewer_or_source_moved))
		RegisterSignal(sat, COMSIG_MOVABLE_MOVED, PROC_REF(on_viewer_or_source_moved))
	else
		src.view_range = isnum(view_range) ? view_range : /obj/machinery/satellite/meteor_shield::kill_range
	RegisterSignal(source, COMSIG_QDELETING, PROC_REF(on_source_qdeleting))
	get_preview_turfs()
	generate_appearance()
	addtimer(CALLBACK(src, PROC_REF(safety_close)), 5 MINUTES, TIMER_DELETE_ME)

/atom/movable/screen/meteor_sat_turf_preview/Destroy(force)
	source_weakref = null
	center = null
	turf_coverage.Cut()
	return ..()

/atom/movable/screen/meteor_sat_turf_preview/proc/on_source_qdeleting(datum/source)
	SIGNAL_HANDLER
	hud?.remove_screen_object(src, update = TRUE)

/atom/movable/screen/meteor_sat_turf_preview/proc/on_viewer_or_source_moved(datum/source)
	SIGNAL_HANDLER
	var/mob/our_mob = get_mob()
	var/atom/preview_source = source_weakref?.resolve()
	if(!our_mob || !preview_source || !our_mob.Adjacent(preview_source))
		if(our_mob)
			our_mob.balloon_alert(our_mob, "closed coverage preview")
		hud?.remove_screen_object(src, update = TRUE)

/atom/movable/screen/meteor_sat_turf_preview/proc/safety_close()
	if(QDELETED(src))
		return
	var/mob/our_mob = get_mob()
	if(our_mob)
		our_mob.balloon_alert(our_mob, "automatically closed coverage preview")
	hud?.remove_screen_object(src, update = TRUE)

/atom/movable/screen/meteor_sat_turf_preview/proc/get_preview_turfs()
	turf_coverage.Cut()

	var/scaled_view_range = round(max(/obj/machinery/satellite/meteor_shield::kill_range, view_range) * 1.5, 1)
	for(var/obj/machinery/satellite/meteor_shield/sat as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/satellite/meteor_shield))
		if(!sat.active || (sat.obj_flags & EMAGGED) || IS_WEAKREF_OF(sat, source_weakref))
			continue
		var/turf/sat_turf = get_turf(sat)
		if(!sat_turf)
			continue
		if(sat_turf.z != center.z)
			var/obj/effect/abstract/meteor_shield_proxy/proxy = sat.proxies[center.z]
			if(!proxy)
				continue
			sat_turf = get_turf(proxy)
			if(!sat_turf)
				continue
		if(get_dist(center, sat_turf) > max(round(sat.kill_range * 1.5, 1), scaled_view_range))
			continue
		for(var/turf/turf as anything in sat.get_covered_turfs(sat_turf.z))
			turf_coverage[turf] = TURF_ALREADY_COVERED
		turf_coverage[sat_turf] = TURF_OTHER_SAT

	var/min_x = center.x - view_range
	var/min_y = center.y - view_range
	var/max_x = center.x + view_range
	var/max_y = center.y + view_range
	for(var/turf/turf as anything in RANGE_TURFS(scaled_view_range, center))
		if(meteor_shield_turf_blocks_los(turf))
			turf_coverage[turf] = TURF_SOLID
			continue
		if(check_sight && !has_meteor_shield_los(center, turf))
			turf_coverage[turf] |= TURF_OBSCURED
		else if(ISINRANGE(turf.x, min_x, max_x) && ISINRANGE(turf.y, min_y, max_y))
			turf_coverage[turf] |= TURF_NEWLY_COVERED

/atom/movable/screen/meteor_sat_turf_preview/proc/generate_appearance()
	var/icon/new_icon = icon('icons/ui_icons/minimap/minimap.dmi')

	var/min_x = world.maxx
	var/min_y = world.maxy
	var/max_x = 1
	var/max_y = 1

	for(var/turf/turf as anything, turf_flags in turf_coverage)
		var/color
		if(turf == center)
			color = "#F2B33D"
		else if(turf_flags & TURF_OTHER_SAT)
			color = "#8A6A2A"
		else if(turf_flags & TURF_SOLID)
			color = "#37475A"
		else if(turf_flags & TURF_OBSCURED)
			color = (turf_flags & TURF_ALREADY_COVERED) ? "#5D313C" : "#5E2F39"
		else if(turf_flags & TURF_NEWLY_COVERED)
			color = (turf_flags & TURF_ALREADY_COVERED) ? "#3FA9DE" : "#5CE08A"
		else if(turf_flags & TURF_ALREADY_COVERED)
			color = "#10212D"
		if(isnull(color))
			continue
		new_icon.DrawBox(color, turf.x, turf.y)
		min_x = min(min_x, turf.x)
		min_y = min(min_y, turf.y)
		max_x = max(max_x, turf.x)
		max_y = max(max_y, turf.y)

	// keep the crop symmetric around center so scaling stays centered on the source tile
	var/x_radius = max(center.x - min_x, max_x - center.x)
	var/y_radius = max(center.y - min_y, max_y - center.y)
	min_x = center.x - x_radius
	min_y = center.y - y_radius
	max_x = center.x + x_radius + 1
	max_y = center.y + y_radius + 1
	new_icon.Crop(min_x, min_y, max_x, max_y)

	var/final_w = new_icon.Width() * PREVIEW_SCALE
	var/final_h = new_icon.Height() * PREVIEW_SCALE
	new_icon.Scale(final_w, final_h)

	new_icon.DrawBox("#F2B33D", 1, 1, final_w, 1) // bottom
	new_icon.DrawBox("#F2B33D", 1, final_h, final_w, final_h) // top
	new_icon.DrawBox("#F2B33D", 1, 1, 1, final_h) // left
	new_icon.DrawBox("#F2B33D", final_w, 1, final_w, final_h) // right

	icon = new_icon

	var/screen_x_offset = round((ICON_SIZE_X - PREVIEW_SCALE) / 2) - (center.x - min_x) * PREVIEW_SCALE
	var/screen_y_offset = round((ICON_SIZE_Y - PREVIEW_SCALE) / 2) - (center.y - min_y) * PREVIEW_SCALE
	screen_loc = "CENTER:[screen_x_offset],CENTER:[screen_y_offset]"

/proc/open_meteor_sat_preview_for(mob/user, atom/source)
	if(QDELETED(source))
		return FALSE
	var/datum/hud/user_hud = user.hud_used
	if(!user_hud)
		return FALSE
	var/atom/movable/screen/meteor_sat_turf_preview/preview = user_hud.screen_objects[HUD_METEOR_SHIELD_PREVIEW]
	if(preview)
		if(IS_WEAKREF_OF(source, preview.source_weakref))
			return FALSE
		user_hud.remove_screen_object(preview, update = FALSE)
	var/atom/movable/screen/meteor_sat_turf_preview/new_preview = new(null, user_hud, source)
	if(QDELETED(new_preview))
		return FALSE
	user_hud.add_screen_object(new_preview, HUD_METEOR_SHIELD_PREVIEW, HUD_GROUP_STATIC, update_screen = TRUE)
	user.balloon_alert(user, "opened coverage preview")
	return TRUE

/// Closes the meteor sat preview for user. If source is null, closes any open preview regardless of source.
/proc/close_meteor_sat_preview_for(mob/user, atom/source = null)
	var/datum/hud/user_hud = user.hud_used
	var/atom/movable/screen/meteor_sat_turf_preview/preview = user_hud?.screen_objects[HUD_METEOR_SHIELD_PREVIEW]
	if(!preview)
		return FALSE
	if(isnull(source) || IS_WEAKREF_OF(source, preview.source_weakref))
		user_hud.remove_screen_object(preview)
		user.balloon_alert(user, "closed coverage preview")
		return TRUE
	return FALSE

/// Toggles the meteor sat preview for user. Returns TRUE if opened, FALSE if closed or unchanged.
/proc/toggle_meteor_sat_preview_for(mob/user, atom/source)
	if(QDELETED(source))
		return FALSE
	var/datum/hud/user_hud = user.hud_used
	if(!user_hud)
		return FALSE
	var/atom/movable/screen/meteor_sat_turf_preview/preview = user_hud.screen_objects[HUD_METEOR_SHIELD_PREVIEW]
	if(preview && IS_WEAKREF_OF(source, preview.source_weakref))
		close_meteor_sat_preview_for(user, source)
		return FALSE
	return open_meteor_sat_preview_for(user, source)

#undef PREVIEW_SCALE
#undef TURF_OTHER_SAT
#undef TURF_SOLID
#undef TURF_OBSCURED
#undef TURF_ALREADY_COVERED
#undef TURF_NEWLY_COVERED
#undef HUD_METEOR_SHIELD_PREVIEW
