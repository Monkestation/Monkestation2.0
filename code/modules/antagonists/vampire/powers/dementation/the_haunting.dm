/datum/action/cooldown/vampire/targeted/dementation/the_haunting
	name = "The Haunting"
	desc = "Flood a mortal's senses with things that aren't there."
	button_icon_state = "power_entrancement"
	power_explanation = "Click a conscious mortal within 7 tiles. Everyone nearby sees you whisper to them.\n\
		For 3 minutes they see, hear and feel things that aren't there, but only while nobody else is near them. The visions never stun or hold them, they only make their word worth less.\n\
		Mindshields and the Moon's gifts halve the duration. Monster hunters have no mind left to haunt."
	vitaecost = 40
	cooldown_time = 45 SECONDS
	prefire_message = "Whose senses will you turn on them?"
	/// How long the haunting lasts, before resistances
	var/haunt_duration = 3 MINUTES

/datum/action/cooldown/vampire/targeted/dementation/the_haunting/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/carbon/carbon_target = target_atom
	if(carbon_target.has_status_effect(/datum/status_effect/haunting))
		owner.balloon_alert(owner, "already haunted!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/dementation/the_haunting/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/carbon/carbon_target = target_atom
	whisper_to(carbon_target)
	carbon_target.apply_status_effect(/datum/status_effect/haunting, dementation_duration(carbon_target, haunt_duration, owner))
	log_combat(owner, carbon_target, "haunted")
	to_chat(carbon_target, span_hypnophrase("Something brushes the back of your mind, and the quiet doesn't feel empty anymore..."), type = MESSAGE_TYPE_WARNING)
	carbon_target.playsound_local(null, 'sound/effects/vampires/mesmerize.ogg', 40, FALSE, pressure_affected = FALSE)

/datum/status_effect/haunting
	id = "haunting"
	status_type = STATUS_EFFECT_REFRESH
	duration = 3 MINUTES
	tick_interval = 1 SECONDS
	alert_type = null
	COOLDOWN_DECLARE(next_visitation)

/datum/status_effect/haunting/on_creation(mob/living/new_owner, set_duration)
	if(IS_SAFE_NUM(set_duration))
		duration = set_duration
	return ..()

/datum/status_effect/haunting/on_apply()
	return iscarbon(owner)

/datum/status_effect/haunting/tick(seconds_between_ticks)
	if(owner.stat != CONSCIOUS || !COOLDOWN_FINISHED(src, next_visitation))
		return
	for(var/mob/living/company in oview(3, owner))
		if(company.stat == CONSCIOUS && company.mind && !company.client?.is_afk())
			return
	COOLDOWN_START(src, next_visitation, rand(15 SECONDS, 30 SECONDS))
	var/static/list/visitations = list(
		/datum/hallucination/body/ghost,
		/datum/hallucination/body/husk,
		/datum/hallucination/body/staticguy,
		/datum/hallucination/fake_sound/weird/creepy,
		/datum/hallucination/fake_sound/weird/laugher,
		/datum/hallucination/fake_sound/weird/phone,
		/datum/hallucination/fake_sound/weird/curse_sound,
		/datum/hallucination/message,
	)
	owner.cause_hallucination(pick(visitations), "the haunting")
