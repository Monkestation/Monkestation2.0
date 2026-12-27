/obj/item/implant/tacmap
	name = "tactical map implant"
	desc = "provides you with a map"
	actions_types = list(/datum/action/minimap)
	/// Icon state of the blip the wearer shows as on the minimap
	var/wearer_icon_state = null
	/// Optional z-trait that resolves to the first z-level and locks the minimap there.
	var/minimap_fixed_z_trait
	/// Whether this implant allows drawing/labeling on the personal minimap HUD.
	var/can_draw_on_personal_minimap = FALSE
	/// Optional blip tags this implant can display on the personal minimap HUD.
	var/list/minimap_blip_tags = list()
	/// Signals on the wearer that make us refresh their minimap blip
	var/static/list/minimap_refresh_signals = list(
		COMSIG_MOB_STATCHANGE,
		COMSIG_LIVING_REVIVE,
		COMSIG_MOB_GHOSTIZED,
	)

/obj/item/implant/tacmap/implant(mob/living/target, mob/user, silent, force)
	. = ..()
	if(.)
		configure_minimap_action()
		RegisterSignals(target, minimap_refresh_signals, PROC_REF(refresh_minimap_icon))
		addtimer(CALLBACK(src, PROC_REF(update_minimap_icon), target), 0.1 SECONDS) // Mobs are spawned inside nullspace sometimes so this avoids that hijinks.

/obj/item/implant/tacmap/removed(mob/living/source, silent, special)
	UnregisterSignal(source, minimap_refresh_signals)
	remove_minimap(source)
	return ..()

///Remove all action of type minimap from the wearer, and make him disappear from the minimap
/obj/item/implant/tacmap/proc/remove_minimap(mob/user)
	remove_minimap_blip(MINIMAP_NUKEOP_BLIP, user)
	on_minimap_removed(user)

/// Called after a minimap blip is removed.
/obj/item/implant/tacmap/proc/on_minimap_removed(mob/user)
	return

/// Signal handler that refreshes the blip of whoever has this implant
/obj/item/implant/tacmap/proc/refresh_minimap_icon()
	SIGNAL_HANDLER
	if(imp_in)
		update_minimap_icon(imp_in)

/// Returns the first z-level with minimap_fixed_z_trait, or null if we are not locked to one
/obj/item/implant/tacmap/proc/resolve_fixed_minimap_z_level()
	if(!isnull(minimap_fixed_z_trait))
		var/list/trait_levels = SSmapping.levels_by_trait(minimap_fixed_z_trait)
		if(length(trait_levels))
			return trait_levels[1]
	return null

/// Passes the fixed z-level and drawing permissions of this implant to its minimap action
/obj/item/implant/tacmap/proc/configure_minimap_action()
	var/datum/action/minimap/minimap_action = locate(/datum/action/minimap) in actions
	if(isnull(minimap_action))
		return
	minimap_action.fixed_z_level = resolve_fixed_minimap_z_level()
	minimap_action.can_draw = can_draw_on_personal_minimap
	minimap_action.minimap_blip_tags = minimap_blip_tags.Copy()

/// Returns the blip icon state the wearer should show as on the minimap
/obj/item/implant/tacmap/proc/get_minimap_icon_state(mob/living/wearer)
	return wearer_icon_state

///Updates the wearer's minimap icon
/obj/item/implant/tacmap/proc/update_minimap_icon(mob/wearer)
	SIGNAL_HANDLER
	remove_minimap_blip(MINIMAP_NUKEOP_BLIP, wearer)
	add_minimap_blip(wearer, MINIMAP_NUKEOP_BLIP, get_minimap_icon_state(wearer))
	on_minimap_updated(wearer)

/// Called after a minimap blip is updated.
/obj/item/implant/tacmap/proc/on_minimap_updated(mob/wearer)
	return

