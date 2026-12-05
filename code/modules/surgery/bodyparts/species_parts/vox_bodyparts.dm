// Vox limbs aren't greyscale: each skin tone is a limb style with its own icon file (GLOB.vox_skin_tones), picked by the vox skin tone DNA feature.

/obj/item/bodypart/head/vox
	icon_static = 'icons/mob/human/species/vox/bodyparts_lime.dmi'
	icon_husk = 'icons/mob/human/species/vox/husk.dmi'
	husk_type = "vox"
	husk_color = null
	limb_id = SPECIES_VOX
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_CUSTOM
	limb_style_feature = FEATURE_VOX_SKIN_TONE
	head_flags = HEAD_EYESPRITES | HEAD_EYECOLOR | HEAD_EYEHOLES | HEAD_DEBRAIN
	eyes_icon = 'icons/mob/human/species/vox/eyes.dmi'

/obj/item/bodypart/head/vox/Initialize(mapload)
	. = ..()
	style_icons = GLOB.vox_skin_tones

/// Part of the eyes in a vox head is never colored, whatever eyes they are: green, or blue for some skin tones
/obj/item/bodypart/head/vox/get_eye_static_overlays(dropped = FALSE)
	var/static/list/blue_static_skin_tones = list("crimson", "mossy")
	var/static_state = "eyes_static_[(get_drawn_limb_style() in blue_static_skin_tones) ? "blue" : "green"]"
	if(dropped)
		return list(image(eyes_icon, static_state, -BODY_LAYER, SOUTH))
	return list(mutable_appearance(eyes_icon, static_state, -BODY_LAYER))

/obj/item/bodypart/chest/vox
	icon_static = 'icons/mob/human/species/vox/bodyparts_lime.dmi'
	icon_husk = 'icons/mob/human/species/vox/husk.dmi'
	husk_type = "vox"
	husk_color = null
	limb_id = SPECIES_VOX
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_CUSTOM
	limb_style_feature = FEATURE_VOX_SKIN_TONE
	ass_image = 'icons/ass/assvox.png'

/obj/item/bodypart/chest/vox/Initialize(mapload)
	. = ..()
	style_icons = GLOB.vox_skin_tones

/obj/item/bodypart/arm/left/vox
	icon_static = 'icons/mob/human/species/vox/bodyparts_lime.dmi'
	icon_husk = 'icons/mob/human/species/vox/husk.dmi'
	husk_type = "vox"
	husk_color = null
	limb_id = SPECIES_VOX
	should_draw_greyscale = FALSE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_CUSTOM
	limb_style_feature = FEATURE_VOX_SKIN_TONE
	unarmed_attack_verbs = list("scratch", "claw")
	unarmed_attack_verbs_continuous = list("scratches", "claws")
	unarmed_attack_effect = ATTACK_EFFECT_CLAW
	unarmed_attack_sound = 'sound/items/weapons/slash.ogg'
	unarmed_miss_sound = 'sound/items/weapons/slashmiss.ogg'

/obj/item/bodypart/arm/left/vox/Initialize(mapload)
	. = ..()
	style_icons = GLOB.vox_skin_tones

/obj/item/bodypart/arm/right/vox
	icon_static = 'icons/mob/human/species/vox/bodyparts_lime.dmi'
	icon_husk = 'icons/mob/human/species/vox/husk.dmi'
	husk_type = "vox"
	husk_color = null
	limb_id = SPECIES_VOX
	should_draw_greyscale = FALSE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_CUSTOM
	limb_style_feature = FEATURE_VOX_SKIN_TONE
	unarmed_attack_verbs = list("scratch", "claw")
	unarmed_attack_verbs_continuous = list("scratches", "claws")
	unarmed_attack_effect = ATTACK_EFFECT_CLAW
	unarmed_attack_sound = 'sound/items/weapons/slash.ogg'
	unarmed_miss_sound = 'sound/items/weapons/slashmiss.ogg'

/obj/item/bodypart/arm/right/vox/Initialize(mapload)
	. = ..()
	style_icons = GLOB.vox_skin_tones

/obj/item/bodypart/leg/left/vox
	icon_static = 'icons/mob/human/species/vox/bodyparts_lime.dmi'
	icon_husk = 'icons/mob/human/species/vox/husk.dmi'
	husk_type = "vox"
	husk_color = null
	limb_id = SPECIES_VOX
	should_draw_greyscale = FALSE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_CUSTOM
	limb_style_feature = FEATURE_VOX_SKIN_TONE
	footprint_sprite = FOOTPRINT_SPRITE_CLAWS

/obj/item/bodypart/leg/left/vox/Initialize(mapload)
	. = ..()
	style_icons = GLOB.vox_skin_tones

/obj/item/bodypart/leg/right/vox
	icon_static = 'icons/mob/human/species/vox/bodyparts_lime.dmi'
	icon_husk = 'icons/mob/human/species/vox/husk.dmi'
	husk_type = "vox"
	husk_color = null
	limb_id = SPECIES_VOX
	should_draw_greyscale = FALSE
	bodyshape = BODYSHAPE_HUMANOID | BODYSHAPE_CUSTOM
	limb_style_feature = FEATURE_VOX_SKIN_TONE
	footprint_sprite = FOOTPRINT_SPRITE_CLAWS

/obj/item/bodypart/leg/right/vox/Initialize(mapload)
	. = ..()
	style_icons = GLOB.vox_skin_tones

/// Vox body markings, drawn on the limbs a marking has sprites for. The sprites are dark, the mutant color gets added to them.
/datum/bodypart_overlay/simple/body_marking/vox
	layers = list(EXTERNAL_ADJACENT = BODY_ADJ_LAYER)
	dna_feature_key = FEATURE_VOX_BODY_MARKINGS

/datum/bodypart_overlay/simple/body_marking/vox/set_appearance(name, set_color, datum/dna/dna)
	. = ..()
	var/datum/color_palette/generic_colors/palette = dna?.color_palettes[/datum/color_palette/generic_colors]
	draw_color = palette?.return_color(MUTANT_COLOR)

/datum/bodypart_overlay/simple/body_marking/vox/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	var/marking_state = "m_[limb.body_zone]_[icon_state]_[layer_index]"
	if(!icon_exists(icon, marking_state))
		return null
	return mutable_appearance(icon, marking_state, layer = layer_real)

/datum/bodypart_overlay/simple/body_marking/vox/color_image(image/overlay, obj/item/bodypart/limb, layer_index)
	overlay.color = COLOR_MATRIX_ADD(draw_color)
