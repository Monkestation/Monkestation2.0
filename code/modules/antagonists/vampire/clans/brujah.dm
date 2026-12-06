/datum/vampire_clan/brujah
	name = CLAN_BRUJAH
	description = "Mostly independent of the Camarilla's strictures, the Brujah prefer their own councils and street courts.\n\n\
		They are a fallen clan, a people who have slid from warrior-scholars into fierce, argumentative rebels. Yet the embers of discipline and wisdom still glow beneath the rage.\n\n\
		At the same time, many Brujah are pragmatic. They respect competence, reward power, and will accept arrangements that let them keep their autonomy while serving a purpose."
	join_icon_state = "brujah"
	default_humanity = 8
	joinable_clan = TRUE
	antag_hud_icon = "brujah"
	join_description = "Rebels and street-fighters who still carry embers of their lost lineage as warrior-scholars. Long split from the Camarilla, they trust strength and competence over titles. Their Beast wakes at 75 vitae, but their fists stay theirs in a frenzy."
	frenzy_powers_text = "Feed, Trespass, Brash, and Predatory Lunge"
	lunge_leaps = TRUE
	discipline_types = list(
		/datum/discipline/celerity,
		/datum/discipline/potence/brujah,
		/datum/discipline/presence/brujah,
	)

/datum/vampire_clan/brujah/New(datum/antagonist/vampire/owner_datum)
	. = ..()
	vampiredatum.frenzy_threshold = 75

/datum/vampire_clan/brujah/apply_favorite_effects(mob/living/body)
	ADD_TRAIT(body, TRAIT_NOGUNS, REF(src))

/datum/vampire_clan/brujah/remove_favorite_effects(mob/living/body)
	REMOVE_TRAIT(body, TRAIT_NOGUNS, REF(src))

/datum/vampire_clan/brujah/usable_in_frenzy(datum/action/cooldown/vampire/power)
	return istype(power, /datum/action/cooldown/vampire/brawn/brash) || istype(power, /datum/action/cooldown/vampire/targeted/lunge)
