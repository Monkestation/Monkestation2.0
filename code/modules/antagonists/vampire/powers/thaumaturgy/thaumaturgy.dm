/datum/discipline/thaumaturgy
	name = "Thaumaturgy"
	discipline_explanation = "Thaumaturgy is the closely guarded blood sorcery of Clan Tremere, shaping vitae into scorching bolts, crimson shields, draining tethers, and curses that boil blood inside mortal veins."
	icon_state = "thaumaturgy"

	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/targeted/bloodbolt),
		2 = list(/datum/action/cooldown/vampire/targeted/bloodbolt, /datum/action/cooldown/vampire/bloodshield),
		3 = list(
			/datum/action/cooldown/vampire/targeted/bloodbolt,
			/datum/action/cooldown/vampire/bloodshield,
			/datum/action/cooldown/vampire/targeted/theft_of_vitae,
		),
		4 = list(
			/datum/action/cooldown/vampire/targeted/bloodbolt,
			/datum/action/cooldown/vampire/bloodshield,
			/datum/action/cooldown/vampire/targeted/theft_of_vitae,
			/datum/action/cooldown/vampire/targeted/cauldron_of_blood,
		),
		5 = list(
			/datum/action/cooldown/vampire/targeted/bloodbolt,
			/datum/action/cooldown/vampire/bloodshield,
			/datum/action/cooldown/vampire/targeted/theft_of_vitae,
			/datum/action/cooldown/vampire/targeted/cauldron_of_blood/two,
		),
	)
