/datum/preference/choiced/species_feature/shadekin_tail
	savefile_key = "feature_shadekin_tail"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Tail"
	should_generate_icons = TRUE
	relevant_external_organ = /obj/item/organ/external/tail/shadekin

/datum/preference/choiced/species_feature/shadekin_tail/icon_for(value)
	var/datum/sprite_accessory/shadekin_tail = SSaccessories.feature_list[FEATURE_TAIL_SHADEKIN][value]

	if(isnull(shadekin_tail) || shadekin_tail.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(shadekin_tail.icon, "m_tail_shadekin_[shadekin_tail.icon_state]_BEHIND")

/datum/preference/choiced/species_feature/shadekin_tail/create_default_value()
	return "Shadekin Classic"

// shadekin ears
/datum/preference/choiced/species_feature/shadekin_ears
	savefile_key = "feature_shadekin_ears"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_FEATURES
	main_feature_name = "Protruding Ears"
	should_generate_icons = TRUE
	relevant_external_organ = /obj/item/organ/external/ears/shadekin

/datum/preference/choiced/species_feature/shadekin_ears/icon_for(value)
	var/datum/sprite_accessory/shadekin_ears = SSaccessories.feature_list[FEATURE_EARS_SHADEKIN][value]

	if(isnull(shadekin_ears) || shadekin_ears.icon_state == SPRITE_ACCESSORY_NONE)
		return uni_icon('icons/mob/landmarks.dmi', "x")

	return uni_icon(shadekin_ears.icon, "m_ears_shadekin_[shadekin_ears.icon_state]_FRONT")

/datum/preference/choiced/species_feature/shadekin_ears/create_default_value()
	return "Shadekin Classic Ears"
