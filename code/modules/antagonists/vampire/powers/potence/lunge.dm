/datum/action/cooldown/vampire/targeted/lunge
	name = "Predatory Lunge"
	desc = "Coil and spring at a distant target to grapple them, or rip a corpse open. Ambushing from behind or concealment knocks them flat."
	button_icon_state = "power_lunge"
	power_explanation = "Click someone within 7 tiles to wind up and launch yourself at them.\n\
		You cannot lunge while pulling anything or while aggressively grabbed.\n\
		Striking from behind or while nearly invisible knocks the victim down and locks them in an aggressive grab, with knockdown scaling by level. Head-on, you only grab them.\n\
		Lunging at a corpse rips open its chest.\n\
		Higher levels lower the blood cost, cut cooldown from level 3 onward, and halve the windup at level 4."
	vampire_power_flags = NONE
	vampire_check_flags =  BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 60
	cooldown_time = 10 SECONDS
	power_activates_immediately = FALSE
	ranged_mousepointer = 'icons/effects/mouse_pointers/vampire_lunge.dmi'

	/// How long we spin before actually lunging. This is the tell, so never make it instant.
	var/windup = 3 SECONDS
	var/knockdown_bonus = 1

/datum/action/cooldown/vampire/targeted/lunge/two
	vitaecost = 50
	cooldown_time = 10 SECONDS
	knockdown_bonus = 2

/datum/action/cooldown/vampire/targeted/lunge/three
	vitaecost = 40
	cooldown_time = 8 SECONDS
	knockdown_bonus = 3

/datum/action/cooldown/vampire/targeted/lunge/four
	vitaecost = 30
	cooldown_time = 6 SECONDS
	knockdown_bonus = 4
	windup = 1.5 SECONDS

/datum/action/cooldown/vampire/targeted/lunge/Grant(mob/user)
	. = ..()
	if(vampiredatum_power?.my_clan?.lunge_leaps)
		power_explanation = initial(power_explanation) + "\nClick an empty spot within 4 tiles instead to leap there, clearing tables on the way, with no windup. You can't leap while restrained, buckled, or lying down."

/datum/action/cooldown/vampire/targeted/lunge/can_use()
	. = ..()
	if(!.)
		return FALSE

	if(owner.pulledby && owner.pulledby.grab_state >= GRAB_AGGRESSIVE)
		owner.balloon_alert(owner, "grabbed!")
		return FALSE
	if(owner.pulling)
		owner.balloon_alert(owner, "hands full!")
		return FALSE
	if(datum_flags & DF_ISPROCESSING)
		owner.balloon_alert(owner, "already lunging!")
		return FALSE
	return TRUE

/// Check: Are we lunging at a person?
/datum/action/cooldown/vampire/targeted/lunge/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE

	if(!isliving(target_atom))
		return can_leap_to(get_turf(target_atom))
	// Has to be on a turf
	if(!isturf(target_atom.loc))
		return FALSE
	// Has to be mobile
	var/mob/living/user = owner
	if(user.body_position == LYING_DOWN || HAS_TRAIT(owner, TRAIT_IMMOBILIZED))
		return FALSE

	if(get_dist(owner, target_atom) > 7)
		owner.balloon_alert(owner, "too far away!")
		return FALSE

