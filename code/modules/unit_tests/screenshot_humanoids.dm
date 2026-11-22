/// A screenshot test for every humanoid species with a handful of jobs.
/datum/unit_test/screenshot_humanoids

/datum/unit_test/screenshot_humanoids/Run()
	// Test lizards as their own thing so we can get more coverage on their features
	var/mob/living/carbon/human/lizard = allocate(/mob/living/carbon/human/dummy/consistent)
	var/datum/color_palette/generic_colors/located = lizard.dna.color_palettes[/datum/color_palette/generic_colors]
	located.mutant_color = "#099"
	lizard.dna.features[FEATURE_TAIL_LIZARD] = "Light Tiger"
	lizard.dna.features[FEATURE_SNOUT] = "Sharp + Light"
	lizard.dna.features[FEATURE_HORNS] = "Simple"
	lizard.dna.features[FEATURE_FRILLS] = "Aquatic"
	lizard.dna.features[FEATURE_LEGS] = "Normal Legs"
	lizard.set_species(/datum/species/lizard)
	lizard.equipOutfit(/datum/outfit/job/engineer)
	test_screenshot("[/datum/species/lizard]", get_flat_icon_for_all_directions(lizard))

	// let me have this
	var/mob/living/carbon/human/moth = allocate(/mob/living/carbon/human/dummy/consistent)
	moth.dna.features[FEATURE_MOTH_ANTENNAE] = "Firewatch"
	moth.dna.features[FEATURE_MOTH_MARKINGS] = "None"
	moth.dna.features[FEATURE_MOTH_WINGS] = "Firewatch"
	moth.set_species(/datum/species/moth)
	moth.equipOutfit(/datum/outfit/job/cmo, visualsOnly = TRUE)
	test_screenshot("[/datum/species/moth]", get_flat_icon_for_all_directions(moth))

	//MONKESTATION ADDITION START
	var/mob/living/carbon/human/tundramoth = allocate(/mob/living/carbon/human/dummy/consistent)
	tundramoth.dna.features[FEATURE_MOTH_ANTENNAE] = "Tundra"
	tundramoth.dna.features[FEATURE_MOTH_MARKINGS] = "Tundra"
	tundramoth.dna.features[FEATURE_MOTH_WINGS] = "Tundra"
	tundramoth.dna.features["limb_style"] = LIMB_STYLE_TUNDRA
	tundramoth.set_species(/datum/species/moth)
	tundramoth.equipOutfit(/datum/outfit/job/doctor, visualsOnly = TRUE)
	test_screenshot("[/datum/species/moth]_tundra", get_flat_icon_for_all_directions(tundramoth))

	var/mob/living/carbon/human/apid = allocate(/mob/living/carbon/human/dummy/consistent)
	apid.dna.features[FEATURE_APID_ANTENNA] = "Horns"
	apid.dna.features[FEATURE_APID_WINGS] = "Normal" // Just in case someone ever adds more
	apid.set_species(/datum/species/apid)
	apid.equipOutfit(/datum/outfit/job/botanist)
	test_screenshot("[/datum/species/apid]", get_flat_icon_for_all_directions(apid))

	var/mob/living/carbon/human/oni = allocate(/mob/living/carbon/human/dummy/consistent)
	oni.dna.features[FEATURE_ONI_HORNS] = "Oni"
	oni.dna.features[FEATURE_ONI_WINGS] = "Normal"
	oni.dna.features[FEATURE_ONI_TAIL] = "Spade"
	oni.set_species(/datum/species/oni)
	oni.equipOutfit(/datum/outfit/job/atmos)
	test_screenshot("[/datum/species/oni]", get_flat_icon_for_all_directions(oni))
	//MONKESTATION ADDITION END

	// The rest of the species
	for (var/datum/species/species_type as anything in subtypesof(/datum/species) - typesof(/datum/species/moth) - /datum/species/lizard - /datum/species/apid - /datum/species/oni)
		test_screenshot("[species_type]", get_flat_icon_for_all_directions(make_dummy(species_type, /datum/outfit/job/assistant/consistent)))

/datum/unit_test/screenshot_humanoids/proc/make_dummy(species, job_outfit)
	var/mob/living/carbon/human/dummy/consistent/dummy = allocate(/mob/living/carbon/human/dummy/consistent)
	dummy.set_species(species)
	dummy.equipOutfit(job_outfit, visualsOnly = TRUE)
	return dummy
