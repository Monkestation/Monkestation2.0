/datum/vampire_clan/ventrue
	name = CLAN_VENTRUE
	description = "The Ventrue have long been one of the proudest lines of vampires. Their members work hard to maintain a reputation for honor, genteel behavior, and leadership.\n\n\
		A sense of noblesse oblige has long pervaded the clan, accompanied by the genuine belief that the Ventrue know what is best for everyone.\n\n\
		They not only consider themselves the oldest clan, but see themselves as the enforcers of tradition and the rightful leaders of Kindred society."
	join_icon_state = "ventrue"
	blood_drink_type = VAMPIRE_DRINK_SNOBBY
	default_humanity = 9
	joinable_clan = TRUE
	join_description = "The de facto sovereigns of the Camarilla. Styling themselves as kings and patrons, they expect obedience and refuse to feed from lesser creatures."
	discipline_types = list(
		/datum/discipline/presence,
		/datum/discipline/dominate,
		/datum/discipline/fortitude,
	)
