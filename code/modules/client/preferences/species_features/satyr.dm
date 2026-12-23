//Satyr Fluff
/datum/preference/choiced/species_feature/satyr_fluff
	savefile_key = "feature_satyr_fluff"
	savefile_identifier = PREFERENCE_CHARACTER
	feature_key = FEATURE_SATYR_FLUFF
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Satyr Fluff"
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/satyr_fluff/icon_for(value)
	var/datum/sprite_accessory/satyr_fluff = SSaccessories.feature_list[FEATURE_SATYR_FLUFF][value]

	if(isnull(satyr_fluff) || satyr_fluff.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(satyr_fluff.icon, "m_satyr_fluff_[satyr_fluff.icon_state]_ADJ")

//Satyr Tail
/datum/preference/choiced/species_feature/satyr_tail
	savefile_key = "feature_satyr_tail"
	savefile_identifier = PREFERENCE_CHARACTER
	feature_key = FEATURE_SATYR_TAIL
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Satyr Tail"
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/satyr_tail/icon_for(value)
	var/datum/sprite_accessory/satyr_tail = SSaccessories.feature_list[FEATURE_SATYR_TAIL][value]

	if(isnull(satyr_tail) || satyr_tail.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(satyr_tail.icon, "m_satyr_tail_[satyr_tail.icon_state]_BEHIND", NORTH)

//Satyr Horns
/datum/preference/choiced/species_feature/satyr_horns
	savefile_key = "feature_satyr_horns"
	savefile_identifier = PREFERENCE_CHARACTER
	feature_key = FEATURE_SATYR_HORNS
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Satyr Horns"
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/satyr_horns/icon_for(value)
	var/datum/sprite_accessory/satyr_horns = SSaccessories.feature_list[FEATURE_SATYR_HORNS][value]

	if(isnull(satyr_horns) || satyr_horns.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(satyr_horns.icon, "m_satyr_horns_[satyr_horns.icon_state]_FRONT")
