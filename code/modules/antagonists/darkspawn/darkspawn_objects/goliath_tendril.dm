/obj/effect/goliath_tentacle/darkspawn
	name = "darkspawn tendril"
	desc = "OOOOOOOOOOOOOOOO spooky"
	grapple_time = 7 SECONDS
	min_damage = 15
	max_damage = 25
	light_power = -1
	light_outer_range = 1
	light_color = COLOR_VELVET

/obj/effect/goliath_tentacle/darkspawn/Initialize(mapload)
	. = ..()
	add_atom_colour(COLOR_VELVET, FIXED_COLOUR_PRIORITY)
	if (!isopenturf(loc) || isspaceturf(loc) || isopenspaceturf(loc))
		return INITIALIZE_HINT_QDEL
	for (var/obj/effect/goliath_tentacle/tentacle in loc)
		if (tentacle != src)
			return INITIALIZE_HINT_QDEL
	deltimer(action_timer)
	action_timer = addtimer(CALLBACK(src, PROC_REF(animate_grab)), 0.7 SECONDS, TIMER_STOPPABLE)

/obj/effect/goliath_tentacle/darkspawn/original/Initialize(mapload)
	. = ..()
	var/list/turf/turfs = circle_range_turfs(get_turf(src), 2)
	for(var/i in 1 to 9)
		if(!LAZYLEN(turfs)) //sanity check
			break
		var/turf/extraboi = pick_n_take(turfs)
		new /obj/effect/goliath_tentacle/darkspawn(extraboi)

/obj/effect/goliath_tentacle/darkspawn/grab()
	for (var/mob/living/victim in loc)
		if (victim.stat == DEAD || HAS_TRAIT(victim, TRAIT_TENTACLE_IMMUNE) || IS_TEAM_DARKSPAWN(victim))
			continue
		balloon_alert(victim, "grabbed")
		visible_message(span_danger("[src] grabs hold of [victim]!"))
		victim.adjustBruteLoss(rand(min_damage, max_damage))
		if (victim.apply_status_effect(/datum/status_effect/incapacitating/stun/goliath_tentacled, grapple_time, src))
			buckle_mob(victim, TRUE)
			SEND_SIGNAL(victim, COMSIG_GOLIATH_TENTACLED_GRABBED)
	if (!has_buckled_mobs())
		retract()
		return
	deltimer(action_timer)
	action_timer = addtimer(CALLBACK(src, PROC_REF(retract)), grapple_time, TIMER_STOPPABLE)

/obj/effect/goliath_tentacle/darkspawn/retract()
	unbuckle_all_mobs(force = TRUE)
	return ..()

/// Goliath tentacle stun with special removal conditions
/datum/status_effect/incapacitating/stun/goliath_tentacled
	id = "goliath_tentacled"
	duration = 10 SECONDS
	/// The tentacle that is tenderly holding us close
	var/obj/effect/goliath_tentacle/tentacle

/datum/status_effect/incapacitating/stun/goliath_tentacled/on_creation(mob/living/new_owner, set_duration, obj/effect/goliath_tentacle/tentacle)
	. = ..()
	if (!.)
		return
	src.tentacle = tentacle

/datum/status_effect/incapacitating/stun/goliath_tentacled/on_apply()
	. = ..()
	RegisterSignal(owner, COMSIG_CARBON_PRE_MISC_HELP, PROC_REF(on_helped))
	RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_TENTACLE_IMMUNE), COMSIG_BRIMDUST_EXPLOSION), PROC_REF(release))
	RegisterSignals(tentacle, list(COMSIG_QDELETING, COMSIG_GOLIATH_TENTACLE_RETRACTING), PROC_REF(on_tentacle_left))

/datum/status_effect/incapacitating/stun/goliath_tentacled/on_remove()
	. = ..()
	UnregisterSignal(owner, list(COMSIG_CARBON_PRE_MISC_HELP, SIGNAL_ADDTRAIT(TRAIT_TENTACLE_IMMUNE), COMSIG_BRIMDUST_EXPLOSION))
	if (isnull(tentacle))
		return
	UnregisterSignal(tentacle, list(COMSIG_QDELETING, COMSIG_GOLIATH_TENTACLE_RETRACTING))
	tentacle.retract()
	tentacle = null

/// Some kind soul has rescued us
/datum/status_effect/incapacitating/stun/goliath_tentacled/proc/on_helped(mob/source, mob/helping)
	SIGNAL_HANDLER
	release()
	source.visible_message(span_notice("[helping] rips [source] from the tentacle's grasp!"))
	return COMPONENT_BLOCK_MISC_HELP

/// Something happened to make the tentacle let go
/datum/status_effect/incapacitating/stun/goliath_tentacled/proc/release()
	SIGNAL_HANDLER
	owner.remove_status_effect(/datum/status_effect/incapacitating/stun/goliath_tentacled)

/// Something happened to our associated tentacle
/datum/status_effect/incapacitating/stun/goliath_tentacled/proc/on_tentacle_left()
	SIGNAL_HANDLER
	UnregisterSignal(tentacle, list(COMSIG_QDELETING, COMSIG_GOLIATH_TENTACLE_RETRACTING)) // No endless loops for us please
	tentacle = null
	release()
