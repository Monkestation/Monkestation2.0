/obj/machinery/satellite/meteor_shield/proc/meteor_act(obj/effect/meteor/meteor, atom/origin = src)
	if(!active || !istype(meteor) || QDELING(meteor) || (obj_flags & EMAGGED))
		return
	var/turf/origin_turf = get_turf(origin)
	var/turf/meteor_turf = get_turf(meteor)
	if(!origin_turf || !meteor_turf || !check_los(origin_turf, meteor_turf))
		return
	origin_turf.Beam(meteor_turf, icon_state = "sat_beam", time = 0.5 SECONDS)
	if(meteor.shield_defense(src))
		new /obj/effect/temp_visual/explosion(meteor_turf)
		INVOKE_ASYNC(src, PROC_REF(play_zap_sound), meteor_turf)
		SSblackbox.record_feedback("tally", "meteors_zapped", 1, "[meteor.type]")
		meteors_zapped++
		GLOB.total_meteors_zapped++
		// some meteors use spawner effects rather than directly spawning, so compare nearby turfs before and after
		var/nudge_dir
		if(meteor.dest)
			nudge_dir = get_dir(meteor_turf, get_turf(meteor.dest))
		else
			var/turf/center = locate(round(world.maxx * 0.5, 1), round(world.maxy * 0.5, 1), meteor.z)
			nudge_dir = get_dir(meteor_turf, center)
		var/list/nearby = range(1, meteor_turf)
		meteor.make_debris()
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(meteor_debris_drift), nearby, meteor_turf, nudge_dir), 0.5 SECONDS)
		qdel(meteor)

/obj/machinery/satellite/meteor_shield/proc/check_los(turf/source, turf/target) as num
	return !check_sight || has_meteor_shield_los(source, target)

/proc/meteor_shield_turf_blocks_los(turf/segment) as num
	if(segment.opacity)
		return TRUE
	// skip movable checks on open space turfs since doors and similar blockers won't be floating there
	if(!isgroundlessturf(segment))
		for(var/atom/movable/thing in segment)
			if(thing.opacity)
				return TRUE
	return FALSE

/proc/has_meteor_shield_los(turf/source, turf/target) as num
	for(var/turf/segment as anything in get_line(source, target))
		if(meteor_shield_turf_blocks_los(segment))
			return FALSE
	return TRUE

/obj/machinery/satellite/meteor_shield/proc/play_zap_sound(turf/epicenter)
	if(QDELETED(epicenter))
		return
	var/static/near_distance
	if(isnull(near_distance))
		var/list/world_view = getviewsize(world.view)
		near_distance = max(world_view[1], world_view[2])
	SSexplosions.shake_the_room(
		epicenter,
		near_distance,
		far_distance = near_distance * 8,
		quake_factor = 0,
		echo_factor = 0,
		creaking = FALSE,
		near_sound = sound('sound/items/weapons/lasercannonfire.ogg'),
		far_sound = sound('sound/items/weapons/marauder.ogg'),
		pressure_affected = FALSE,
		disable_shaking = TRUE,
		sound_mul = 0.2
	)

/proc/meteor_debris_drift(list/nearby, turf/center, direction)
	nearby ^= range(1, center)
	for(var/atom/movable/debris in nearby)
		if(QDELING(debris) || debris.anchored)
			continue
		debris.newtonian_move(direction, instant = TRUE)
