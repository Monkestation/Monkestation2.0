/// Used for all kinds of weather, ex. lavaland ash storms.
SUBSYSTEM_DEF(weather)
	name = "Weather"
	flags = SS_BACKGROUND
	wait = 1 SECONDS
	runlevels = RUNLEVEL_GAME
	dependencies = list(
		/datum/controller/subsystem/mapping,
	)
	var/list/processing = list()
	/// Z levels on which weather can occur -> weather that can occur -> probability of said weather occuring
	var/list/eligible_zlevels = list()
	/// Used by barometers to know when the next storm is coming
	var/list/next_hit_by_zlevel = list()
	/// Mobs left to run every mob weather on this fire
	var/list/currentrun
	/// Weathers left to run their turf and thunder strikes on this fire
	var/list/turf_currentrun
	/// Alist of particle holder to display in the form z_level -> alist(plane -> holder)
	var/alist/z_particles = alist()

/datum/controller/subsystem/weather/fire(resumed = FALSE)
	if(!resumed)
		for(var/datum/weather/particle/particle_event in processing)
			particle_event.process_particles()

	var/list/mob_weather = list()
	for(var/datum/weather/weather_event as anything in processing)
		if(weather_event.stage == MAIN_STAGE && (weather_event.weather_flags & WEATHER_MOBS))
			mob_weather += weather_event

	if(!resumed)
		currentrun = length(mob_weather) ? GLOB.mob_living_list.Copy() : list()
		turf_currentrun = list()
		for(var/datum/weather/weather_event as anything in processing)
			if(weather_event.stage != MAIN_STAGE || !(weather_event.weather_flags & (WEATHER_TURFS|WEATHER_THUNDER)))
				continue
			weather_event.turf_iteration = (weather_event.weather_flags & WEATHER_TURFS) ? ROUND_PROB(weather_event.weather_turfs_per_tick) : 0
			weather_event.thunder_iteration = (weather_event.weather_flags & WEATHER_THUNDER) ? ROUND_PROB(weather_event.thunder_turfs_per_tick) : 0
			turf_currentrun += weather_event

	var/list/current_run = currentrun
	while(length(current_run))
		var/mob/living/target = current_run[length(current_run)]
		current_run.len--
		if(QDELETED(target))
			continue
		for(var/datum/weather/weather_event as anything in mob_weather)
			if(weather_event.can_weather_act_mob(target))
				weather_event.weather_act_mob(target)
		if(MC_TICK_CHECK)
			return

	var/list/turf_run = turf_currentrun
	while(length(turf_run))
		var/datum/weather/weather_event = turf_run[length(turf_run)]
		if(weather_event.stage != MAIN_STAGE)
			turf_run.len--
			continue
		while(weather_event.turf_iteration)
			weather_event.turf_iteration--
			var/turf/selected_turf = weather_event.pick_turf()
			if(selected_turf && weather_event.can_weather_act_turf(selected_turf))
				weather_event.weather_act_turf(selected_turf)
			if(MC_TICK_CHECK)
				return
		while(weather_event.thunder_iteration)
			weather_event.thunder_iteration--
			var/turf/selected_turf = weather_event.pick_turf()
			if(selected_turf && weather_event.can_weather_act_turf(selected_turf))
				weather_event.thunder_act_turf(selected_turf)
			if(MC_TICK_CHECK)
				return
		turf_run.len--

	// start random weather on relevant levels
	for(var/z in eligible_zlevels)
		var/possible_weather = eligible_zlevels[z]
		var/datum/weather/weather_event = pick_weight(possible_weather)
		run_weather(weather_event, list(text2num(z)))
		eligible_zlevels -= z
		var/randTime = rand(5 MINUTES, 10 MINUTES)
		next_hit_by_zlevel["[z]"] = addtimer(CALLBACK(src, PROC_REF(make_eligible), z, possible_weather), randTime + initial(weather_event.weather_duration_upper), TIMER_UNIQUE|TIMER_STOPPABLE)

