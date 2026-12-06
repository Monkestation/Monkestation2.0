/datum/preference/choiced/skin_tone
	savefile_key = "skin_tone"
	savefile_identifier = PREFERENCE_CHARACTER
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	relevant_inherent_trait = TRAIT_USES_SKINTONES

/datum/preference/choiced/skin_tone/init_possible_values()
	return GLOB.skin_tones

/datum/preference/choiced/skin_tone/compile_constant_data()
	var/list/data = ..()

	data[CHOICED_PREFERENCE_DISPLAY_NAMES] = get_display_names()

	var/list/to_hex = list()
	for (var/choice in get_choices())
		var/hex_value = get_choice_hex(choice)
		var/list/hsl = rgb2num(hex_value, COLORSPACE_HSL)

		to_hex[choice] = list(
			"lightness" = hsl[3],
			"value" = hex_value,
		)

	data["to_hex"] = to_hex

	return data

/// Returns the names our choices are shown with in the palette, choice -> name
/datum/preference/choiced/skin_tone/proc/get_display_names()
	return GLOB.skin_tone_names

/// Returns the color a choice is shown with in the palette
/datum/preference/choiced/skin_tone/proc/get_choice_hex(choice)
	return skintone2hex(choice)

/datum/preference/choiced/skin_tone/apply_to_human(mob/living/carbon/human/target, value)
	target.skin_tone = value
