/datum/vampire_clan/ventrue
	name = CLAN_VENTRUE
	description = "The Ventrue have long been one of the proudest lines of vampires. Its members work hard to maintain a reputation for honor, genteel behavior, and leadership.<br><br>\
		A sense of noblesse oblige has long pervaded the clan, accompanied by the genuine belief that the Ventrue know what is best for everyone.<br><br>\
		They not only consider themselves the oldest clan, but see themselves as the enforcers of tradition and the rightful leaders of Kindred society. "
	join_icon_state = "ventrue"
	blood_drink_type = VAMPIRE_DRINK_SNOBBY
	default_humanity = 9
	joinable_clan = TRUE
	join_description = "The Ventrue are the de-facto leaders of the Camarilla. They style themselves as kings and emperors, often inhabiting positions of power."
	discipline_types = list(
		/datum/discipline/presence,
		/datum/discipline/dominate,
		/datum/discipline/fortitude,
	)
