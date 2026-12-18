/datum/action/cooldown/vampire/voice_of_madness
	name = "Voice of Madness"
	desc = "Speak, and everyone who hears you comes apart."
	button_icon_state = "power_entrancement"
	power_explanation = "Draw a breath for a moment, then speak. Everyone within 7 tiles who can hear you screams, and then either flees from you for 4 seconds, or is driven into a rage and punches whoever is next to them for 4 seconds (you included). Which one is up to chance.\n\
		Deaf people and anyone in earmuffs don't hear it. Mindshields and the Moon's gifts halve the duration. Monster hunters shrug it off.\n\
		It costs a lot of blood, so a Malkavian who shouts too often will starve."
	vampire_power_flags = NONE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 100
	cooldown_time = 60 SECONDS
	shared_cooldown = VAMPIRE_SHARED_COOLDOWN_MIND
	/// How far the voice carries
	var/voice_range = 7
	/// How long the fear or rage lasts, before resistances
	var/madness_duration = 4 SECONDS

/datum/action/cooldown/vampire/voice_of_madness/Activate(atom/target)
	if(currently_active)
		return FALSE
	if(!can_pay_cost() || !can_use())
		return FALSE
	currently_active = TRUE
	INVOKE_ASYNC(src, PROC_REF(speak))
	return TRUE

/datum/action/cooldown/vampire/voice_of_madness/proc/speak()
	owner.visible_message(
		span_warning("[owner]'s eyes roll back and [owner.p_they()] draw[owner.p_s()] a long, shaking breath."),
		span_notice("You draw breath to speak."),
	)
	if(!do_after(owner, 1.5 SECONDS, owner, extra_checks = CALLBACK(src, PROC_REF(continue_active))))
		currently_active = FALSE
		return
	pay_cost()
	StartCooldown()
	currently_active = FALSE

	var/static/list/revelations
	if(!revelations)
		revelations = strings("antagonist_flavor/malkavian_revelations.json", "revelations", "strings")
	owner.say(pick(revelations), spans = list(SPAN_HYPNOPHRASE), forced = "Voice of Madness")
	playsound(owner, 'sound/effects/vampires/mesmerize.ogg', 70, FALSE, pressure_affected = FALSE)

	for(var/mob/living/carbon/hearer in get_hearers_in_view(voice_range, owner) - owner)
		if(HAS_TRAIT(hearer, TRAIT_DEAF) || !dementation_can_affect(hearer))
			continue
		if(IS_MONSTERHUNTER(hearer))
			to_chat(hearer, span_hypnophrase("The voice is loud, and mad, and nothing you haven't heard from inside your own head."), type = MESSAGE_TYPE_INFO)
			continue
		hearer.emote("scream")
		var/hit_duration = dementation_duration(hearer, madness_duration, owner)
		if(prob(50))
			hearer.apply_status_effect(/datum/status_effect/summoned, hit_duration, owner, TRUE)
			to_chat(hearer, span_awe("The voice sends you running from it!"), type = MESSAGE_TYPE_WARNING)
			log_combat(owner, hearer, "drove to flee with Voice of Madness")
			continue
		hearer.apply_status_effect(/datum/status_effect/madness_rage, hit_duration, owner)
		log_combat(owner, hearer, "drove to rage with Voice of Madness")

/// The rage half of Voice of Madness: combat mode on, and every second a punch at whoever is closest.
/datum/status_effect/madness_rage
	id = "madness_rage"
	duration = 4 SECONDS
	tick_interval = 1 SECONDS
	alert_type = null
	/// The vampire whose voice did this
	var/mob/living/caster
	/// So we only turn combat mode back off if we were the ones who turned it on
	var/was_in_combat_mode = FALSE

/datum/status_effect/madness_rage/on_creation(mob/living/new_owner, set_duration, mob/living/caster)
	if(IS_SAFE_NUM(set_duration))
		duration = set_duration
	src.caster = caster
	return ..()

/datum/status_effect/madness_rage/Destroy()
	caster = null
	return ..()

/datum/status_effect/madness_rage/on_apply()
	if(!iscarbon(owner))
		return FALSE
	was_in_combat_mode = !!(owner.istate & ISTATE_HARM)
	owner.set_combat_mode(TRUE)
	to_chat(owner, span_userdanger("You can't think. You can't breathe. Everything near you has to stop!"), type = MESSAGE_TYPE_WARNING)
	return TRUE

/datum/status_effect/madness_rage/on_remove()
	if(!was_in_combat_mode)
		owner.set_combat_mode(FALSE)
	to_chat(owner, span_notice("The red haze drains away, leaving you shaking."))

/datum/status_effect/madness_rage/tick(seconds_between_ticks)
	if(owner.incapacitated(IGNORE_GRAB))
		return
	var/list/adjacent_targets = list()
	for(var/mob/living/candidate in orange(1, owner))
		if(candidate.stat != DEAD)
			adjacent_targets += candidate
	if(length(adjacent_targets))
		var/mob/living/victim = pick(adjacent_targets)
		log_combat(owner, victim, "attacked in a Voice of Madness rage")
		// UnarmedAttack never touches the held item, so nobody gets forced to swing an energy sword
		owner.UnarmedAttack(victim, TRUE, list())
		return
	var/mob/living/nearest
	for(var/mob/living/candidate in oview(7, owner))
		if(candidate.stat == DEAD)
			continue
		if(!nearest || get_dist(owner, candidate) < get_dist(owner, nearest))
			nearest = candidate
	if(nearest)
		owner.Move(get_step(owner, get_dir(owner, nearest)))

/datum/status_effect/madness_rage/get_examine_text()
	return span_danger("[owner.p_They()] look[owner.p_s()] wild-eyed and ready to hit anything that moves!")
