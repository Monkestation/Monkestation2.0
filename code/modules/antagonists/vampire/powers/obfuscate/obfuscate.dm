/datum/discipline/obfuscate
	name = "Obfuscate"
	discipline_explanation = "Obfuscate is a Discipline that lets vampires slip from sight, wear borrowed faces, and make mortal minds look right past what they do not want seen."
	icon_state = "obfuscate"

	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/unseen_presence),
		2 = list(/datum/action/cooldown/vampire/unseen_presence/two, /datum/action/cooldown/vampire/targeted/trespass),
		3 = list(/datum/action/cooldown/vampire/unseen_presence/three, /datum/action/cooldown/vampire/targeted/trespass/two),
		4 = list(
			/datum/action/cooldown/vampire/unseen_presence/four,
			/datum/action/cooldown/vampire/targeted/trespass/three,
			/datum/action/cooldown/vampire/mask_of_a_thousand_faces,
		),
	)
	vassal_power = /datum/action/cooldown/vampire/unseen_presence
	favorite_vassal_power = /datum/action/cooldown/vampire/unseen_presence/two
