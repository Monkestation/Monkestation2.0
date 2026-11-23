/// Any humanoid (non-Xeno) mob, such as humans, plasmamen, lizards.
/mob/living/carbon/human
	name = "Unknown"
	real_name = "Unknown"
	examine_thats = "This is"
	icon = 'icons/mob/human/human.dmi'
	icon_state = "human_basic"
	appearance_flags = KEEP_TOGETHER|TILE_BOUND|PIXEL_SCALE|LONG_GLIDE
	hud_possible = list(
		HEALTH_HUD,
		STATUS_HUD,
		ID_HUD,
		WANTED_HUD,
		IMPLOYAL_HUD,
		IMPSEC_FIRST_HUD,
		IMPSEC_SECOND_HUD,
		ANTAG_HUD,
		GLAND_HUD,
		FAN_HUD,
		NANITE_HUD,
		DIAG_NANITE_FULL_HUD,
		PERMIT_HUD,
		SENSOR_HUD,
		CREW_HUD,
		BORER_HUD,
		SIMIAN_HUD,
	)
	hud_type = /datum/hud/human
	pressure_resistance = 25
	buckle_lying = 0
	mob_biotypes = MOB_ORGANIC|MOB_HUMANOID
	can_be_shoved_into = TRUE
	initial_language_holder = /datum/language_holder/empty // We get stuff from our species


	//Hair colour and style
	var/hair_color = "#000000"
	var/hairstyle = "Bald"

	///Colours used for hair and facial hair gradients.
	var/list/grad_color = list(
		COLOR_BLACK,	//Hair Gradient Color
		COLOR_BLACK,	//Facial Hair Gradient Color
	)
	///Styles used for hair and facial hair gradients.
	var/list/grad_style = list(
		"None",	//Hair Gradient Style
		"None",	//Facial Hair Gradient Style
	)

	//Facial hair colour and style
	var/facial_hair_color = "#000000"
	var/facial_hairstyle = "Shaved"

	// Base "natural" eye color
	var/eye_color_left = "#000000"
	var/eye_color_right = "#000000"
	/// Var used to keep track of a human mob having a heterochromatic right eye. To ensure prefs don't overwrite shit
	var/eye_color_heterochromatic = FALSE
	/// Left eye color overrides, assoc list of priority key to hex color
	var/list/eye_color_left_overrides
	/// Right eye color overrides, assoc list of priority key to hex color
	var/list/eye_color_right_overrides

	var/skin_tone = "caucasian1" //Skin tone

	var/lip_style = null //no lipstick by default- arguably misleading, as it could be used for general makeup
	var/lip_color = COLOR_WHITE

	var/age = 30 //Player's age

	/// Which body type to use
	var/physique = MALE

	//consider updating /mob/living/carbon/human/copy_clothing_prefs() if adding more of these
	var/underwear = "Nude" //Which underwear the player wants
	var/underwear_color = "#000000"
	var/undershirt = "Nude" //Which undershirt the player wants
	var/socks = "Nude" //Which socks the player wants
	var/backpack = DBACKPACK //Which backpack type the player has chosen.
	var/jumpsuit_style = PREF_SUIT //suit/skirt

	//Equipment slots
	var/obj/item/clothing/wear_suit = null
	var/obj/item/clothing/under/w_uniform = null
	var/obj/item/belt = null
	var/obj/item/wear_id = null
	var/obj/item/r_store = null
	var/obj/item/l_store = null
	var/obj/item/s_store = null

	var/special_voice = "" // For changing our voice. Used by a symptom.

	var/name_override //For temporary visible name changes

	var/datum/physiology/physiology

	var/lastpuke = 0

	var/account_id

	var/hardcore_survival_score = 0

	/// How many "units of blood" we have on our hands
	var/blood_in_hands = 0

	/// The core temperature of the human compaired to the skin temp of the body
	var/coretemperature = BODYTEMP_NORMAL

	///Exposure to damaging heat levels increases stacks, stacks clean over time when temperatures are lower. Stack is consumed to add a wound.
	var/heat_exposure_stacks = 0

	/// When an braindead player has their equipment fiddled with, we log that info here for when they come back so they know who took their ID while they were DC'd for 30 seconds
	var/list/afk_thefts

	/// If persistent scars are enabled for this human or not.
	/// Normally set by `/datum/preference/toggle/persistent_scars/apply_to_human`.
	var/persistent_scars

	/// Base height of the mob, modified by stuff like dwarfism or species
	VAR_PRIVATE/base_mob_height = HUMAN_HEIGHT_MEDIUM
	/// Actual height of the mob. Don't touch this one, it is set via update_mob_height()
	VAR_FINAL/mob_height = HUMAN_HEIGHT_MEDIUM

	///stored list of alternate screams
	var/list/alternative_screams
	///stored list of alternate laughs
	var/list/alternative_laughs
	///stored list of alternate deathgasps
	var/list/alternative_deathgasps
	///Which look our limbs use if they have style_icons, see the LIMB_STYLE defines. Some limbs read theirs from a DNA feature instead, see /obj/item/bodypart/var/limb_style_feature
	var/limb_style = LIMB_STYLE_CLASSIC

	///Boolean on whether symptoms for the mob has been created.
	var/created_symptoms = FALSE