/datum/controller/subsystem/weather/Initialize()
	generate_holders(1, world.maxz)
	for(var/datum/weather/weather as anything in valid_subtypesof(/datum/weather))
		var/probability = initial(weather.probability)
		var/target_trait = initial(weather.target_trait)

		// any weather with a probability set may occur at random
		if (probability)
			for(var/z in SSmapping.levels_by_trait(target_trait))
				LAZYINITLIST(eligible_zlevels["[z]"])
				eligible_zlevels["[z]"][weather] = probability
	return SS_INIT_SUCCESS

/datum/controller/subsystem/weather/proc/generate_holders(z_min, z_max)
	for(var/i in z_min to z_max)
		z_particles[i] = alist()

/datum/controller/subsystem/weather/proc/add_weather_objects(list/obj/effect/abstract/weather_holder/new_objects, z_level)
	var/alist/holders_by_plane = z_particles[z_level]
	if(isnull(holders_by_plane))
		stack_trace("No particle holder slot found for z level [z_level]")
		return

	for(var/obj/effect/abstract/weather_holder/new_object as anything in new_objects)
		var/obj/effect/abstract/weather_holder/z_level/holder = holders_by_plane[new_object.plane]
		if(isnull(holder))
			holder = new()
			holder.plane = new_object.plane
			holders_by_plane[new_object.plane] = holder
			SEND_SIGNAL(src, COMSIG_WEATHER_NEW_PARTICLE_HOLDER, holder)

		holder.vis_contents += new_object

/datum/controller/subsystem/weather/proc/remove_weather_objects(list/old_objects, z_level)
	var/alist/holders_by_plane = z_particles[z_level]
	if(isnull(holders_by_plane))
		CRASH("No particle holder slot found for z level [z_level]")

	for(var/plane in holders_by_plane)
		var/obj/effect/abstract/weather_holder/z_level/holder = holders_by_plane[plane]
		holder.vis_contents -= old_objects

/datum/controller/subsystem/weather/proc/update_z_level(datum/space_level/level)
	var/z = level.z_value
	for(var/datum/weather/weather as anything in valid_subtypesof(/datum/weather))
		var/probability = initial(weather.probability)
		var/target_trait = initial(weather.target_trait)
		if(probability && level.traits[target_trait])
			LAZYINITLIST(eligible_zlevels["[z]"])
			eligible_zlevels["[z]"][weather] = probability

/datum/controller/subsystem/weather/proc/run_weather(datum/weather/weather_datum_type, z_levels, list/weather_data)
	if (istext(weather_datum_type))
		for (var/datum/weather/weather as anything in valid_subtypesof(/datum/weather))
			if (initial(weather.name) == weather_datum_type)
				weather_datum_type = weather
				break
	if (!ispath(weather_datum_type, /datum/weather))
		CRASH("run_weather called with invalid weather_datum_type: [weather_datum_type || "null"]")

	if (isnull(z_levels))
		z_levels = SSmapping.levels_by_trait(initial(weather_datum_type.target_trait))
	else if (isnum(z_levels))
		z_levels = list(z_levels)
	else if (!islist(z_levels))
		CRASH("run_weather called with invalid z_levels: [z_levels || "null"]")

	var/datum/weather/weather = new weather_datum_type(z_levels, weather_data)
	weather.telegraph(weather_data)
	return weather

/datum/controller/subsystem/weather/proc/make_eligible(z, possible_weather)
	eligible_zlevels[z] = possible_weather
	next_hit_by_zlevel["[z]"] = null

/datum/controller/subsystem/weather/proc/get_weather(z, area/active_area)
	var/datum/weather/A
	for(var/V in processing)
		var/datum/weather/W = V
		if((z in W.impacted_z_levels) && W.area_type == active_area.type)
			A = W
			break
	return A

///Returns an active storm by its type
/datum/controller/subsystem/weather/proc/get_weather_by_type(type)
	return locate(type) in processing
