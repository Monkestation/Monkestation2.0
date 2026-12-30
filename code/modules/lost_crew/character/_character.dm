/// Datum for controlling the base character, such as species, scarring, styles, augments etc
/datum/corpse_character
	/// Species type to spawn with
	var/datum/species/species_type = /datum/species/human

/datum/corpse_character/proc/apply_character(mob/living/carbon/human/fashionable_corpse, list/saved_objects, list/recovered_items, list/datum/callback/on_revive_and_player_occupancy)
	fashionable_corpse.set_species(species_type)
	fashionable_corpse.fully_replace_character_name(fashionable_corpse.real_name, fashionable_corpse.dna.species.random_name(fashionable_corpse.gender, TRUE, TRUE))

/// Not really all roundstart species, but plasmaman is a bit too flamboyant and felinids don't exist on monke cuz of the anime trait
/datum/corpse_character/mostly_roundstart
	var/list/possible_species = list(
		/datum/species/human = 10,
		/datum/species/lizard = 2,
		/datum/species/ethereal = 1,
		/datum/species/moth = 1,
		)

/datum/corpse_character/mostly_roundstart/apply_character(mob/living/carbon/human/fashionable_corpse, list/saved_objects, list/recovered_items, list/datum/callback/on_revive_and_player_occupancy)
	species_type = pick_weight(possible_species)
	..()

/datum/corpse_character/human
	species_type = /datum/species/human

/datum/corpse_character/lustrous
	species_type = /datum/species/ethereal/lustrous

/datum/corpse_character/silverscale
	species_type = /datum/species/lizard/silverscale

/datum/corpse_character/android
	species_type = /datum/species/android

/datum/corpse_character/high_functioning_zombie
	species_type = /datum/species/zombie

/datum/corpse_character/pod
	species_type = /datum/species/pod

/datum/corpse_character/pod/apply_character(mob/living/carbon/human/fashionable_corpse, list/saved_objects, list/recovered_items, list/datum/callback/on_revive_and_player_occupancy)
	. = ..()

	recovered_items += new /obj/item/plant_analyzer () //needed to properly healthscan them
