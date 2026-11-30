/datum/discipline/presence
	name = "Presence"
	discipline_explanation = "Presence is the Discipline of supernatural allure and authority, letting Kindred bend attention, draw prey near, or force a room to step back in awe."
	icon_state = "presence"
	level_1 = list(/datum/action/cooldown/vampire/targeted/entrancement)
	level_2 = list(/datum/action/cooldown/vampire/targeted/entrancement, /datum/action/cooldown/vampire/targeted/summon)
	level_3 = list(/datum/action/cooldown/vampire/awe, /datum/action/cooldown/vampire/targeted/entrancement, /datum/action/cooldown/vampire/targeted/summon)
	level_4 = list(/datum/action/cooldown/vampire/awe, /datum/action/cooldown/vampire/targeted/entrancement, /datum/action/cooldown/vampire/targeted/summon, /datum/action/cooldown/vampire/majesty)
	level_5 = null

/datum/discipline/presence/brujah
	level_4 = list(/datum/action/cooldown/vampire/awe, /datum/action/cooldown/vampire/targeted/entrancement, /datum/action/cooldown/vampire/targeted/summon, /datum/action/cooldown/vampire/majesty/dread_presence)