/obj/item/implant/tacmap/nuclear // Nukie subtype, map shows you nuke disk, operatives, cayenne and the nuke
	actions_types = list(/datum/action/minimap/nuclear)
	wearer_icon_state = "syndicate"

/obj/item/implant/tacmap/nuclear/implant(mob/living/target, mob/user, silent, force)
	. = ..()
	if(.)
		RegisterSignal(target, COMSIG_MINIMAP_ACTION_TRIGGER, PROC_REF(deny_nukie_base_open))

/obj/item/implant/tacmap/nuclear/get_minimap_icon_state(mob/living/wearer)
	if(wearer.stat != DEAD && istype(wearer, /mob/living/basic/carp/pet/cayenne))
		return "cayenne"
	. = ..()

/obj/item/implant/tacmap/nuclear/removed(mob/living/source, silent, special)
	UnregisterSignal(source, COMSIG_MINIMAP_ACTION_TRIGGER)
	return ..()

/// Stops the implant minimap from opening inside the syndicate base, the holotable is used there instead
/obj/item/implant/tacmap/nuclear/proc/deny_nukie_base_open(mob/living/user)
	var/turf/user_turf = get_turf(user)
	if(user_turf.onSyndieBase())
		user.balloon_alert(user, "can't use implant in the base, go to the holotable!")
		return COMSIG_MINIMAP_ACTION_TRIGGER_CANCEL

/obj/item/implant/tacmap/nuclear/cayenne // subtype used for cayenne and syndie sentience potions in general
	wearer_icon_state = "cayenne"

/obj/item/implant/tacmap/nuclear/leader // Leader subtype lets him draw on the map
	actions_types = list(/datum/action/minimap/nuclear)
	can_draw_on_personal_minimap = TRUE
	wearer_icon_state = "syndicate_leader"

/obj/item/implant/tacmap/nuclear/leader/implant(mob/living/target, mob/user, silent, force)
	. = ..()
	if(.)
		ADD_TRAIT(target, TRAIT_MINIMAP_TABLE_DRAW, REF(src))

/obj/item/implant/tacmap/nuclear/leader/removed(mob/living/source, silent, special)
	REMOVE_TRAIT(source, TRAIT_MINIMAP_TABLE_DRAW, REF(src))
	return ..()

// Subtype that just lets them open it off-base.
/obj/item/implant/tacmap/nuclear/offbase
	minimap_fixed_z_trait = ZTRAIT_STATION
	can_draw_on_personal_minimap = TRUE

/obj/item/implant/tacmap/nuclear/offbase/deny_nukie_base_open(mob/living/user)
	return

/// Shows only heads of staff. Usable anywhere, locked to the station z.
/obj/item/implant/tacmap/heads_of_staff
	name = "heads of staff tactical map implant"
	desc = "A tactical map implant that tracks heads of staff."
	minimap_fixed_z_trait = ZTRAIT_STATION
	can_draw_on_personal_minimap = TRUE //let them coordinate!
	wearer_icon_state = "syndicate"
	minimap_blip_tags = list(MINIMAP_NUKEOP_BLIP, MINIMAP_HEAD_OF_STAFF_BLIP)

/obj/item/implant/tacmap/heads_of_staff/on_minimap_removed(mob/user)
	sync_head_of_staff_blips()

/obj/item/implant/tacmap/heads_of_staff/on_minimap_updated(mob/wearer)
	sync_head_of_staff_blips()

/obj/item/implant/tacmap/heads_of_staff/implant(mob/living/target, mob/user, silent, force)
	. = ..()
	if(.)
		sync_head_of_staff_blips()

/obj/item/implant/tacmap/heads_of_staff/removed(mob/living/source, silent, special)
	. = ..()

