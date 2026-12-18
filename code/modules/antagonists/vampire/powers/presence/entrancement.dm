/**
 *	ENTRANCEMENT
 *	A stunning spell that slows, mutes, and impairs the target for a short duration.
 *	Like a softer mesmerize - target isn't fully out of commission but is very impaired.
 */
/datum/action/cooldown/vampire/targeted/entrancement
	name = "Entrancement"
	desc = "Captivate a mortal's mind, leaving them slowed, muted, and unable to act."
	button_icon_state = "power_entrancement"
	power_explanation = "Click a conscious mortal within 7 tiles to captivate them for 20 seconds (half as long on mindshielded targets).\n\
		Entranced victims are slowed, muted, easier to grab, and unable to use items, though they can still walk away.\n\
		Welder-grade eye protection blocks the gaze, and any damaging attack snaps them out of it immediately."
	vampire_power_flags = NONE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 80
	cooldown_time = 60 SECONDS
	shared_cooldown = VAMPIRE_SHARED_COOLDOWN_MIND
	target_range = 7
	prefire_message = "Who will you entrance?"
	ranged_mousepointer = 'icons/effects/mouse_pointers/vampire_entrancement.dmi'

/datum/action/cooldown/vampire/targeted/entrancement/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE

	if(!iscarbon(target_atom))
		return FALSE
	var/mob/living/carbon/carbon_target = target_atom

	if(!carbon_target.mind)
		owner.balloon_alert(owner, "[carbon_target] is mindless!")
		return FALSE

	var/datum/antagonist/vassal/target_vassal = IS_VASSAL(carbon_target)
	var/obedient = HAS_TRAIT(carbon_target, TRAIT_VAMPIRE_OBEDIENT) && !(owner.mind in target_vassal.master.household_minds())
	if((HAS_MIND_TRAIT(carbon_target, TRAIT_VAMPIRE_ALIGNED) && !obedient) || HAS_MIND_TRAIT(carbon_target, TRAIT_UNCONVERTABLE) || IS_CURATOR(carbon_target))
		owner.balloon_alert(owner, "immune to your presence!")
		return FALSE

	if(carbon_target.stat != CONSCIOUS)
		owner.balloon_alert(owner, "[carbon_target] is not [(carbon_target.stat == DEAD || HAS_TRAIT(carbon_target, TRAIT_FAKEDEATH)) ? "alive" : "conscious"]!")
		return FALSE

	if(carbon_target.has_status_effect(/datum/status_effect/entranced))
		owner.balloon_alert(owner, "already entranced!")
		return FALSE

	if(carbon_target.get_eye_protection() >= FLASH_PROTECTION_WELDER)
		owner.balloon_alert(owner, "too much eye protection!")
		return FALSE

	return TRUE

/datum/action/cooldown/vampire/targeted/entrancement/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/carbon/carbon_target = target_atom

	carbon_target.apply_status_effect(/datum/status_effect/entranced, 20 SECONDS, owner)

	owner.balloon_alert(owner, "entranced [carbon_target]!")
	to_chat(carbon_target, span_awe("Your mind goes blank..."), type = MESSAGE_TYPE_WARNING)
	to_chat(owner, span_notice("You capture [carbon_target]'s attention, leaving [carbon_target.p_them()] dazed."), type = MESSAGE_TYPE_INFO)

	carbon_target.playsound_local(null, 'sound/effects/vampires/mesmerize.ogg', 50, FALSE, pressure_affected = FALSE)

/// Status effect for being entranced
/datum/status_effect/entranced
	id = "entranced"
	status_type = STATUS_EFFECT_UNIQUE
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = /atom/movable/screen/alert/status_effect/entranced
	/// The vampire who entranced them.
	var/mob/living/caster
	var/broken_by_attack = FALSE

/datum/status_effect/entranced/on_creation(mob/living/new_owner, set_duration, mob/living/caster)
	src.caster = caster
	if(IS_SAFE_NUM(set_duration))
		duration = set_duration
		if(HAS_TRAIT_NOT_FROM(new_owner, TRAIT_MINDSHIELD, NANITES_TRAIT)) // no you can't make everyone immune to this with nanites
			duration /= 2
		if(HAS_TRAIT(new_owner, TRAIT_VAMPIRE_OBEDIENT))
			duration *= 2
	return ..()

/datum/status_effect/entranced/on_apply()
	if(!iscarbon(owner))
		return FALSE
	owner.add_traits(list(TRAIT_MUTE, TRAIT_HANDS_BLOCKED, TRAIT_GRABWEAKNESS), TRAIT_STATUS_EFFECT(id))
	owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/entranced)
	owner.set_jitter_if_lower(duration)
	owner.add_client_colour(/datum/client_colour/glass_colour/pink)
	owner.AddElement(/datum/element/relay_attackers)
	RegisterSignal(owner, COMSIG_ATOM_WAS_ATTACKED, PROC_REF(on_attacked))
	return TRUE

/datum/status_effect/entranced/on_remove()
	UnregisterSignal(owner, COMSIG_ATOM_WAS_ATTACKED)
	owner.remove_traits(list(TRAIT_MUTE, TRAIT_HANDS_BLOCKED, TRAIT_GRABWEAKNESS), TRAIT_STATUS_EFFECT(id))
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/entranced)
	owner.remove_client_colour(/datum/client_colour/glass_colour/pink)
	if(!broken_by_attack)
		to_chat(owner, span_awe("Your mind clears and you regain your focus."))

/datum/status_effect/entranced/Destroy()
	. = ..()
	caster = null

/datum/status_effect/entranced/get_examine_text()
	return span_warning("[owner.p_They()] seem[owner.p_s()] dazed and unfocused.")

/datum/status_effect/entranced/proc/on_attacked(datum/source, atom/attacker, attack_flags)
	SIGNAL_HANDLER
	if(attacker != owner && (attack_flags & ATTACKER_DAMAGING_ATTACK))
		broken_by_attack = TRUE
		to_chat(owner, span_awe("You snap back to your senses as [attacker] strikes you!"))
		qdel(src)

/// Alert for entranced status
/atom/movable/screen/alert/status_effect/entranced
	name = "Entranced"
	desc = "Your mind has been captured by a supernatural presence. You are slowed and cannot speak or use items."
	icon_state = "hypnosis"

/// Movespeed modifier for the entranced status effect
/datum/movespeed_modifier/status_effect/entranced
	multiplicative_slowdown = 2
