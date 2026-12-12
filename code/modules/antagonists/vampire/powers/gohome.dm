#define GOHOME_START 0
#define GOHOME_FLICKER_ONE 2
#define GOHOME_FLICKER_TWO 4
#define GOHOME_TELEPORT 6

/**
 * Given to Vampires if they have a Coffin claimed.
 * Teleports them to their Coffin on use.
 * Makes them drop everything if someone witnesses the act.
 */
/datum/action/cooldown/vampire/gohome
	name = "Vanishing Act"
	desc = "Disperse into mist and return instantly to your claimed coffin.<br><b>WARNING:</b> If mortals see you vanish in the light, you will drop <b>ALL</b> of your possessions."
	button_icon_state = "power_gohome"
	power_explanation = "Instantly teleports you inside your claimed coffin, flickering nearby lights and leaving a mouse or bat behind in a puff of smoke.\n\
		Breaks you free of handcuffs.\n\
		If you activate it in a lit area with mortal witnesses watching, you drop everything you are wearing and carrying."
	vampire_power_flags = BP_AM_STATIC_COOLDOWN
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS | BP_CANT_USE_IN_FRENZY
	vitaecost = 100
	cooldown_time = 5 MINUTES
	///What stage of the teleportation are we in
	var/teleporting_stage = GOHOME_START
	/// The types of mobs that will drop post-teleportation.
	var/static/list/spawning_mobs = list(
		/mob/living/basic/mouse = 3,
		/mob/living/basic/bat = 1,
	)

/datum/action/cooldown/vampire/gohome/can_use()
	. = ..()
	if(!.)
		return FALSE

	/// Have No haven (NOTE: You only got this power if you had a haven, so this means it's destroyed)
	if(!vampiredatum_power?.coffin)
		owner.balloon_alert(owner, "coffin was destroyed!")
		return FALSE

	if(owner.loc == vampiredatum_power.coffin)
		owner.balloon_alert(owner, "you're already in your coffin!")
		return FALSE

	if(!check_teleport_valid(owner, vampiredatum_power.coffin, TELEPORT_CHANNEL_MAGIC))
		owner.balloon_alert(owner, "something holds you back!")
		return FALSE

	if((vampiredatum_power.current_vitae - vitaecost) <= vampiredatum_power.frenzy_threshold)
		owner.balloon_alert(owner, "would trigger frenzy!")
		return FALSE

	if(!isturf(owner.loc))
		owner.balloon_alert(owner, "you cannot teleport right now!")
		return FALSE

/datum/action/cooldown/vampire/gohome/activate_power()
	. = ..()
	var/turf/old_turf = get_turf(owner)
	teleport_to_coffin(owner)
	flicker_lights(4, 60, old_turf)

/datum/action/cooldown/vampire/gohome/proc/flicker_lights(flicker_range, beat_volume)
	for(var/obj/machinery/light/nearby_lights in view(flicker_range, get_turf(owner)))
		nearby_lights.flicker(5)
	playsound(get_turf(owner), 'sound/effects/singlebeat.ogg', vol = beat_volume, vary = TRUE)

/datum/action/cooldown/vampire/gohome/proc/teleport_to_coffin(mob/living/carbon/user)
	var/turf/current_turf = get_turf(owner)
	// If we aren't in the dark, anyone watching us will cause us to drop out stuff
	if(current_turf && GET_SIMPLE_LUMCOUNT(current_turf) >= 0.2)
		for(var/mob/living/watcher in oviewers(world.view, get_turf(owner)) - owner)
			if(vampiredatum_power.is_mortal_witness(watcher))
				user.unequip_everything()
				break
	user.uncuff()

	playsound(current_turf, 'sound/effects/magic/summon_karp.ogg', 60, 1)

	var/datum/effect_system/steam_spread/vampire/puff = new /datum/effect_system/steam_spread/vampire()
	puff.set_up(3, 0, current_turf)
	puff.start()

	/// STEP FIVE: Create animal at prev location
	var/mob/living/simple_animal/new_mob = pick_weight(spawning_mobs)
	new new_mob(current_turf)
	/// TELEPORT: Move to Coffin & Close it!
	user.set_resting(TRUE, TRUE, FALSE)
	do_teleport(owner, vampiredatum_power.coffin, channel = TELEPORT_CHANNEL_MAGIC, no_effects = TRUE)
	vampiredatum_power.coffin.close(owner)
	vampiredatum_power.coffin.take_contents()
	playsound(vampiredatum_power.coffin.loc, vampiredatum_power.coffin.close_sound, 15, TRUE, -3)

	deactivate_power()

/datum/effect_system/steam_spread/vampire
	effect_type = /obj/effect/particle_effect/fluid/smoke/vampsmoke

#undef GOHOME_START
#undef GOHOME_FLICKER_ONE
#undef GOHOME_FLICKER_TWO
#undef GOHOME_TELEPORT
