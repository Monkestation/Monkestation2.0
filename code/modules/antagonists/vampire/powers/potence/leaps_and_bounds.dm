/datum/action/cooldown/vampire/targeted/leaps_and_bounds
	name = "Leaps and Bounds"
	desc = "Throw yourself through the air with a single bound."
	button_icon_state = "power_speed"
	power_explanation = "Click a spot within 4 tiles to leap there, clearing tables on the way.\n\
		You can't leap while restrained, buckled, or lying down."
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 25
	cooldown_time = 10 SECONDS
	target_range = 4
	power_activates_immediately = FALSE
	prefire_message = "Select where to leap."

/datum/action/cooldown/vampire/targeted/leaps_and_bounds/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/carbon/carbon_owner = owner
	if(HAS_TRAIT(carbon_owner, TRAIT_RESTRAINED) || carbon_owner.legcuffed || carbon_owner.buckled || carbon_owner.body_position == LYING_DOWN)
		carbon_owner.balloon_alert(carbon_owner, "can't leap like this!")
		return FALSE
	if(get_turf(target_atom) == get_turf(carbon_owner))
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/leaps_and_bounds/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/living_owner = owner
	var/turf/target_turf = get_turf(target_atom)
	// floating so lava and chasms don't eat us mid-leap, same as jump boots
	ADD_TRAIT(living_owner, TRAIT_MOVE_FLOATING, LEAPING_TRAIT)
	passtable_on(living_owner, REF(src))
	if(!living_owner.throw_at(target_turf, get_dist(living_owner, target_turf), 2, living_owner, spin = FALSE, gentle = TRUE, callback = CALLBACK(src, PROC_REF(land), living_owner)))
		land(living_owner)
		living_owner.balloon_alert(living_owner, "something stops you!")
		deactivate_power()
		return
	playsound(living_owner, 'sound/effects/stealthoff.ogg', 50, TRUE)
	living_owner.visible_message(
		span_warning("[living_owner] bounds through the air!"),
		span_notice("You bound through the air!"),
	)
	power_activated_sucessfully()

/datum/action/cooldown/vampire/targeted/leaps_and_bounds/proc/land(mob/living/leaper)
	REMOVE_TRAIT(leaper, TRAIT_MOVE_FLOATING, LEAPING_TRAIT)
	passtable_off(leaper, REF(src))
