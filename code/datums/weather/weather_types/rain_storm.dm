/datum/weather/particle/rain_storm
	name = "rain"
	desc = "Heavy thunderstorms rain down below, drenching anyone caught in it."

	particle_type = /particles/weather/rain_storm
	min_severity = 30

	telegraph_message = span_danger("Thunder rumbles far above. You hear droplets drumming against the canopy.")
	telegraph_overlay = "rain_low"
	telegraph_duration = 30 SECONDS

	weather_message = span_userdanger("<i>Rain pours down around you!</i>")
	weather_overlay = "rain_high"

	end_message = span_bolddanger("The downpour gradually slows to a light shower.")
	end_overlay = "rain_low"
	end_duration = 30 SECONDS

	// Don't display overlays when using particle weather
	overlay_planes = list(WEATHER_PLANE)

	weather_duration_lower = 3 MINUTES
	weather_duration_upper = 5 MINUTES

	weather_color = null
	thunder_color = null

	area_type = /area
	target_trait = ZTRAIT_RAINSTORM
	immunity_type = TRAIT_RAINSTORM_IMMUNE
	probability = 90

	weather_flags = (WEATHER_TURFS | WEATHER_MOBS | WEATHER_THUNDER | WEATHER_BAROMETER)
	whitelist_weather_reagents = list(/datum/reagent/water)

/datum/weather/particle/rain_storm/New(z_levels, list/weather_data)
	. = ..()
	if (isnull(weather_reagent) || istype(weather_reagent, /datum/reagent/water) || !weather_color)
		return

	// Non-water rain gets colored into their reagent's color
	for (var/_z_level, holder_list in weather_objects)
		for (var/obj/effect/abstract/weather_holder/holder as anything in holder_list)
			holder.particles.color = weather_color

/datum/weather/particle/rain_storm/get_playlist_ref()
	return GLOB.rain_storm_sounds

/datum/weather/particle/rain_storm/telegraph()
	GLOB.rain_storm_sounds.Cut()
	for(var/area/impacted_area as anything in impacted_areas)
		GLOB.rain_storm_sounds[impacted_area] = /datum/looping_sound/rain/start

	// change the message for if rain is triggered inside the station (no canopy of course)
	for(var/z in impacted_z_levels)
		if(is_station_level(z))
			telegraph_message = span_warning("Thunder rumbles from above. You hear droplets hitting the floor around you.")
			break

	return ..()

/datum/weather/particle/rain_storm/start()
	GLOB.rain_storm_sounds.Cut()
	for(var/area/impacted_area as anything in impacted_areas)
		GLOB.rain_storm_sounds[impacted_area] = /datum/looping_sound/rain/middle
	return ..()

/datum/weather/particle/rain_storm/wind_down()
	GLOB.rain_storm_sounds.Cut()
	for(var/area/impacted_area as anything in impacted_areas)
		GLOB.rain_storm_sounds[impacted_area] = /datum/looping_sound/rain/end
	return ..()

/datum/weather/particle/rain_storm/end()
	GLOB.rain_storm_sounds.Cut()
	return ..()

/particles/weather/rain_storm
	icon = 'icons/effects/particles/generic.dmi'
	icon_state = "drop"
	color = "#ccffff"
	position = generator(GEN_BOX, list(-510, -256, 0), list(400, 512, 0))
	grow = list(-0.01, -0.01)
	gravity = list(0, -10, 0.5)
	drift = generator(GEN_CIRCLE, 0, 1)
	friction = 0.3
	min_spawn = 50
	max_spawn = 300
	wind_strength = 5
	spin = 0

/datum/weather/particle/rain_storm/blood
	whitelist_weather_reagents = list(/datum/reagent/blood)
	probability = 0 // admeme event

// Fun fact - if you increase the weather_temperature higher than LIQUID_PLASMA_BP
// the plasma rain will vaporize into a gas on whichever turf it lands on
/datum/weather/particle/rain_storm/plasma
	whitelist_weather_reagents = list(/datum/reagent/toxin/plasma)
	probability = 0 // maybe for icebox maps one day?

/datum/weather/particle/rain_storm/deep_fried
	weather_temperature = 455 // just hot enough to apply the fried effect
	whitelist_weather_reagents = list(/datum/reagent/consumable/cooking_oil)
	weather_flags = (WEATHER_TURFS | WEATHER_INDOORS)
	probability = 0 // admeme event

/datum/weather/particle/rain_storm/acid
	desc = "The planet's thunderstorms are by nature acidic, and will incinerate anyone standing beneath them without protection."

	telegraph_duration = 40 SECONDS
	telegraph_message = span_warning("Thunder rumbles far above. You hear acidic droplets hissing against the canopy. Seek shelter!")
	telegraph_sound = 'sound/effects/siren.ogg'

	weather_message = span_userdanger("<i>Acidic rain pours down around you! Get inside!</i>")
	weather_duration_lower = 1 MINUTES
	weather_duration_upper = 2 MINUTES

	end_duration = 10 SECONDS
	end_message = span_bolddanger("The downpour gradually slows to a light shower. It should be safe outside now.")

	// these are weighted by acidpwr which causes more damage the higher it is
	whitelist_weather_reagents = list(
		/datum/reagent/toxin/acid/nitracid = 3,
		/datum/reagent/toxin/acid = 2,
		/datum/reagent/toxin/acid/fluacid = 1,
	)
	probability = 0
