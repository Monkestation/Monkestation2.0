#define REVELATION_MIN_COOLDOWN	20 SECONDS
#define REVELATION_MAX_COOLDOWN	1 MINUTES

/datum/vampire_clan/malkavian
	name = CLAN_MALKAVIAN
	description = "Malkavians are the brood of Malkav and one of the great vampiric clans. They are deranged vampires, afflicted with the insanity of their Antediluvian progenitor.\n\n\
		Members of the clan have assumed the roles of seers and oracles among Kindred and kine, eerie figures bound by strange compulsions and the ability to perceive what others cannot.\n\n\
		They are also notorious pranksters whose 'jokes' range from silly to sadistic. Against all odds, however, the children of Malkav are among the oldest surviving vampiric lineages.\n\n\
		A Malkavian sees through walls, suffers permanent hallucinations, and can step through Phobetor tears. Their prophecies burst out at random, and only Blush of Life keeps them quiet."
	join_icon_state = "malkavian"
	joinable_clan = TRUE
	default_humanity = 8
	join_description = "Shattered seers plagued by visions and fractured speech, privy to truths no sane mind can bear. They slip through Phobetor tears, rifts in space only they can see, and their sight pierces walls. Their prophecies spill out unbidden, unless Blush of Life holds their tongue."
	discipline_types = list(
		/datum/discipline/auspex/malkavian,
		/datum/discipline/obfuscate,
		/datum/discipline/dementation,
	)

	COOLDOWN_DECLARE(revelation_cooldown)
	/// The fear our favorite vassal was given, kept so we only cure that one and not a phobia they chose themselves.
	var/datum/brain_trauma/mild/phobia/favorite_phobia

/datum/vampire_clan/malkavian/Destroy(force)
	favorite_phobia = null
	return ..()

/datum/vampire_clan/malkavian/New(datum/antagonist/vampire/owner_datum)
	. = ..()
	vampiredatum.owner.current.playsound_local(get_turf(vampiredatum.owner.current), 'sound/music/antag/creepalert.ogg', 80, FALSE, pressure_affected = FALSE, use_reverb = FALSE)
	to_chat(vampiredatum.owner.current, span_hypnophrase("Welcome, childe of Malkav..."))

/datum/vampire_clan/malkavian/apply_effects(mob/living/body)
	if(iscarbon(body))
		var/mob/living/carbon/carbon_body = body
		carbon_body.gain_trauma(/datum/brain_trauma/mild/hallucinations, TRAUMA_RESILIENCE_ABSOLUTE)
		carbon_body.gain_trauma(/datum/brain_trauma/special/bluespace_prophet/phobetor, TRAUMA_RESILIENCE_ABSOLUTE)

	ADD_TRAIT(body, TRAIT_XRAY_VISION, TRAIT_VAMPIRE)
	body.update_sight()

/datum/vampire_clan/malkavian/remove_effects(mob/living/body)
	if(iscarbon(body))
		var/mob/living/carbon/carbon_body = body
		carbon_body.cure_trauma_type(/datum/brain_trauma/mild/hallucinations, TRAUMA_RESILIENCE_ABSOLUTE)
		carbon_body.cure_trauma_type(/datum/brain_trauma/special/bluespace_prophet/phobetor, TRAUMA_RESILIENCE_ABSOLUTE)

	REMOVE_TRAIT(body, TRAIT_XRAY_VISION, TRAIT_VAMPIRE)
	body.update_sight()

/datum/vampire_clan/malkavian/apply_favorite_effects(mob/living/body)
	if(iscarbon(body))
		var/mob/living/carbon/carbon_body = body
		favorite_phobia = carbon_body.gain_trauma(/datum/brain_trauma/mild/phobia, TRAUMA_RESILIENCE_ABSOLUTE)

/datum/vampire_clan/malkavian/remove_favorite_effects(mob/living/body)
	QDEL_NULL(favorite_phobia)

/datum/vampire_clan/malkavian/handle_clan_life()
	. = ..()
	var/mob/living/living_vampire = vampiredatum.owner.current
	if(!COOLDOWN_FINISHED(src, revelation_cooldown) || HAS_TRAIT(living_vampire, TRAIT_BLUSH_OF_LIFE) || living_vampire.stat != CONSCIOUS)
		return

	if(prob(15))
		var/message = pick(strings("antagonist_flavor/malkavian_revelations.json", "revelations", "strings"))
		INVOKE_ASYNC(living_vampire, TYPE_PROC_REF(/atom/movable, say), message, , , , , , "Malkavian Revelation")
		COOLDOWN_START(src, revelation_cooldown, rand(REVELATION_MIN_COOLDOWN, REVELATION_MAX_COOLDOWN))

/datum/vampire_clan/malkavian/on_exit_torpor()
	var/mob/living/carbon/carbon_vampire = vampiredatum.owner.current
	if(istype(carbon_vampire))
		carbon_vampire.gain_trauma(/datum/brain_trauma/mild/hallucinations, TRAUMA_RESILIENCE_ABSOLUTE)
		carbon_vampire.gain_trauma(/datum/brain_trauma/special/bluespace_prophet/phobetor, TRAUMA_RESILIENCE_ABSOLUTE)

/datum/vampire_clan/malkavian/auspex_read_extras(mob/living/target, list/lines)
	for(var/category in target.mob_mood?.mood_events)
		var/datum/mood_event/event = target.mob_mood.mood_events[category]
		if(event.description)
			lines += span_hypnophrase(event.description)
	if(IS_VASSAL(target) || target.has_status_effect(/datum/status_effect/blood_bond))
		lines += span_hypnophrase("[target.p_They()] [target.p_have()] tasted vampire blood.")

#undef REVELATION_MAX_COOLDOWN
#undef REVELATION_MIN_COOLDOWN
