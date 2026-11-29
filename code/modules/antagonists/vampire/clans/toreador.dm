/datum/vampire_clan/toreador
	name = CLAN_TOREADOR
	description = "The Toreador are a clan of vampires known for being some of the most beautiful, sensual, seductive, emotional, and glamorous of the Kindred.\n\n\
		They are the source of the legends of vampires who seduce and entice their prey with beauty, love, and sensuality. Famous and infamous as a clan of artists and innovators, they are one of the bastions of the Camarilla, as their very survival depends on the facades of civility and grace on which the sect prides itself.\n\n\
		They are divas by blood, and their humanity and sense of morality may plummet as fast as it rises."
	join_icon_state = "toreador"
	blood_drink_type = VAMPIRE_DRINK_SNOBBY
	default_humanity = 10
	joinable_clan = TRUE
	join_description = "Artists, revelers, and idols of high society. Closest to mortal feeling of all Kindred, their humanity swings violently, and they disdain the blood of lesser creatures."
	discipline_types = list(
		/datum/discipline/celerity,
		/datum/discipline/auspex/toreador,
		/datum/discipline/presence,
	)
