/datum/vampire_clan/toreador
	name = CLAN_TOREADOR
	description = "The Toreador are a clan of vampires known for being some of the most beautiful, sensual, seductive, emotional, and glamorous of the Kindred.\n\n\
		They are the source of the legends of vampires who seduce and entice their prey with beauty, love, and sensuality. Famous and infamous as a clan of artists and innovators, they are one of the bastions of the Camarilla, as their very survival depends on the facades of civility and grace on which the sect prides itself.\n\n\
		They are divas by blood, and their humanity and sense of morality may plummet as fast as it rises."
	join_icon_state = "toreador"
	default_humanity = 10
	humanity_change_mult = 2
	joinable_clan = TRUE
	join_description = "Artists, revelers, and idols of high society. Closest to mortal feeling of all Kindred, their humanity swings violently, and they cannot help but stop and stare at beautiful art."
	discipline_types = list(
		/datum/discipline/celerity,
		/datum/discipline/auspex/toreador,
		/datum/discipline/presence,
	)

/datum/vampire_clan/toreador/apply_effects(mob/living/body)
	RegisterSignal(body, COMSIG_LIVING_APPRAISE_ART, PROC_REF(on_appraise_art))

/datum/vampire_clan/toreador/remove_effects(mob/living/body)
	UnregisterSignal(body, COMSIG_LIVING_APPRAISE_ART)

/datum/vampire_clan/toreador/apply_favorite_effects(mob/living/body)
	RegisterSignal(body, COMSIG_LIVING_APPRAISE_ART, PROC_REF(on_appraise_art))

/datum/vampire_clan/toreador/remove_favorite_effects(mob/living/body)
	UnregisterSignal(body, COMSIG_LIVING_APPRAISE_ART)

/datum/vampire_clan/toreador/proc/on_appraise_art(mob/living/source, atom/art_piece)
	SIGNAL_HANDLER
	to_chat(source, span_awe("[art_piece] is so beautiful... you cannot look away."))
	source.face_atom(art_piece) // gotta make sure we're TRULY admiring it lol
	source.apply_status_effect(/datum/status_effect/entranced, 5 SECONDS)
