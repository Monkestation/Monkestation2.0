/datum/vampire_clan/brujah
	name = CLAN_BRUJAH
	description = "Mostly independent of the Camarilla's strictures, the Brujah prefer their own councils and street courts.<br>\
		They are a fallen clan, a people who have slid from warrior-scholars into fierce, argumentative rebels. Yet the embers of discipline and wisdom still glow beneath the rage.<br><br>\
		At the same time, many Brujah are pragmatic. They respect competence, reward power, and will accept arrangements that let them keep their autonomy while serving a purpose."
	join_icon_state = "brujah"
	default_humanity = 8
	joinable_clan = TRUE
	antag_hud_icon = "brujah"
	join_description = "A clan now, of mostly rebels. Though some still show fragments of their lost lineage of warrior-poets. They are long split from the Camarilla, and often form their own groups."
	discipline_types = list(
		/datum/discipline/celerity,
		/datum/discipline/potence/brujah,
		/datum/discipline/presence,
	)
