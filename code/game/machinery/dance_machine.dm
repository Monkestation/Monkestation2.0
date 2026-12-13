#define DISCO_DANCE_RANGE 6
#define DISCO_ANIMATION_TAG "disco_dance"

/obj/machinery/jukebox/disco
	name = "radiant dance machine mark IV"
	desc = "The first three prototypes were discontinued after mass casualty incidents."
	icon_state = "disco"
	base_icon_state = "disco"
	anchored = FALSE

	/// Spotlight effects being played
	VAR_PRIVATE/list/obj/item/flashlight/spotlight/spotlights = list()
	/// Sparkle effects being played
	VAR_PRIVATE/list/obj/effect/overlay/sparkles/sparkles = list()
	/// Currently dancing mobs mapped to their dance-end timer IDs
	VAR_PRIVATE/list/dancers = list()

/obj/machinery/jukebox/disco/indestructible
	name = "radiant dance machine mark V"
	desc = "Now redesigned with data gathered from the extensive disco and plasma research."
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/machinery/jukebox/disco/start_playing(datum/media_track/track)
	..()
	if(!spotlights.len)
		dance_setup()
	if(!sparkles.len)
		lights_spin()
	begin_processing()

/obj/machinery/jukebox/disco/stop_playing()
	..()
	stop_all_dancers()
	QDEL_LIST(spotlights)
	QDEL_LIST(sparkles)
	end_processing()

/obj/machinery/jukebox/disco/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change = TRUE)
	. = ..()
	if(!length(dancers))
		return
	if(!playing || !anchored)
		stop_all_dancers()
		return
	for(var/mob/living/dancer as anything in dancers)
		if(!in_dance_range(dancer))
			stop_dancing(dancer)

/obj/machinery/jukebox/disco/process()
	if(!playing || !anchored)
		stop_playing()
		return PROCESS_KILL
	var/list/nearby = get_hearers_in_view(DISCO_DANCE_RANGE, get_turf(src))
	for(var/mob/living/dancer as anything in dancers)
		if(!(dancer in nearby) || !can_dance(dancer))
			stop_dancing(dancer)
	var/dance_num = rand(1, 4)
	for(var/mob/living/dancer in nearby)
		if(HAS_TRAIT(dancer, TRAIT_DISCO_DANCER))
			continue
		if(!can_dance(dancer))
			continue
		dance(dancer, dance_num)

/obj/machinery/jukebox/disco/proc/dance_setup()
	var/turf/cen = get_turf(src)
	FOR_DVIEW(var/turf/t, 3, get_turf(src),INVISIBILITY_LIGHTING)
		if(t.x == cen.x && t.y > cen.y)
			spotlights += new /obj/item/flashlight/spotlight(t, 1 + get_dist(src, t), 30 - (get_dist(src, t) * 8), COLOR_SOFT_RED)
			continue
		if(t.x == cen.x && t.y < cen.y)
			spotlights += new /obj/item/flashlight/spotlight(t, 1 + get_dist(src, t), 30 - (get_dist(src, t) * 8), LIGHT_COLOR_PURPLE)
			continue
		if(t.x > cen.x && t.y == cen.y)
			spotlights += new /obj/item/flashlight/spotlight(t, 1 + get_dist(src, t), 30 - (get_dist(src, t) * 8), LIGHT_COLOR_DIM_YELLOW)
			continue
		if(t.x < cen.x && t.y == cen.y)
			spotlights += new /obj/item/flashlight/spotlight(t, 1 + get_dist(src, t), 30 - (get_dist(src, t) * 8), LIGHT_COLOR_GREEN)
			continue
		if((t.x+1 == cen.x && t.y+1 == cen.y) || (t.x+2 == cen.x && t.y+2 == cen.y))
			spotlights += new /obj/item/flashlight/spotlight(t, 1.4 + get_dist(src, t), 30 - (get_dist(src, t) * 8), LIGHT_COLOR_ORANGE)
			continue
		if((t.x-1 == cen.x && t.y-1 == cen.y) || (t.x-2 == cen.x && t.y-2 == cen.y))
			spotlights += new /obj/item/flashlight/spotlight(t, 1.4 + get_dist(src, t), 30 - (get_dist(src, t) * 8), LIGHT_COLOR_CYAN)
			continue
		if((t.x-1 == cen.x && t.y+1 == cen.y) || (t.x-2 == cen.x && t.y+2 == cen.y))
			spotlights += new /obj/item/flashlight/spotlight(t, 1.4 + get_dist(src, t), 30 - (get_dist(src, t) * 8), LIGHT_COLOR_BLUEGREEN)
			continue
		if((t.x+1 == cen.x && t.y-1 == cen.y) || (t.x+2 == cen.x && t.y-2 == cen.y))
			spotlights += new /obj/item/flashlight/spotlight(t, 1.4 + get_dist(src, t), 30 - (get_dist(src, t) * 8), LIGHT_COLOR_BLUE)
			continue
		continue
	FOR_DVIEW_END

