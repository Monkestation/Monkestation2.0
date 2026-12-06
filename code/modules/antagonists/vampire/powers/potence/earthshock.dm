/datum/action/cooldown/vampire/targeted/earthshock
	name = "Earthshock"
	desc = "Stomp the ground and send the blow up through the floor under someone else."
	button_icon_state = "power_strength"
	power_explanation = "Click someone, or a floor tile, within 6 tiles. You stomp, and the floor there starts to crack.\n\
		A second later the blow erupts out of it: everyone still standing on that tile takes heavy damage, is thrown back, and staggers.\n\
		Anyone who steps off the cracks in time is unharmed."
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 50
	cooldown_time = 20 SECONDS
	target_range = 6
	prefire_message = "Select a target or floor tile."
	ranged_mousepointer = 'icons/effects/mouse_pointers/vampire_strength.dmi'
	level_current = 5

/datum/action/cooldown/vampire/targeted/earthshock/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	var/turf/target_turf = get_turf(target_atom)
	if(target_turf == get_turf(owner))
		return FALSE
	if(!isopenturf(target_turf) || isspaceturf(target_turf) || isopenspaceturf(target_turf))
		owner.balloon_alert(owner, "no floor to break!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/earthshock/fire_targeted_power(atom/target_atom)
	. = ..()
	var/turf/target_turf = get_turf(target_atom)
	owner.face_atom(target_turf)
	playsound(owner, 'sound/effects/bang.ogg', 50, TRUE)
	playsound(target_turf, 'sound/effects/break_stone.ogg', 60, TRUE)
	new /obj/effect/temp_visual/revenant/cracks/earthshock(target_turf)
	target_turf.visible_message(span_danger("The floor [ismob(target_atom) ? "under [target_atom] " : ""]starts to crack!"))
	addtimer(CALLBACK(src, PROC_REF(erupt), target_turf), 1 SECONDS)

/datum/action/cooldown/vampire/targeted/earthshock/proc/erupt(turf/target_turf)
	if(QDELETED(owner))
		return
	playsound(target_turf, 'sound/effects/meteorimpact.ogg', 70, TRUE)
	for(var/mob/living/victim in target_turf)
		if(victim == owner)
			continue
		var/def_zone = pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
		victim.apply_damage(20, BRUTE, def_zone, victim.run_armor_check(def_zone, MELEE, silent = TRUE))
		victim.set_staggered_if_lower(STAGGERED_SLOWDOWN_LENGTH)
		// gentle, or landing against a wall paralyzes for 2 seconds
		victim.safe_throw_at(get_edge_target_turf(victim, get_dir(owner, victim)), 2, 1, owner, gentle = TRUE)
		victim.visible_message(
			span_danger("The floor bursts upward under [victim], hurling [victim.p_them()] back!"),
			span_userdanger("The floor bursts upward under you!"),
		)
		log_combat(owner, victim, "hit with [name]")

/obj/effect/temp_visual/revenant/cracks/earthshock
	name = "cracks"
	color = "#6b0f0f"
	duration = 1 SECONDS
