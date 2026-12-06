/// For body markings applied on the species, which need some extra code
/datum/bodypart_overlay/simple/body_marking
	layers = list("" = BODY_ADJ_LAYER)
	offset_location = ENTIRE_BODY
	draw_on_husks = HUSK_OVERLAY_GRAYSCALE
	/// Listen to the gendercode, if the limb is bimorphic
	var/use_gender = FALSE
	/// Which dna feature key to draw from
	var/dna_feature_key
	/// Which bodyparts do we apply ourselves to?
	var/list/applies_to = list(
		/obj/item/bodypart/arm/left,
		/obj/item/bodypart/arm/right,
		/obj/item/bodypart/chest,
		/obj/item/bodypart/head,
		/obj/item/bodypart/leg/left,
		/obj/item/bodypart/leg/right,
	)

/// Get the accessory list from SSaccessories. Used in species.dm to get the right sprite
/datum/bodypart_overlay/simple/body_marking/proc/get_accessory(name)
	return SSaccessories.feature_list[dna_feature_key][name]

/datum/bodypart_overlay/simple/body_marking/set_appearance(name, set_color, datum/dna/dna)
	var/datum/sprite_accessory/accessory = get_accessory(name)
	if(isnull(accessory))
		return

	icon = accessory.icon
	icon_state = accessory.icon_state
	use_gender = accessory.gender_specific
	draw_color = accessory.color_src ? set_color : null

/datum/bodypart_overlay/simple/body_marking/icon_render_key(obj/item/bodypart/limb)
	. = ..()
	. += use_gender
	. += draw_color

/datum/bodypart_overlay/simple/body_marking/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && icon_state != SPRITE_ACCESSORY_NONE && IS_ORGANIC_LIMB(bodypart_owner)

/datum/bodypart_overlay/simple/body_marking/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	var/gender_string = (use_gender && limb.is_dimorphic) ? "[limb.limb_gender == "f" ? FEMALE : MALE]_" : "" //we only got male and female sprites
	return mutable_appearance(icon, gender_string + icon_state + "_" + limb.body_zone, layer = layer_real)

/datum/bodypart_overlay/simple/body_marking/moth
	dna_feature_key = FEATURE_MOTH_MARKINGS

/datum/bodypart_overlay/simple/body_marking/lizard
	layers = list(
		EXTERNAL_BEHIND = BODY_BEHIND_LAYER,
		EXTERNAL_ADJACENT = BODY_ADJ_LAYER,
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
	)
	dna_feature_key = FEATURE_LIZARD_MARKINGS
	applies_to = list(/obj/item/bodypart/chest)
	/// The sprite accessory we draw, kept for its extra head and tail pieces, glow and color palette
	var/datum/sprite_accessory/lizard_markings/accessory

/datum/bodypart_overlay/simple/body_marking/lizard/set_appearance(name, set_color, datum/dna/dna)
	var/datum/sprite_accessory/lizard_markings/new_accessory = get_accessory(name)
	if(isnull(new_accessory))
		return

	accessory = new_accessory
	..()
	if(!accessory.palette)
		return

	var/datum/color_palette/located = dna.color_palettes[accessory.palette]
	if(located)
		draw_color = located.return_color(accessory.palette_key, accessory.fallback_key)
	else
		draw_color = initial(accessory.palette.default_color)

/datum/bodypart_overlay/simple/body_marking/lizard/icon_render_key(obj/item/bodypart/limb)
	. = ..()
	. += accessory.name
	if(length(accessory.body_slots))
		. += !isnull(limb.owner?.get_bodypart(BODY_ZONE_HEAD))

/datum/bodypart_overlay/simple/body_marking/lizard/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !isnull(accessory)

/datum/bodypart_overlay/simple/body_marking/lizard/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	var/marking_state = "[use_gender ? limb.limb_gender : "m"]_body_markings_[icon_state]_[layer_index]"
	if(!icon_exists(icon, marking_state))
		return null
	return mutable_appearance(icon, marking_state, layer = layer_real)

/datum/bodypart_overlay/simple/body_marking/lizard/get_emissive_overlay(obj/item/bodypart/limb, layer_index, layer_real)
	if(!accessory.is_emissive)
		return null
	var/mutable_appearance/marking = get_image(limb, layer_index, layer_real)
	if(isnull(marking))
		return null
	return emissive_appearance_copy(marking, limb)

/datum/bodypart_overlay/simple/body_marking/lizard/get_extended_overlay(obj/item/bodypart/limb, layer_index, layer_real)
	var/mob/living/carbon/human/owner = limb.owner
	if(!ishuman(owner))
		return null
	return owner.dna.species.return_accessory_layer(-layer_real, accessory, owner, draw_color)