/obj/machinery/jukebox/disco/proc/hierofunk()
	for(var/i in 1 to 10)
		spawn_atom_to_turf(/obj/effect/temp_visual/hierophant/telegraph/edge, src, 1, FALSE)
		sleep(0.5 SECONDS)

#define DISCO_INFENO_RANGE (rand(85, 115)*0.01)

/obj/machinery/jukebox/disco/proc/lights_spin()
	for(var/i in 1 to 25)
		if(QDELETED(src) || !playing)
			return
		var/obj/effect/overlay/sparkles/S = new /obj/effect/overlay/sparkles(src)
		S.alpha = 0
		sparkles += S
		switch(i)
			if(1 to 8)
				S.orbit(src, 30, TRUE, 60, 36, TRUE)
			if(9 to 16)
				S.orbit(src, 62, TRUE, 60, 36, TRUE)
			if(17 to 24)
				S.orbit(src, 95, TRUE, 60, 36, TRUE)
			if(25)
				S.pixel_y = 7
				S.forceMove(get_turf(src))
		sleep(0.7 SECONDS)

	for(var/s in sparkles)
		var/obj/effect/overlay/sparkles/reveal = s
		reveal.alpha = 255

	while(playing)
		for(var/obj/item/flashlight/spotlight/glow as anything in spotlights) // The multiples reflects custom adjustments to each colors after dozens of tests
			if(QDELETED(glow))
				CRASH("[glow?.gc_destroyed ? "Qdeleting glow" : "null entry"] found in [src].[gc_destroyed ? " Source qdeleting at the time." : ""]")
			switch(glow.light_color)
				if(COLOR_SOFT_RED)
					if(glow.even_cycle)
						glow.set_light_on(FALSE)
						glow.set_light_color(LIGHT_COLOR_BLUE)
					else
						glow.set_light_range_power_color(glow.base_light_outer_range * DISCO_INFENO_RANGE, glow.light_power * 1.48, LIGHT_COLOR_BLUE)
						glow.set_light_on(TRUE)
				if(LIGHT_COLOR_BLUE)
					if(glow.even_cycle)
						glow.set_light_range_power_color(glow.base_light_outer_range * DISCO_INFENO_RANGE, glow.light_power * 2, LIGHT_COLOR_GREEN)
						glow.set_light_on(TRUE)
					else
						glow.set_light_on(FALSE)
						glow.set_light_color(LIGHT_COLOR_GREEN)
				if(LIGHT_COLOR_GREEN)
					if(glow.even_cycle)
						glow.set_light_on(FALSE)
						glow.set_light_color(LIGHT_COLOR_ORANGE)
					else
						glow.set_light_range_power_color(glow.base_light_outer_range * DISCO_INFENO_RANGE, glow.light_power * 0.5, LIGHT_COLOR_ORANGE)
						glow.set_light_on(TRUE)
				if(LIGHT_COLOR_ORANGE)
					if(glow.even_cycle)
						glow.set_light_range_power_color(glow.base_light_outer_range * DISCO_INFENO_RANGE, glow.light_power * 2.27, LIGHT_COLOR_PURPLE)
						glow.set_light_on(TRUE)
					else
						glow.set_light_on(FALSE)
						glow.set_light_color(LIGHT_COLOR_PURPLE)
				if(LIGHT_COLOR_PURPLE)
					if(glow.even_cycle)
						glow.set_light_on(FALSE)
						glow.set_light_color(LIGHT_COLOR_BLUEGREEN)
					else
						glow.set_light_range_power_color(glow.base_light_outer_range * DISCO_INFENO_RANGE, glow.light_power * 0.44, LIGHT_COLOR_BLUEGREEN)
						glow.set_light_on(TRUE)
				if(LIGHT_COLOR_BLUEGREEN)
					if(glow.even_cycle)
						glow.set_light_range(glow.base_light_outer_range * DISCO_INFENO_RANGE)
						glow.set_light_color(LIGHT_COLOR_DIM_YELLOW)
						glow.set_light_on(TRUE)
					else
						glow.set_light_on(FALSE)
						glow.set_light_color(LIGHT_COLOR_DIM_YELLOW)
				if(LIGHT_COLOR_DIM_YELLOW)
					if(glow.even_cycle)
						glow.set_light_on(FALSE)
						glow.set_light_color(LIGHT_COLOR_CYAN)
					else
						glow.set_light_range(glow.base_light_outer_range * DISCO_INFENO_RANGE)
						glow.set_light_color(LIGHT_COLOR_CYAN)
						glow.set_light_on(TRUE)
				if(LIGHT_COLOR_CYAN)
					if(glow.even_cycle)
						glow.set_light_range_power_color(glow.base_light_outer_range * DISCO_INFENO_RANGE, glow.light_power * 0.68, COLOR_SOFT_RED)
						glow.set_light_on(TRUE)
					else
						glow.set_light_on(FALSE)
						glow.set_light_color(COLOR_SOFT_RED)
					glow.even_cycle = !glow.even_cycle
		if(prob(2))  // Unique effects for the dance floor that show up randomly to mix things up
			INVOKE_ASYNC(src, PROC_REF(hierofunk))
		sleep(1 SECONDS)
		if(QDELETED(src))
			return

