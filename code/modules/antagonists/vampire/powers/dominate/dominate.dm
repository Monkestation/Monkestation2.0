/datum/discipline/dominate
	name = "Dominate"
	discipline_explanation = "Dominate is a Discipline that overwhelms another person's mind with the vampire's will, forcing victims to think or act according to the vampire's decree."
	icon_state = "dominate"

	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/targeted/mesmerize),
		2 = list(/datum/action/cooldown/vampire/targeted/mesmerize/two),
		3 = list(/datum/action/cooldown/vampire/targeted/mesmerize/three),
		4 = list(/datum/action/cooldown/vampire/targeted/mesmerize/four),
	)
