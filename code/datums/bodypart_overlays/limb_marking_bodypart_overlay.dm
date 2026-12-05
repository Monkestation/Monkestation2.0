/// One /datum/limb_marking drawn on one limb, from the owner's dna.limb_markings
/datum/bodypart_overlay/simple/limb_marking
	// on the limb's own layers so limbs drawn later still cover it, unlike BODY_ADJ_LAYER which sits over every limb
	layers = list("limb" = BODYPARTS_LAYER, "hand" = BODYPARTS_HIGH_LAYER)
	draw_on_husks = HUSK_OVERLAY_GRAYSCALE
	mask_with_limb = TRUE
	/// The marking we draw
	var/datum/limb_marking/marking
	/// Whether we glow in the dark
	var/glows = FALSE

/datum/bodypart_overlay/simple/limb_marking/set_appearance(datum/limb_marking/marking, color, glows)
	src.marking = marking
	src.glows = glows
	icon = marking.icon
	draw_color = color

/datum/bodypart_overlay/simple/limb_marking/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	return ..() && !(bodypart_owner.bodypart_flags & BODYPART_PSEUDOPART)

/datum/bodypart_overlay/simple/limb_marking/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	var/state = (layer_index == "hand") ? marking.hand_state(limb) : marking.limb_state(limb)
	if(isnull(state))
		return null
	return image(icon, state, layer = layer_real)

// the glow goes in right after our own blocker on our own layer, not lifted over every blocker like get_emissive_overlay() would,
// so an arm in front of a glowing chest marking still hides it
/datum/bodypart_overlay/simple/limb_marking/get_overlay(obj/item/bodypart/limb, layer_index, layer_real)
	. = ..()
	if(!glows || !length(.) || should_huskify(limb))
		return
	var/image/main_image = .[1]
	.[emissive_appearance_copy(main_image, limb)] = LIMB_OVERLAY_META

/datum/bodypart_overlay/simple/limb_marking/icon_render_key(obj/item/bodypart/limb)
	return list(marking.name, draw_color, glows, !!(limb.bodyshape & BODYSHAPE_DIGITIGRADE), limb.limb_gender)
