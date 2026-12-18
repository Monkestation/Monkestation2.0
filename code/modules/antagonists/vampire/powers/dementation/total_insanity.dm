/datum/action/cooldown/vampire/targeted/dementation/total_insanity
	name = "Total Insanity"
	desc = "Hold a mortal's gaze and coax everything wrong in their head into the open."
	button_icon_state = "power_entrancement"
	power_explanation = "Click a conscious mortal within 5 tiles and hold their gaze for 3 seconds. Bystanders see you do it, and the target knows straight away. It fails if either of you moves out of range or sight.\n\
		If it lands, the target gets three random derangements and is haunted (see The Haunting) for 3 minutes. The derangements are things like stammering, garbled speech, clumsiness, light fingers and echoing thoughts. None of them can stun or lock them in place, and mannitol cures them early.\n\
		Mindshields and the Moon's gifts halve the duration. Monster hunters have no sanity left to take."
	vitaecost = 100
	cooldown_time = 90 SECONDS
	shared_cooldown = VAMPIRE_SHARED_COOLDOWN_MIND
	target_range = 5
	power_activates_immediately = FALSE
	prefire_message = "Whom will you break?"
	/// How long the derangements last, before resistances
	var/insanity_duration = 3 MINUTES
	/// The target we're staring at
	var/datum/weakref/target_ref

/datum/action/cooldown/vampire/targeted/dementation/total_insanity/Destroy()
	target_ref = null
	return ..()

/datum/action/cooldown/vampire/targeted/dementation/total_insanity/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/carbon/carbon_target = target_atom
	if(carbon_target.has_status_effect(/datum/status_effect/total_insanity))
		owner.balloon_alert(owner, "already broken!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/dementation/total_insanity/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/carbon/carbon_target = target_atom
	target_ref = WEAKREF(carbon_target)
	owner.visible_message(
		span_warning("[owner] stares into [carbon_target]'s eyes, grinning, and doesn't blink."),
		span_notice("You stare into [carbon_target]'s eyes and start pulling."),
		vision_distance = 7,
	)
	to_chat(carbon_target, span_warning("[owner]'s stare goes on far too long, and something behind it starts to pull..."), type = MESSAGE_TYPE_COMBAT)
	owner.balloon_alert(owner, "breaking [carbon_target]...")

	if(!do_after(owner, 3 SECONDS, carbon_target, IGNORE_USER_LOC_CHANGE | IGNORE_TARGET_LOC_CHANGE, extra_checks = CALLBACK(src, PROC_REF(continue_active)), hidden = TRUE))
		deactivate_power()
		return

	carbon_target.apply_status_effect(/datum/status_effect/total_insanity, dementation_duration(carbon_target, insanity_duration, owner), owner)
	log_combat(owner, carbon_target, "drove insane")
	owner.balloon_alert(owner, "broke [carbon_target]!")
	power_activated_sucessfully()

/datum/action/cooldown/vampire/targeted/dementation/total_insanity/continue_active()
	. = ..()
	if(!.)
		return FALSE
	if(!can_use())
		return FALSE
	var/mob/living/carbon/carbon_target = target_ref?.resolve()
	if(!carbon_target || !check_valid_target(carbon_target))
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/dementation/total_insanity/deactivate_power(successful = FALSE)
	. = ..()
	target_ref = null

/datum/status_effect/total_insanity
	id = "total_insanity"
	duration = 3 MINUTES
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = null
	/// The traumas we handed out, so we only take back our own
	var/list/traumas = list()
	/// The vampire who did this
	var/mob/living/caster

/datum/status_effect/total_insanity/on_creation(mob/living/new_owner, set_duration, mob/living/caster)
	if(IS_SAFE_NUM(set_duration))
		duration = set_duration
	src.caster = caster
	return ..()

/datum/status_effect/total_insanity/Destroy()
	. = ..()
	caster = null
	traumas = null

/datum/status_effect/total_insanity/on_apply()
	var/mob/living/carbon/carbon_owner = owner
	if(!istype(carbon_owner))
		return FALSE
	var/list/possible_traumas = list(
		/datum/brain_trauma/mild/stuttering,
		/datum/brain_trauma/mild/speech_impediment,
		/datum/brain_trauma/mild/dumbness,
		/datum/brain_trauma/mild/expressive_aphasia,
		/datum/brain_trauma/mild/mind_echo,
		/datum/brain_trauma/severe/discoordination,
		/datum/brain_trauma/severe/kleptomaniac,
	)
	while(length(possible_traumas) > 0 && length(traumas) < 3)
		var/datum/brain_trauma/trauma = carbon_owner.gain_trauma(pick_n_take(possible_traumas), TRAUMA_RESILIENCE_BASIC)
		if(!QDELETED(trauma))
			traumas += trauma
	carbon_owner.apply_status_effect(/datum/status_effect/haunting, duration)
	to_chat(owner, span_userdanger("The walls come down. Everything you had locked away is loose, and it's loud."), type = MESSAGE_TYPE_WARNING)
	return TRUE

/datum/status_effect/total_insanity/on_remove()
	QDEL_LIST(traumas)
	to_chat(owner, span_notice("The noise in your head drops to something you can live with."))

/datum/status_effect/total_insanity/get_examine_text()
	return span_warning("[owner.p_Their()] eyes won't settle on anything, and [owner.p_they()] keep[owner.p_s()] muttering.")
