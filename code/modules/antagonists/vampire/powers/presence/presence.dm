/datum/discipline/presence
	name = "Presence"
	discipline_explanation = "Presence is the Discipline of supernatural allure and authority, letting Kindred bend attention, draw prey near, or force a room to step back in awe."
	icon_state = "presence"
	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/targeted/entrancement),
		2 = list(/datum/action/cooldown/vampire/targeted/entrancement, /datum/action/cooldown/vampire/targeted/summon),
		3 = list(
			/datum/action/cooldown/vampire/awe,
			/datum/action/cooldown/vampire/targeted/entrancement,
			/datum/action/cooldown/vampire/targeted/summon,
		),
		4 = list(
			/datum/action/cooldown/vampire/awe,
			/datum/action/cooldown/vampire/targeted/entrancement,
			/datum/action/cooldown/vampire/targeted/summon,
			/datum/action/cooldown/vampire/majesty,
		),
	)
	vassal_power = /datum/action/cooldown/vampire/targeted/entrancement
	favorite_vassal_power = /datum/action/cooldown/vampire/targeted/summon

/datum/discipline/presence/brujah
	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/targeted/entrancement),
		2 = list(/datum/action/cooldown/vampire/targeted/entrancement, /datum/action/cooldown/vampire/targeted/summon),
		3 = list(
			/datum/action/cooldown/vampire/awe,
			/datum/action/cooldown/vampire/targeted/entrancement,
			/datum/action/cooldown/vampire/targeted/summon,
		),
		4 = list(
			/datum/action/cooldown/vampire/awe,
			/datum/action/cooldown/vampire/targeted/entrancement,
			/datum/action/cooldown/vampire/targeted/summon,
			/datum/action/cooldown/vampire/majesty/dread_presence,
		),
	)
