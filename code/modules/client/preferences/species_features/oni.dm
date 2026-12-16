//Oni Tail
/datum/preference/choiced/species_feature/oni_tail
	savefile_key = "feature_oni_tail"
	savefile_identifier = PREFERENCE_CHARACTER
	feature_key = FEATURE_ONI_TAIL
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Oni Tail"
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/oni_tail/icon_for(value)
	var/datum/sprite_accessory/oni_tail = SSaccessories.feature_list[FEATURE_ONI_TAIL][value]

	if(isnull(oni_tail) || oni_tail.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(oni_tail.icon, "m_oni_tail_[oni_tail.icon_state]_BEHIND")

//Oni Wings
/datum/preference/choiced/species_feature/oni_wings
	savefile_key = "feature_oni_wings"
	savefile_identifier = PREFERENCE_CHARACTER
	feature_key = FEATURE_ONI_WINGS
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Oni Wings"
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/oni_wings/icon_for(value)
	var/datum/sprite_accessory/oni_wings = SSaccessories.feature_list[FEATURE_ONI_WINGS][value]

	if(isnull(oni_wings) || oni_wings.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(oni_wings.icon, "m_oni_wings_[oni_wings.icon_state]_BEHIND")

//Oni Horns
/datum/preference/choiced/species_feature/oni_horns
	savefile_key = "feature_oni_horns"
	savefile_identifier = PREFERENCE_CHARACTER
	feature_key = FEATURE_ONI_HORNS
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Oni Horns"
	should_generate_icons = TRUE

/datum/preference/choiced/species_feature/oni_horns/icon_for(value)
	var/datum/sprite_accessory/oni_horns = SSaccessories.feature_list[FEATURE_ONI_HORNS][value]

	if(isnull(oni_horns) || oni_horns.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(oni_horns.icon, "m_oni_horns_[oni_horns.icon_state]_FRONT")
