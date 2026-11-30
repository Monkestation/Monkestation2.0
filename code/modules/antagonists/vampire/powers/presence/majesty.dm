/datum/action/cooldown/vampire/majesty
	name = "Majesty"
	desc = "Project an overwhelming aura of authority that causes those around you to involuntarily step back."
	button_icon_state = "power_majesty"
	power_explanation = "Toggle an aura of crushing authority for up to 1 minute.\n\
		Mortals who can see you cannot approach within 3 tiles; anyone closer involuntarily stumbles backward."
	vampire_power_flags = BP_AM_TOGGLE | BP_AM_STATIC_COOLDOWN
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_IN_FRENZY
	vitaecost = 30
	constant_vitaecost = 2
	cooldown_time = 30 SECONDS
	/// The range of the aura in tiles, this is further than the actual effect just so we can hit them with the status effect before they even get close enough.
	var/aura_range = 7
	/// What the aura puts on everyone who can see the vampire.
	var/aura_effect = /datum/status_effect/majesty
	var/deactivate_timer

/datum/action/cooldown/vampire/majesty/activate_power()
	. = ..()
	to_chat(owner, span_notice("You project an overwhelming sense of authority."), type = MESSAGE_TYPE_INFO)
	deactivate_timer = addtimer(CALLBACK(src, PROC_REF(deactivate_power)), 1 MINUTES, TIMER_STOPPABLE)

/datum/action/cooldown/vampire/majesty/deactivate_power()
	. = ..()
	to_chat(owner, span_notice("You withdraw your authoritative presence."), type = MESSAGE_TYPE_INFO)
	if(deactivate_timer)
		deltimer(deactivate_timer)
		deactivate_timer = null

/datum/action/cooldown/vampire/majesty/use_power()
	. = ..()
	for(var/mob/living/victim in oviewers(aura_range, owner))
		if(can_affect(victim))
			victim.apply_status_effect(aura_effect, owner)

/// Checks if this victim can be affected by the majesty aura
/datum/action/cooldown/vampire/majesty/proc/can_affect(mob/living/victim)
	if(!victim.client)
		return FALSE
	if(HAS_SILICON_ACCESS(victim))
		return FALSE
	if(victim.stat != CONSCIOUS)
		return FALSE
	if(victim.is_blind() || victim.is_nearsighted_currently())
		return FALSE
	if(HAS_MIND_TRAIT(victim, TRAIT_VAMPIRE_ALIGNED) || IS_CURATOR(victim) || HAS_MIND_TRAIT(victim, TRAIT_UNCONVERTABLE))
		return FALSE
	return TRUE

/// Status effect for being affected by Majesty
/datum/status_effect/majesty
	id = "majesty"
	status_type = STATUS_EFFECT_REFRESH
	duration = 10 SECONDS
	tick_interval = 0.2 SECONDS
	processing_speed = STATUS_EFFECT_PRIORITY
	alert_type = null
	/// The vampire projecting the aura
	var/mob/living/source_vampire
	/// The range at which the effect triggers
	var/trigger_range = 3
	COOLDOWN_DECLARE(message_cooldown)

/datum/status_effect/majesty/on_creation(mob/living/new_owner, mob/living/vampire)
	source_vampire = vampire
	return ..()

/datum/status_effect/majesty/Destroy()
	source_vampire = null
	return ..()

/datum/status_effect/majesty/on_apply()
	if(!iscarbon(owner))
		return FALSE
	return TRUE

/datum/status_effect/majesty/tick(seconds_between_ticks)
	if(QDELETED(source_vampire) || source_vampire.stat == DEAD)
		qdel(src)
		return

	if(owner.incapacitated(IGNORE_RESTRAINTS))
		return

	// Only check if we're within range of the vampire
	if(get_dist(owner, source_vampire) > trigger_range)
		return

	// Step away from the vampire
	if(owner.body_position == STANDING_UP)
		var/away_dir = get_dir(source_vampire.loc, owner.loc)
		var/turf/retreat_turf = get_step(owner.loc, away_dir)
		// Make sure we're not stepping into the vampire or into a wall
		if(retreat_turf && !retreat_turf.is_blocked_turf())
			if(COOLDOWN_FINISHED(src, message_cooldown))
				COOLDOWN_START(src, message_cooldown, 3 SECONDS)
				owner.visible_message(span_warning("[owner] takes a hurried step back."), span_awe("You cannot bring yourself to step any closer to [source_vampire]..."))
			owner.Move(retreat_turf, away_dir)

/datum/status_effect/majesty/get_examine_text()
	return span_warning("[owner.p_They()] seem[owner.p_s()] intimidated.")

/// The Brujah take on Majesty. Keeps people in punching range instead of shoving them out of it.
/datum/action/cooldown/vampire/majesty/dread_presence
	name = "Dread Presence"
	desc = "Project a crushing aura that saps the strength from the legs of anyone who tries to get away from you."
	power_explanation = "Toggle a dreadful aura for up to 1 minute.\n\
		Mortals who can see you within 4 tiles move slower, and their knees buckle, draining their stamina, whenever they try to back away from you."
	aura_effect = /datum/status_effect/majesty/dread_presence

/datum/status_effect/majesty/dread_presence
	id = "dread_presence"
	trigger_range = 4
	/// Distance to the vampire at the last tick, so we can tell when they're backing off.
	var/last_distance
	/// Whether the slowdown is on right now.
	var/slowed = FALSE

/datum/status_effect/majesty/dread_presence/on_remove()
	if(slowed)
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/dread_presence)

/datum/status_effect/majesty/dread_presence/tick(seconds_between_ticks)
	if(QDELETED(source_vampire) || source_vampire.stat == DEAD)
		qdel(src)
		return

	var/distance = get_dist(owner, source_vampire)
	var/in_range = distance <= trigger_range
	if(in_range && !slowed)
		owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/dread_presence)
		slowed = TRUE
	else if(!in_range && slowed)
		owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/dread_presence)
		slowed = FALSE

	var/backing_off = !isnull(last_distance) && distance > last_distance
	last_distance = distance
	if(!in_range || !backing_off || owner.incapacitated(IGNORE_RESTRAINTS) || owner.body_position != STANDING_UP)
		return
	if(!COOLDOWN_FINISHED(src, message_cooldown) || !owner.stamina || owner.stamina.loss > (STAMINA_MAX / 2))
		return

	COOLDOWN_START(src, message_cooldown, 3 SECONDS)
	owner.balloon_alert(owner, "your knees buckle...")
	owner.visible_message(span_warning("[owner]'s knees buckle as [owner.p_they()] attempt[owner.p_s()] to back away."), span_awe("Your knees buckle as you try to get away from [source_vampire]..."))
	owner.stamina.adjust_to(-rand(20, 40), 10)
	owner.stamina.pause(STAMINA_REGEN_TIME * 2)

/datum/status_effect/majesty/dread_presence/get_examine_text()
	return span_warning("[owner.p_They()] look[owner.p_s()] weak-kneed and unable to look away.")

/datum/movespeed_modifier/status_effect/dread_presence
	multiplicative_slowdown = 1