#undef DISCO_INFENO_RANGE

/obj/machinery/jukebox/disco/proc/can_dance(mob/living/dancer)
	if(QDELETED(dancer) || !isturf(dancer.loc))
		return FALSE
	if(dancer.stat != CONSCIOUS || dancer.body_position != STANDING_UP)
		return FALSE
	return !!(dancer.mobility_flags & MOBILITY_MOVE)

/obj/machinery/jukebox/disco/proc/in_dance_range(mob/living/dancer)
	if(QDELETED(dancer) || !isturf(dancer.loc))
		return FALSE
	var/turf/machine_turf = get_turf(src)
	if(!machine_turf || dancer.z != machine_turf.z)
		return FALSE
	return get_dist(dancer, machine_turf) <= DISCO_DANCE_RANGE

/obj/machinery/jukebox/disco/proc/dance(mob/living/dancer, dance_num) //Show your moves
	if(!can_dance(dancer) || (dancer in dancers))
		return
	ADD_TRAIT(dancer, TRAIT_DISCO_DANCER, REF(src))
	RegisterSignal(dancer, COMSIG_QDELETING, PROC_REF(on_dancer_deleted))
	RegisterSignal(dancer, COMSIG_MOVABLE_MOVED, PROC_REF(on_dancer_moved))
	RegisterSignal(dancer, COMSIG_MOB_STATCHANGE, PROC_REF(on_dancer_statchange))
	RegisterSignal(dancer, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(on_dancer_body_position_change))

	var/dance_duration
	switch(dance_num)
		if(1)
			dance_duration = dance1(dancer)
		if(2)
			dance_duration = dance2(dancer)
		if(3)
			dance_duration = dance3(dancer)
		if(4)
			dance_duration = dance4(dancer)

	dancers[dancer] = addtimer(CALLBACK(src, PROC_REF(stop_dancing), dancer), dance_duration, TIMER_STOPPABLE|TIMER_CLIENT_TIME)

