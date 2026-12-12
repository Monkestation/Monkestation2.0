/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos
	name = "Eyes of Chaos"
	desc = "Read the patterns in a mortal's madness. The answers come as riddles."
	button_icon_state = "power_entrancement"
	power_explanation = "Click a mortal within 7 tiles and study them for 3 seconds. It fails if either of you moves out of sight.\n\
		You are told, in riddles, which broken things are in their head: stubborn derangements, a hypnotic phrase, visions, cravings.\n\
		You may also get an omen. An omen is never proof of anything. Each one has several possible causes, and some of them are completely innocent.\n\
		You can only read the same person once every 5 minutes. Monster hunters can be read like anyone else."
	vitaecost = 30
	cooldown_time = 30 SECONDS
	madness = FALSE
	power_activates_immediately = FALSE
	prefire_message = "Whose patterns will you read?"
	/// The target we're studying
	var/datum/weakref/target_ref
	/// How long before the same person can be read again
	var/reread_delay = 5 MINUTES
	/// REF of a target -> world.time we last read them
	var/list/last_reads = list()

/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/Destroy()
	target_ref = null
	last_reads = null
	return ..()

/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	var/last_read = last_reads[REF(target_atom)]
	if(last_read && world.time < last_read + reread_delay)
		owner.balloon_alert(owner, "already read them recently!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/carbon/carbon_target = target_atom
	target_ref = WEAKREF(carbon_target)
	owner.balloon_alert(owner, "reading [carbon_target]...")

	if(!do_after(owner, 3 SECONDS, carbon_target, IGNORE_USER_LOC_CHANGE | IGNORE_TARGET_LOC_CHANGE, extra_checks = CALLBACK(src, PROC_REF(continue_active)), hidden = TRUE))
		deactivate_power()
		return

	last_reads[REF(carbon_target)] = world.time
	var/list/readings = read_madness(carbon_target) + read_omens(carbon_target)
	if(!length(readings))
		readings += "[carbon_target]'s pattern is plain. Disappointingly sane."
	to_chat(owner, span_hypnophrase("You read [carbon_target]'s pattern:"), type = MESSAGE_TYPE_INFO)
	for(var/reading in readings)
		to_chat(owner, span_hypnophrase("- [reading]"), type = MESSAGE_TYPE_INFO)
	log_combat(owner, carbon_target, "read the madness of")
	power_activated_sucessfully()

/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/continue_active()
	. = ..()
	if(!.)
		return FALSE
	if(!can_use())
		return FALSE
	var/mob/living/carbon/carbon_target = target_ref?.resolve()
	if(!carbon_target || !check_valid_target(carbon_target))
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/deactivate_power(successful = FALSE)
	. = ..()
	target_ref = null

/// The plain-ish readings: the damage that is really in there.
/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/proc/read_madness(mob/living/carbon/target)
	. = list()
	for(var/datum/brain_trauma/trauma as anything in target.get_traumas())
		if(istype(trauma, /datum/brain_trauma/hypnosis))
			var/datum/brain_trauma/hypnosis/hypnosis = trauma
			. += "a word is stitched under [target.p_their()] tongue: \"[hypnosis.hypnotic_phrase]\""
		else if(istype(trauma, /datum/brain_trauma/severe))
			. += "a wound in [target.p_their()] mind that never closed"
		else if(istype(trauma, /datum/brain_trauma/mild))
			. += "a loose thought rattling around behind [target.p_their()] eyes"
	if(target.has_status_effect(/datum/status_effect/hallucination) || target.has_status_effect(/datum/status_effect/haunting))
		. += "[target.p_they()] [target.p_are()] watching things that aren't in the room"
	if(length(target.mind?.active_addictions))
		. += "something hungry sits at the back of [target.p_their()] mind, waiting to be fed"

/// The vague readings. Every omen has antag causes and innocent ones, so none proves anything on its own.
/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/proc/read_omens(mob/living/carbon/target)
	var/static/list/controlled_antags = list(
		/datum/antagonist/cult,
		/datum/antagonist/rev,
		/datum/antagonist/brainwashed,
		/datum/antagonist/thrall_darkspawn,
		/datum/antagonist/vassal,
		/datum/antagonist/vampire_thrall,
	)
	var/static/list/purposeful_antags = list(
		/datum/antagonist/traitor,
		/datum/antagonist/brother,
		/datum/antagonist/nukeop,
		/datum/antagonist/obsessed,
		/datum/antagonist/monsterhunter,
	)
	var/static/list/otherworldly_antags = list(
		/datum/antagonist/changeling,
		/datum/antagonist/heretic,
		/datum/antagonist/heretic_monster,
		/datum/antagonist/darkspawn,
		/datum/antagonist/nightmare,
		/datum/antagonist/wizard,
		/datum/antagonist/wizard_minion,
	)
	. = list()
	if(target.mind.has_antag_datum_in_list(controlled_antags) || HAS_TRAIT_NOT_FROM(target, TRAIT_MINDSHIELD, NANITES_TRAIT))
		. += "half [target.p_their()] choices arrive already signed in another hand"
	if(target.mind.has_antag_datum_in_list(purposeful_antags) || carries_hidden_weapon(target))
		. += "[target.p_their()] calm is just a cloth draped over something jagged"
	if(target.mind.has_antag_datum_in_list(otherworldly_antags) || target.has_trauma_type(/datum/brain_trauma/special) || target.mob_mood?.sanity_level >= SANITY_LEVEL_CRAZY)
		. += "a quiet room inside [target.p_their()] skull already has a tenant"

/// Guns and blades in the bag or pockets, the places a look at them wouldn't show.
/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos/proc/carries_hidden_weapon(mob/living/carbon/target)
	for(var/slot in list(ITEM_SLOT_BACK, ITEM_SLOT_LPOCKET, ITEM_SLOT_RPOCKET))
		var/obj/item/container = target.get_item_by_slot(slot)
		if(!container)
			continue
		for(var/obj/item/thing in container.get_all_contents())
			if(thing == container && slot == ITEM_SLOT_BACK)
				continue
			if(isgun(thing) || thing.get_sharpness())
				return TRUE
	return FALSE
