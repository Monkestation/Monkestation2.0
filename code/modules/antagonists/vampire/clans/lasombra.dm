/datum/vampire_clan/lasombra
	name = CLAN_LASOMBRA
	description = "Keepers of shadow and ruthless pragmatists, the Lasombra despise weakness and revere mastery above all else.\n\n\
		They seek out stations where nullspace runs thin, reaching through the veil to steal its living dark and shape it to their will. For all their vanity, no mirror will ever return their face, however warm they pretend to be.\n\n\
		Where other Kindred scheme from the throne room, the Lasombra rule from the dark behind it."
	join_icon_state = "lasombra"
	joinable_clan = TRUE
	default_humanity = 7
	join_description = "Proud, vain shadow-thieves who reach into nullspace and pay in blood for the darkness they pull out. No mirror holds their face, however alive they pretend to be."
	discipline_types = list(
		/datum/discipline/dominate,
		/datum/discipline/obtenebration,
		/datum/discipline/potence,
	)

// the regular vampire one gets stripped by blush of life, this one doesn't
/datum/vampire_clan/lasombra/apply_effects(mob/living/body)
	ADD_TRAIT(body, TRAIT_NO_MIRROR_REFLECTION, REF(src))

/datum/vampire_clan/lasombra/remove_effects(mob/living/body)
	REMOVE_TRAIT(body, TRAIT_NO_MIRROR_REFLECTION, REF(src))

/datum/vampire_clan/lasombra/apply_favorite_effects(mob/living/body)
	ADD_TRAIT(body, TRAIT_NO_MIRROR_REFLECTION, REF(src))
	RegisterSignal(body, COMSIG_ATOM_EXAMINE_MORE, PROC_REF(on_favorite_examine_more))

/datum/vampire_clan/lasombra/remove_favorite_effects(mob/living/body)
	REMOVE_TRAIT(body, TRAIT_NO_MIRROR_REFLECTION, REF(src))
	UnregisterSignal(body, COMSIG_ATOM_EXAMINE_MORE)

/datum/vampire_clan/lasombra/proc/on_favorite_examine_more(mob/living/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(get_dist(source, user) > 2)
		return
	var/turf/source_turf = get_turf(source)
	if(source_turf && GET_SIMPLE_LUMCOUNT(source_turf) <= SHADOW_SPECIES_LIGHT_THRESHOLD)
		return
	examine_list += span_warning("[source.p_Their()] shadow doesn't quite match [source.p_them()].")

/datum/vampire_clan/lasombra/favorite_drain_mult(mob/living/body)
	var/turf/body_turf = get_turf(body)
	if(body_turf && GET_SIMPLE_LUMCOUNT(body_turf) > SHADOW_SPECIES_BRIGHT_LIGHT)
		return 2
	return ..()

// empower minion: the master lends up to 3 dots of their own potence
/datum/vampire_clan/lasombra/vassal_brawn_level()
	var/datum/discipline/potence/potence = locate() in vampiredatum.owned_disciplines
	if(!potence)
		return ..()
	return clamp(potence.level - 1, 1, 3)
