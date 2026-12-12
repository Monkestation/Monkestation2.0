/obj/effect/forcefield/syndicate_base
	name = "syndicate security field"
	desc = "A Syndicate security barrier. It stays up until the outpost's crew wakes up."
	icon_state = "shield-red"
	initial_duration = 0
	explosion_block = 50
	var/added_nojaunt = FALSE

/obj/effect/forcefield/syndicate_base/Initialize(mapload)
	AddElement(/datum/element/blocks_explosives)
	. = ..()
	ADD_TRAIT(src, TRAIT_CHASM_STOPPER, INNATE_TRAIT)
	apply_nojaunt(loc)
	RegisterSignal(loc, COMSIG_TURF_CHANGE, PROC_REF(on_turf_change))
	update_appearance(UPDATE_OVERLAYS)

/obj/effect/forcefield/syndicate_base/Destroy()
	var/turf/field_turf = loc
	if(added_nojaunt && isturf(field_turf))
		field_turf.turf_flags &= ~NOJAUNT
	return ..()

/obj/effect/forcefield/syndicate_base/proc/apply_nojaunt(turf/field_turf)
	if(field_turf.turf_flags & NOJAUNT)
		return
	field_turf.turf_flags |= NOJAUNT
	added_nojaunt = TRUE

/obj/effect/forcefield/syndicate_base/proc/on_turf_change(datum/source, path, new_baseturfs, flags, list/post_change_callbacks)
	SIGNAL_HANDLER
	added_nojaunt = FALSE
	post_change_callbacks += CALLBACK(src, PROC_REF(apply_nojaunt))

/obj/effect/forcefield/syndicate_base/update_overlays()
	. = ..()
	. += emissive_appearance(icon, icon_state, src, alpha = src.alpha)

/obj/effect/forcefield/syndicate_base/lavaland
	icon_state = "shield-old"

/obj/effect/forcefield/syndicate_base/hotel
	icon_state = "shield-old"
	name = "hotel security field"
	desc = "A Twin-Nexus security barrier. It stays up until the hotel staff clock in."

/obj/effect/mapping_helpers/syndicate_base_shield
	name = "syndicate base shield"
	icon = 'icons/effects/effects.dmi'
	icon_state = "shield-red"
	invisibility = INVISIBILITY_ABSTRACT
	late = TRUE
	var/list/protected_areas
	var/field_type = /obj/effect/forcefield/syndicate_base
	var/field_on_perimeter = FALSE
	var/list/field_turfs = list()
	var/list/sealed_areas = list()

/obj/effect/mapping_helpers/syndicate_base_shield/lavaland
	icon_state = "shield-old"
	field_type = /obj/effect/forcefield/syndicate_base/lavaland

/obj/effect/mapping_helpers/syndicate_base_shield/hotel
	icon_state = "shield-old"
	field_type = /obj/effect/forcefield/syndicate_base/hotel
	field_on_perimeter = TRUE

/obj/effect/mapping_helpers/syndicate_base_shield/LateInitialize(mapload_arg)
	var/list/base_turfs = list()
	for(var/area_type in protected_areas)
		for(var/turf/base_turf as anything in get_area_turfs(area_type, z, TRUE))
			base_turfs[base_turf] = TRUE

	var/spawner_count = 0
	for(var/turf/base_turf as anything in base_turfs)
		for(var/obj/effect/mob_spawn/ghost_role/spawner in base_turf)
			RegisterSignal(spawner, COMSIG_GHOSTROLE_SPAWNED, PROC_REF(lower_shield))
			spawner_count++
		for(var/turf/edge_turf as anything in RANGE_TURFS(1, base_turf))
			if(base_turfs[edge_turf])
				continue
			var/turf/field_turf = field_on_perimeter ? base_turf : edge_turf
			if(field_turfs[field_turf])
				continue
			field_turfs[field_turf] = TRUE
			new field_type(field_turf)
		var/area/base_area = get_area(base_turf)
		if(!(base_area.area_flags & NOTELEPORT))
			base_area.area_flags |= NOTELEPORT
			sealed_areas += base_area

	if(!spawner_count)
		log_mapping("[src] at [AREACOORD(src)] found no ghost role spawners, its shield will never come down.")

/obj/effect/mapping_helpers/syndicate_base_shield/proc/lower_shield(datum/source, mob/living/spawned)
	SIGNAL_HANDLER
	if(!spawned)
		return
	qdel(src)

/obj/effect/mapping_helpers/syndicate_base_shield/Destroy()
	for(var/area/sealed_area as anything in sealed_areas)
		sealed_area.area_flags &= ~NOTELEPORT
	for(var/turf/field_turf as anything in field_turfs)
		qdel(locate(field_type) in field_turf)
	sealed_areas.Cut()
	field_turfs.Cut()
	return ..()
