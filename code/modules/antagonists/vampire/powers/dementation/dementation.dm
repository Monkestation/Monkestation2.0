/datum/discipline/dementation
	name = "Dementation"
	discipline_explanation = "Dementation is the Discipline of madness. It doesn't plant lunacy in a mind so much as throw open the doors to whatever was already locked inside.\n\
		The Malkavians are its masters, and the rest of the Kindred pretend not to be afraid of that."
	icon_state = "dementation"

	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/targeted/dementation/passion),
		2 = list(/datum/action/cooldown/vampire/targeted/dementation/passion, /datum/action/cooldown/vampire/targeted/dementation/the_haunting),
		3 = list(
			/datum/action/cooldown/vampire/targeted/dementation/passion,
			/datum/action/cooldown/vampire/targeted/dementation/the_haunting,
			/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos,
		),
		4 = list(
			/datum/action/cooldown/vampire/targeted/dementation/passion,
			/datum/action/cooldown/vampire/targeted/dementation/the_haunting,
			/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos,
			/datum/action/cooldown/vampire/voice_of_madness,
		),
		5 = list(
			/datum/action/cooldown/vampire/targeted/dementation/passion,
			/datum/action/cooldown/vampire/targeted/dementation/the_haunting,
			/datum/action/cooldown/vampire/targeted/dementation/eyes_of_chaos,
			/datum/action/cooldown/vampire/voice_of_madness,
			/datum/action/cooldown/vampire/targeted/dementation/total_insanity,
		),
	)

/// Whether a mind power from Dementation can touch this mob at all. Silent, callers say why.
/proc/dementation_can_affect(mob/living/target)
	if(!iscarbon(target) || !target.mind || target.stat != CONSCIOUS)
		return FALSE
	if(HAS_MIND_TRAIT(target, TRAIT_VAMPIRE_ALIGNED) || HAS_MIND_TRAIT(target, TRAIT_UNCONVERTABLE) || IS_CURATOR(target))
		return FALSE
	return TRUE

/// Scales a madness duration down for minds that already resist: mindshields and the moon path both halve it.
/proc/dementation_duration(mob/living/target, base_duration, mob/living/caster)
	if(HAS_TRAIT_NOT_FROM(target, TRAIT_MINDSHIELD, NANITES_TRAIT))
		base_duration /= 2
	if(target.has_status_effect(/datum/status_effect/heretic_passive/moon))
		base_duration /= 2
		if(caster)
			to_chat(caster, span_hypnophrase("[target]'s mind was already cracked open long before you got there."), type = MESSAGE_TYPE_INFO)
	return base_duration

/// What a vampire is told when they reach for a monster hunter's mind.
/proc/dementation_hunter_line(mob/living/caster, mob/living/hunter)
	caster.balloon_alert(caster, "nothing left to break!")
	to_chat(caster, span_hypnophrase("You reach for [hunter]'s mind and find the teacups already cracked and laughing."), type = MESSAGE_TYPE_WARNING)

/// Shared base for the targeted Dementation powers.
/datum/action/cooldown/vampire/targeted/dementation
	vampire_power_flags = NONE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	target_range = 7
	/// Madness powers can't touch monster hunters. Eyes of Chaos only reads, so it can.
	var/madness = TRUE

/datum/action/cooldown/vampire/targeted/dementation/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	var/mob/living/living_target = target_atom
	if(!dementation_can_affect(living_target))
		owner.balloon_alert(owner, "mind out of reach!")
		return FALSE
	if(madness && IS_MONSTERHUNTER(living_target))
		dementation_hunter_line(owner, living_target)
		return FALSE
	return TRUE

/// The whisper every madness power starts with, so bystanders get a tell.
/datum/action/cooldown/vampire/targeted/dementation/proc/whisper_to(mob/living/carbon/target)
	owner.visible_message(
		span_warning("[owner] leans toward [target] and whispers something unpleasant."),
		span_notice("You lean toward [target] and whisper."),
		vision_distance = 7,
	)
