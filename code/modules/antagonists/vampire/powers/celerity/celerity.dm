/datum/discipline/celerity
	name = "Celerity"
	discipline_explanation = "Celerity is a Discipline that grants vampires supernatural quickness and reflexes."
	icon_state = "celerity"

	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/targeted/haste),
		2 = list(/datum/action/cooldown/vampire/targeted/haste/two),
		3 = list(/datum/action/cooldown/vampire/targeted/haste/three),
		4 = list(/datum/action/cooldown/vampire/targeted/haste/three, /datum/action/cooldown/vampire/exactitude),
	)
	vassal_power = /datum/action/cooldown/vampire/targeted/haste
	favorite_vassal_power = /datum/action/cooldown/vampire/targeted/haste/two
