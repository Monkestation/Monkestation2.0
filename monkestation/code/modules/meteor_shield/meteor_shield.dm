GLOBAL_VAR_INIT(total_meteors_zapped, 0)

/obj/machinery/satellite/meteor_shield
	name = "meteor defense satellite"
	icon = 'icons/obj/machines/satellite.dmi'
	icon_state = "meteor_sat"
	base_icon_state = null
	mode = "HK-MPS"
	kill_range = 16
	/// Whether the meteor sat checks for line of sight to determine if it can intercept a meteor.
	var/check_sight = TRUE
	/// The proximity monitor used to detect meteors entering the shield's range.
	var/datum/proximity_monitor/advanced/meteor_shield/monitor
	/// A counter for how many meteors this specific satellite has zapped.
	var/meteors_zapped = 0
	/// An alist of "proxy" objects used for multi-z coverage: [z] = proxy.
	var/alist/proxies = alist()

/obj/machinery/satellite/meteor_shield/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/repackable, /obj/item/flatpacked_machine/generic, 2 SECONDS, TRUE, TRUE)

	RegisterSignal(src, COMSIG_MOVABLE_SPACEMOVE, PROC_REF(on_space_move)) // so these don't drift off into space when you're trying to position them
	setup_proximity()
	register_context()

/obj/machinery/satellite/meteor_shield/Destroy()
	QDEL_NULL(monitor)
	QDEL_LIST_ASSOC_VAL(proxies)
	return ..()

/obj/machinery/satellite/meteor_shield/examine(mob/user)
	. = ..()
	. += span_notice("<b>Right-click</b> the satellite with a multitool to toggle a preview of its coverage.")
	. += span_info("It has stopped <b>[meteors_zapped]</b> meteors so far.")
	. += span_info("Overall, all meteor defense satellites have stopped a combined <b>[GLOB.total_meteors_zapped]</b> meteors this shift.")

/obj/machinery/satellite/meteor_shield/update_overlays()
	. = ..()
	if(active)
		if(obj_flags & EMAGGED)
			. += "meteor_sat_hacked"
			. += emissive_appearance(icon, "meteor_sat_hacked_e", src)
		else
			. += "meteor_sat_active"
			. += emissive_appearance(icon, "meteor_sat_active_e", src)

/obj/machinery/satellite/meteor_shield/proc/on_space_move(datum/source)
	SIGNAL_HANDLER
	return COMSIG_MOVABLE_STOP_SPACEMOVE

/obj/machinery/satellite/meteor_shield/vv_edit_var(vname, vval)
	. = ..()
	if(!.)
		return
	switch(vname)
		if(NAMEOF(src, kill_range))
			monitor?.set_range(kill_range)
			for(var/proxy_z, proxy in proxies)
				var/obj/effect/abstract/meteor_shield_proxy/proxy_object = proxy
				proxy_object.monitor?.set_range(kill_range)
		if(NAMEOF(src, active))
			set_anchored(active)
			setup_proximity()

/obj/machinery/satellite/meteor_shield/add_context(atom/source, list/context, obj/item/held_item, mob/user)
	context[SCREENTIP_CONTEXT_LMB] = active ? "Deactivate" : "Activate"
	if(held_item?.tool_behaviour == TOOL_MULTITOOL)
		context[SCREENTIP_CONTEXT_RMB] = "Toggle coverage preview"
	return CONTEXTUAL_SCREENTIP_SET

/obj/machinery/satellite/meteor_shield/toggle(mob/user)
	. = ..()
	if(. && user)
		user.log_message("[active ? "" : "de"]activated [src] at [AREACOORD(src)]", LOG_GAME)
	setup_proximity()

/obj/machinery/satellite/meteor_shield/multitool_act_secondary(mob/living/user, obj/item/tool)
	toggle_meteor_sat_preview_for(user, src)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/satellite/meteor_shield/emag_act(mob/user, obj/item/card/emag/emag_card)
	. = ..()
	if(!.)
		return
	user?.log_message("emagged [src] at [AREACOORD(src)]", LOG_GAME)
	setup_proximity()
	update_appearance()

/obj/machinery/satellite/meteor_shield/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	. = ..()
	setup_proximity()

/obj/machinery/satellite/meteor_shield/proc/setup_proximity()
	if(QDELETED(src))
		return
	if((obj_flags & EMAGGED) || !active)
		QDEL_NULL(monitor)
		QDEL_LIST_ASSOC_VAL(proxies)
		return
	if(QDELETED(monitor))
		monitor = new(src, kill_range)
	setup_proxies()

/obj/machinery/satellite/meteor_shield/proc/setup_proxies()
	var/turf/our_loc = get_turf(src)
	if(!our_loc)
		return
	for(var/stacked_z in SSmapping.get_connected_levels(our_loc))
		if(stacked_z == our_loc.z || !QDELETED(proxies[stacked_z]))
			continue
		var/turf/target_loc = locate(our_loc.x, our_loc.y, stacked_z)
		if(!target_loc)
			continue
		proxies[stacked_z] = new /obj/effect/abstract/meteor_shield_proxy(target_loc, src)

/// Returns every turf covered by this satellite on target_z (or all covered z-levels if target_z is null).
/obj/machinery/satellite/meteor_shield/proc/get_covered_turfs(target_z)
	. = list()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return
	if(isnull(target_z) || target_z == our_turf.z)
		var/list/nearby_turfs = RANGE_TURFS(kill_range, our_turf)
		for(var/idx = 1 to length(nearby_turfs))
			var/turf/turf = nearby_turfs[idx]
			if(check_los(our_turf, turf))
				. += turf
	if(target_z == our_turf.z)
		return
	for(var/proxy_z, proxy_val in proxies)
		if(!isnull(target_z) && proxy_z != target_z)
			continue
		var/obj/effect/abstract/meteor_shield_proxy/proxy = proxy_val
		var/turf/proxy_turf = get_turf(proxy)
		if(!proxy_turf)
			continue
		var/list/nearby_turfs = RANGE_TURFS(kill_range, proxy_turf)
		for(var/idx = 1 to length(nearby_turfs))
			var/turf/turf = nearby_turfs[idx]
			if(check_los(proxy_turf, turf))
				. += turf

/obj/machinery/satellite/meteor_shield/piercing
	check_sight = FALSE

/obj/machinery/satellite/meteor_shield/proc/change_meteor_chance(mod = 1)
	var/static/list/meteor_event_typecache
	if(!meteor_event_typecache)
		meteor_event_typecache = typecacheof(list(
			/datum/round_event_control/meteor_wave,
			/datum/round_event_control/sandstorm,
			/datum/round_event_control/space_dust,
			/datum/round_event_control/stray_meteor
		))
	var/list/all_events = SSevents.control
	for(var/datum/round_event_control/event as anything in all_events)
		if(is_type_in_typecache(event, meteor_event_typecache))
			event.weight *= mod
			event.calculated_weight = null