/obj/machinery/jukebox/disco/proc/stop_dancing(mob/living/dancer)
	if(!(dancer in dancers))
		return
	var/timer_id = dancers[dancer]
	if(timer_id)
		deltimer(timer_id)
	dancers -= dancer
	UnregisterSignal(dancer, list(
		COMSIG_QDELETING,
		COMSIG_MOVABLE_MOVED,
		COMSIG_MOB_STATCHANGE,
		COMSIG_LIVING_SET_BODY_POSITION,
	))
	REMOVE_TRAIT(dancer, TRAIT_DISCO_DANCER, REF(src))
	if(!QDELETED(dancer))
		animate(dancer, tag = DISCO_ANIMATION_TAG)

/obj/machinery/jukebox/disco/proc/stop_all_dancers()
	for(var/mob/living/dancer as anything in dancers)
		stop_dancing(dancer)

/obj/machinery/jukebox/disco/proc/on_dancer_deleted(mob/living/dancer)
	SIGNAL_HANDLER
	stop_dancing(dancer)

/obj/machinery/jukebox/disco/proc/on_dancer_moved(mob/living/dancer)
	SIGNAL_HANDLER
	if(!in_dance_range(dancer))
		stop_dancing(dancer)

/obj/machinery/jukebox/disco/proc/on_dancer_statchange(mob/living/dancer, new_stat)
	SIGNAL_HANDLER
	if(new_stat != CONSCIOUS)
		stop_dancing(dancer)

/obj/machinery/jukebox/disco/proc/on_dancer_body_position_change(mob/living/dancer, new_value)
	SIGNAL_HANDLER
	if(new_value != STANDING_UP)
		stop_dancing(dancer)

/mob/proc/dance_flip()
	if(dir == WEST)
		emote("flip")

/obj/machinery/jukebox/disco/proc/dance1(mob/living/dancer)
	var/start_dir = dancer.dir
	animate(dancer, transform = matrix().Turn(90), dir = turn(start_dir, 90), time = 0.2 SECONDS, loop = 4, flags = ANIMATION_RELATIVE, tag = DISCO_ANIMATION_TAG)
	animate(transform = matrix().Turn(90), dir = turn(start_dir, 180), time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Turn(90), dir = turn(start_dir, 270), time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Turn(90), dir = start_dir, time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	return 3.2 SECONDS

/obj/machinery/jukebox/disco/proc/dance2(mob/living/dancer)
	var/start_dir = dancer.dir
	animate(dancer, transform = matrix().Translate(0, 3), dir = turn(start_dir, 90), time = 0.1 SECONDS, loop = 3, flags = ANIMATION_RELATIVE, tag = DISCO_ANIMATION_TAG)
	animate(transform = matrix().Translate(0, -3), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Translate(3, 0), dir = turn(start_dir, 180), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Translate(-3, 0), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Translate(0, -3), dir = turn(start_dir, 270), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Translate(0, 3), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Translate(-3, 0), dir = start_dir, time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Translate(3, 0), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	return 2.4 SECONDS

/obj/machinery/jukebox/disco/proc/dance3(mob/living/dancer)
	var/start_dir = dancer.dir
	animate(dancer, transform = matrix().Turn(90), dir = turn(start_dir, 90), time = 0.2 SECONDS, loop = 4, flags = ANIMATION_RELATIVE, tag = DISCO_ANIMATION_TAG)
	animate(transform = matrix().Turn(-90), dir = turn(start_dir, 180), time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Turn(-90), dir = turn(start_dir, 270), time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Turn(90), dir = start_dir, time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	return 3.2 SECONDS

/obj/machinery/jukebox/disco/proc/dance4(mob/living/dancer)
	var/start_dir = dancer.dir
	animate(dancer, transform = matrix().Turn(90), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE, tag = DISCO_ANIMATION_TAG)
	animate(transform = matrix().Turn(90), time = 0.1 SECONDS, flags = ANIMATION_RELATIVE)
	for(var/i in 1 to 2)
		animate(dir = turn(start_dir, 90), time = 0.15 SECONDS)
		animate(dir = turn(start_dir, 180), time = 0.15 SECONDS)
		animate(dir = turn(start_dir, 270), time = 0.15 SECONDS)
		animate(dir = start_dir, time = 0.15 SECONDS)
	animate(transform = matrix().Turn(-90), time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	animate(transform = matrix().Turn(-90), time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)
	return 1.8 SECONDS

#undef DISCO_DANCE_RANGE
#undef DISCO_ANIMATION_TAG