/obj/item/implant/tacmap/heads_of_staff/proc/sync_head_of_staff_blips()
	var/list/current_blips = GLOB.minimap_blip_tags[MINIMAP_HEAD_OF_STAFF_BLIP]
	if(length(current_blips))
		for(var/atom/movable/screen/minimap_element/blip/blip as anything in current_blips.Copy())
			remove_minimap_blip(MINIMAP_HEAD_OF_STAFF_BLIP, blip.track_target)

	var/has_heads_of_staff_implant = FALSE
	for(var/obj/item/implant/tacmap/heads_of_staff/implant as anything in GLOB.tracked_implants)
		if(implant.imp_in)
			has_heads_of_staff_implant = TRUE
			break
	if(!has_heads_of_staff_implant)
		return

	var/static/list/head_of_staff_jobs = list(
		JOB_CAPTAIN,
		JOB_CHIEF_MEDICAL_OFFICER,
		JOB_CHIEF_ENGINEER,
		JOB_RESEARCH_DIRECTOR,
		JOB_HEAD_OF_SECURITY,
		JOB_QUARTERMASTER,
		JOB_HEAD_OF_PERSONNEL,
		JOB_BLUESHIELD,
		JOB_NANOTRASEN_REPRESENTATIVE,
	)

	for(var/datum/mind/head as anything in get_crewmember_minds())
		if(isnull(head.assigned_role) || !(head.assigned_role.title in head_of_staff_jobs))
			continue
		var/mob/living/head_mob = head.current
		if(isnull(head_mob) || head_mob.stat == DEAD)
			continue
		var/icon_state = get_head_of_staff_minimap_icon_state(head.assigned_role.title)
		var/datum/universal_icon/job_icon
		if(icon_state != SECHUD_UNKNOWN)
			job_icon = uni_icon('icons/mob/huds/hud.dmi', icon_state)
			job_icon.crop(1, 17, 8, 24)
		add_minimap_blip(
			head_mob,
			MINIMAP_HEAD_OF_STAFF_BLIP,
			icon_state == SECHUD_UNKNOWN ? "locator" : icon_state,
			job_icon?.to_icon(),
		)

/obj/item/implant/tacmap/heads_of_staff/proc/get_head_of_staff_minimap_icon_state(job_title)
	switch(job_title)
		if(JOB_CAPTAIN)
			return SECHUD_CAPTAIN
		if(JOB_CHIEF_MEDICAL_OFFICER)
			return SECHUD_CHIEF_MEDICAL_OFFICER
		if(JOB_CHIEF_ENGINEER)
			return SECHUD_CHIEF_ENGINEER
		if(JOB_RESEARCH_DIRECTOR)
			return SECHUD_RESEARCH_DIRECTOR
		if(JOB_HEAD_OF_SECURITY)
			return SECHUD_HEAD_OF_SECURITY
		if(JOB_QUARTERMASTER)
			return SECHUD_QUARTERMASTER
		if(JOB_HEAD_OF_PERSONNEL)
			return SECHUD_HEAD_OF_PERSONNEL
		if(JOB_BLUESHIELD)
			return SECHUD_BLUESHIELD
		if(JOB_NANOTRASEN_REPRESENTATIVE)
			return SECHUD_CENTCOM
	return SECHUD_UNKNOWN

/obj/item/implanter/tacmap/heads_of_staff
	name = "implanter (heads of staff minimap)"
	imp_type = /obj/item/implant/tacmap/heads_of_staff

/obj/item/implantcase/tacmap/heads_of_staff
	name = "implant case - 'Heads of Staff Tactical Map'"
	desc = "A glass case containing an implant with a virtual map of heads of staff."
	imp_type = /obj/item/implant/tacmap/heads_of_staff
/obj/item/implanter/tacmap
	name = "implanter (minimap)"
	imp_type = /obj/item/implant/tacmap

/obj/item/implanter/tacmap/nuclear
	name = "implanter (operative minimap)"
	imp_type = /obj/item/implant/tacmap/nuclear

/obj/item/implantcase/tacmap
	name = "implant case - 'Tactical Map'"
	desc = "A glass case containing an implant with a virtual map."
	imp_type = /obj/item/implant/tacmap
