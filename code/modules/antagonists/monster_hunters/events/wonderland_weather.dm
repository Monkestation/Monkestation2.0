/datum/weather/particle/wonderland
	name = "wonderland meadow"
	desc = "Petals fall from a sky that is not there."

	particle_type = /particles/weather/wonderland
	min_severity = 30
	optimal_severity = 50
	max_severity = 70

	telegraph_duration = 0
	telegraph_message = null
	telegraph_overlay = "light_snow"

	weather_message = null
	weather_overlay = "light_snow"
	weather_color = "#ff9eb5"

	end_message = null
	end_overlay = "light_snow"

	// the petals replace the tiled snow when particles are on
	overlay_planes = list(WEATHER_PLANE)

	area_type = /area
	protected_areas = list(/area/space)
	target_trait = ZTRAIT_STATION

	weather_flags = (WEATHER_INDOORS | WEATHER_ENDLESS)
	/// Timer id of the music loop.
	var/music_timer
	/// Areas we gave a base lighting tint, so we can take it back off.
	var/list/area/tinted_areas = list()

/// Slow pink petals drifting side to side, never a storm
/particles/weather/wonderland
	icon = 'icons/effects/particle.dmi'
	icon_state = "petals1"
	color = "#ff9eb5"
	position = generator(GEN_BOX, list(-510, -256, 0), list(400, 512, 0))
	gravity = list(0, -1.5, 0)
	drift = generator(GEN_CIRCLE, 0, 0.6)
	friction = 0.2
	spin = generator(GEN_NUM, -4, 4, NORMAL_RAND)
	min_spawn = 5
	max_spawn = 40
	wind_strength = 1

/datum/weather/particle/wonderland/start()
	. = ..()
	music_timer = addtimer(CALLBACK(src, PROC_REF(play_music)), SSsounds.get_sound_length('sound/ambience/wonderland.ogg'), TIMER_LOOP | TIMER_STOPPABLE)
	play_music()
	tint_areas()

/datum/weather/particle/wonderland/end()
	deltimer(music_timer)
	music_timer = null
	for(var/area/tinted as anything in tinted_areas)
		tinted.set_base_lighting(new_alpha = 0)
	tinted_areas.Cut()
	return ..()

/// ambient_buzz would go quiet in any room with a dead APC, and never plays for ghosts
/datum/weather/particle/wonderland/proc/play_music()
	for(var/mob/listener as anything in GLOB.player_list)
		var/turf/listener_turf = get_turf(listener)
		if(!listener_turf || !is_station_level(listener_turf.z))
			continue
		listener.playsound_local(null,
			'sound/ambience/wonderland.ogg',
			vol = 15,
			channel = CHANNEL_WEATHER,
			pressure_affected = FALSE,
			mixer_channel = CHANNEL_WEATHER
		)

/// Rooms that already set their own base lighting (space, solars) are left alone, we could not put them back
/datum/weather/particle/wonderland/proc/tint_areas()
	for(var/area/tinted as anything in impacted_areas)
		if(tinted.base_lighting_alpha)
			continue
		tinted.set_base_lighting(weather_color, 35)
		tinted_areas += tinted
		CHECK_TICK
