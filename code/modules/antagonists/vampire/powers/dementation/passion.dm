/datum/action/cooldown/vampire/targeted/dementation/passion
	name = "Passion"
	desc = "Whisper into a mortal's feelings and drag whatever is already there out into the open."
	button_icon_state = "power_entrancement"
	power_explanation = "Click a conscious mortal within 7 tiles. Everyone nearby sees you whisper to them.\n\
		You can't choose the emotion, only push the one that is already there. A calm or happy target is overcome by fits of laughter for 15 seconds and feels better for a while. A sad target sobs and stammers instead, and feels worse for a while.\n\
		The fit is only a fit: they can still walk, fight and act. Mindshields and the Moon's gifts halve the duration. Monster hunters have no feelings left for you to move."
	vitaecost = 20
	cooldown_time = 20 SECONDS
	prefire_message = "Whose feelings will you stir?"
	/// How long the fit lasts, before resistances
	var/fit_duration = 15 SECONDS

/datum/action/cooldown/vampire/targeted/dementation/passion/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/carbon/carbon_target = target_atom
	if(carbon_target.has_status_effect(/datum/status_effect/passion_fit))
		owner.balloon_alert(owner, "already swept up!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/dementation/passion/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/carbon/carbon_target = target_atom
	whisper_to(carbon_target)
	var/sorrowful = carbon_target.mob_mood && carbon_target.mob_mood.mood_level <= MOOD_LEVEL_SAD1
	carbon_target.apply_status_effect(/datum/status_effect/passion_fit, dementation_duration(carbon_target, fit_duration, owner), sorrowful)
	log_combat(owner, carbon_target, "stirred the emotions of")
	to_chat(carbon_target, span_hypnophrase("A voice at your ear leans on what you were already feeling..."), type = MESSAGE_TYPE_WARNING)
	carbon_target.playsound_local(null, 'sound/effects/vampires/mesmerize.ogg', 40, FALSE, pressure_affected = FALSE)

/datum/status_effect/passion_fit
	id = "passion_fit"
	tick_interval = 3 SECONDS
	alert_type = null
	/// Sobbing instead of laughing
	var/sorrowful = FALSE

/datum/status_effect/passion_fit/on_creation(mob/living/new_owner, set_duration, sorrowful = FALSE)
	if(IS_SAFE_NUM(set_duration))
		duration = set_duration
	src.sorrowful = sorrowful
	return ..()

/datum/status_effect/passion_fit/on_apply()
	if(!iscarbon(owner))
		return FALSE
	owner.add_mood_event("passion_fit", sorrowful ? /datum/mood_event/passion_sorrow : /datum/mood_event/passion_joy)
	return TRUE

/datum/status_effect/passion_fit/tick(seconds_between_ticks)
	if(owner.stat != CONSCIOUS)
		return
	if(sorrowful)
		owner.emote("cry")
		owner.adjust_stutter_up_to(3 SECONDS, 6 SECONDS)
		return
	owner.emote("laugh")

/datum/status_effect/passion_fit/get_examine_text()
	return span_warning("[owner.p_They()] [owner.p_are()] [sorrowful ? "overcome with sorrow" : "caught in fits of laughter"].")