/datum/action/cooldown/vampire/targeted/lunge/proc/can_leap_to(turf/target_turf)
	if(!vampiredatum_power?.my_clan?.lunge_leaps || !isturf(target_turf) || target_turf == get_turf(owner))
		return FALSE
	var/mob/living/carbon/carbon_owner = owner
	if(HAS_TRAIT(carbon_owner, TRAIT_RESTRAINED) || carbon_owner.legcuffed || carbon_owner.buckled || carbon_owner.body_position == LYING_DOWN)
		carbon_owner.balloon_alert(carbon_owner, "can't leap like this!")
		return FALSE
	if(get_dist(carbon_owner, target_turf) > 4)
		carbon_owner.balloon_alert(carbon_owner, "too far away!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/lunge/proc/leap_to(turf/target_turf)
	var/mob/living/living_owner = owner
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

/datum/action/cooldown/vampire/targeted/lunge/proc/land(mob/living/leaper)
	REMOVE_TRAIT(leaper, TRAIT_MOVE_FLOATING, LEAPING_TRAIT)
	passtable_off(leaper, REF(src))

/datum/action/cooldown/vampire/targeted/lunge/fire_targeted_power(atom/target_atom)
	. = ..()
	if(!isliving(target_atom))
		leap_to(get_turf(target_atom))
		return TRUE
	owner.face_atom(target_atom)
	prepare_target_lunge(target_atom)
	return TRUE

///Starts processing the power and prepares the lunge by spinning, calls lunge at the end of it.
/datum/action/cooldown/vampire/targeted/lunge/proc/prepare_target_lunge(atom/target_atom)
	START_PROCESSING(SSprocessing, src)

	// Spin
	owner.spin(8, 1)
	owner.balloon_alert_to_viewers("coils to pounce!", "coiling to lunge...")
	// Smoke
	do_smoke(0, owner.loc, smoke_type = /obj/effect/particle_effect/fluid/smoke/transparent)
	//animate them shake
	var/base_w = owner.base_pixel_w
	var/base_z = owner.base_pixel_z
	animate(owner, pixel_w = base_w, pixel_z = base_z, time = 0.1 SECONDS, loop = -1)
	for(var/i in 1 to 25)
		var/w_offset = base_w + rand(-3, 3)
		var/z_offset = base_z + rand(-3, 3)
		animate(pixel_w = w_offset, pixel_z = z_offset, time = 0.1 SECONDS)

	// Actually lunge now
	if(!do_after(owner, windup, timed_action_flags = (IGNORE_USER_LOC_CHANGE|IGNORE_TARGET_LOC_CHANGE), extra_checks = CALLBACK(src, PROC_REF(check_valid_target), target_atom)))
		end_target_lunge()
		return FALSE

	end_target_lunge()
	do_lunge(target_atom)
	return TRUE

///When preparing to lunge ends, this clears it up.
/datum/action/cooldown/vampire/targeted/lunge/proc/end_target_lunge()
	animate(owner, pixel_w = owner.base_pixel_w, pixel_z = owner.base_pixel_z, time = 0.1 SECONDS)
	STOP_PROCESSING(SSprocessing, src)

/datum/action/cooldown/vampire/targeted/lunge/process()
	if(!power_in_use) //If running SSfasprocess (on cooldown)
		return ..() //Manage our cooldown timers

///Actually lunges the target, then calls lunge end.
/datum/action/cooldown/vampire/targeted/lunge/proc/do_lunge(atom/hit_atom)
	var/turf/targeted_turf = get_turf(hit_atom)

	var/safety = get_dist(owner, targeted_turf) * 3 + 1
	var/consequetive_failures = 0
	while(--safety && !hit_atom.Adjacent(owner))
		if(!step_to(owner, targeted_turf))
			consequetive_failures++
		if(consequetive_failures >= 3) // If 3 steps don't work, just stop.
			break

	lunge_end(hit_atom, targeted_turf)

/datum/action/cooldown/vampire/targeted/lunge/proc/lunge_end(atom/hit_atom, turf/target_turf)
	power_activated_sucessfully()
	// Am I next to my target to start giving the effects?
	if(!owner.Adjacent(hit_atom))
		return

	var/mob/living/user = owner
	var/mob/living/target = hit_atom
	var/mob/living/carbon/carbon_target = iscarbon(target) ? target : null

	// Did I slip or get knocked unconscious?
	if(user.body_position != STANDING_UP || user.incapacitated())
		var/send_dir = get_dir(user, target_turf)
		new /datum/forced_movement(user, get_ranged_target_turf(user, send_dir, 1), 1, FALSE)
		user.spin(1 SECONDS)
		return

	if(IS_VAMPIRE_HUNTER(target) || carbon_target?.is_shove_knockdown_blocked())
		owner.balloon_alert(owner, "knockdown resisted!")
		target.grabbedby(owner)
		return

	owner.balloon_alert(owner, "you lunge at [target]!")
	if(target.stat == DEAD)
		if(!carbon_target)
			return
		playsound(get_turf(target), 'sound/effects/splat.ogg', 40, TRUE)
		owner.visible_message(
			span_warning("[owner] tears into [target]'s chest!"),
			span_warning("You tear into [target]'s chest!"),
		)
		var/obj/item/bodypart/chest/chest = carbon_target.get_bodypart(BODY_ZONE_CHEST)
		chest.dismember()
		return

	// head-on, they see you coming and you only get a hand on them
	if(is_source_facing_target(target, owner) && owner.alpha > 40)
		target.grabbedby(owner)
		return

	target.Knockdown(1 SECONDS + knockdown_bonus * 0.5 SECONDS, prevent_drop = TRUE)
	target.grabbedby(owner)
	target.grippedby(owner, instant = TRUE)
