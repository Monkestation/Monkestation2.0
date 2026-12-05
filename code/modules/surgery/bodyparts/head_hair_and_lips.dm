#define SET_OVERLAY_VALUE(overlay,variable,value) if(overlay) overlay.variable = value

/// Part of `update_limb()`, basically does all the head specific icon stuff.
/obj/item/bodypart/head/proc/update_hair_and_lips(dropping_limb, is_creating)
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/human_head_owner = owner
	var/datum/species/owner_species = human_head_owner?.dna.species

	//HIDDEN CHECKS START
	hair_hidden = FALSE
	facial_hair_hidden = FALSE
	LAZYNULL(hair_masks)
	if(human_head_owner)
		hair_hidden = !!(human_head_owner.obscured_slots & HIDEHAIR)
		facial_hair_hidden = !!(human_head_owner.obscured_slots & HIDEFACIALHAIR)
		for(var/obj/item/worn_item as anything in human_head_owner.get_equipped_items())
			if(worn_item.hair_mask)
				LAZYSET(hair_masks, worn_item.hair_mask, TRUE)
	if(is_husked)
		hair_hidden = TRUE
		facial_hair_hidden = TRUE
	//HIDDEN CHECKS END

	if(owner)
		if(!hair_hidden && !owner.get_organ_slot(ORGAN_SLOT_BRAIN) && !HAS_TRAIT(owner, TRAIT_NO_DEBRAIN_OVERLAY))
			show_debrained = TRUE
		else
			show_debrained = FALSE

		if(!owner.get_organ_slot(ORGAN_SLOT_EYES))
			show_eyeless = TRUE
		else
			show_eyeless = FALSE
	else
		if(!hair_hidden && !brain)
			show_debrained = TRUE
		else
			show_debrained = FALSE

		if(!eyes)
			show_eyeless = TRUE
		else
			show_eyeless = FALSE

	if(!is_creating || !owner)
		return

	lip_style = human_head_owner.lip_style
	lip_color = human_head_owner.lip_color
	hairstyle = human_head_owner.hairstyle
	hair_alpha = owner_species.hair_alpha
	hair_color = human_head_owner.hair_color
	facial_hairstyle = human_head_owner.facial_hairstyle
	facial_hair_alpha = owner_species.facial_hair_alpha
	facial_hair_color = human_head_owner.facial_hair_color
	fixed_hair_color = owner_species.fixed_mut_color //Can be null
	gradient_styles = human_head_owner.grad_style.Copy()
	gradient_colors = human_head_owner.grad_color.Copy()

/obj/item/bodypart/head/proc/get_hair_and_lips_icon(dropped)
	SHOULD_CALL_PARENT(TRUE)
	RETURN_TYPE(/list)
	. = list()

	var/atom/location = loc || owner || src
	var/image_dir = NONE
	if(dropped)
		image_dir = SOUTH

	var/datum/sprite_accessory/sprite_accessory
	if(!facial_hair_hidden && lip_style && (head_flags & HEAD_LIPS))
		//not a sprite accessory, don't ask
		//Overlay
		var/image/lip_overlay = image('icons/mob/species/human/human_face.dmi', "lips_[lip_style]", -BODY_LAYER, image_dir)
		lip_overlay.color = lip_color
		//Emissive blocker
		if(blocks_emissive != EMISSIVE_BLOCK_NONE)
			lip_overlay.overlays += emissive_blocker(lip_overlay.icon, lip_overlay.icon_state, location, alpha = facial_hair_alpha)
		//Offsets
		worn_face_offset?.apply_offset(lip_overlay)
		. += lip_overlay

	var/image/facial_hair_overlay
	if(!facial_hair_hidden && facial_hairstyle && (head_flags & HEAD_FACIAL_HAIR))
		sprite_accessory = SSaccessories.facial_hairstyles_list[facial_hairstyle]
		if(sprite_accessory)
			//Overlay
			facial_hair_overlay = image(sprite_accessory.icon, sprite_accessory.icon_state, -HAIR_LAYER, image_dir)
			facial_hair_overlay.alpha = facial_hair_alpha
			//Emissive blocker
			if(blocks_emissive != EMISSIVE_BLOCK_NONE)
				facial_hair_overlay.overlays += emissive_blocker(facial_hair_overlay.icon, facial_hair_overlay.icon_state, location, alpha = facial_hair_alpha)
			//Offsets
			worn_face_offset?.apply_offset(facial_hair_overlay)
			. += facial_hair_overlay
			//Gradients
			var/facial_hair_gradient_style = gradient_styles[GRADIENT_FACIAL_HAIR_KEY]
			if(facial_hair_gradient_style != "None")
				var/facial_hair_gradient_color = gradient_colors[GRADIENT_FACIAL_HAIR_KEY]
				var/image/facial_hair_gradient_overlay = get_gradient_overlay(icon(sprite_accessory.icon, sprite_accessory.icon_state), -HAIR_LAYER, SSaccessories.facial_hair_gradients_list[facial_hair_gradient_style], facial_hair_gradient_color)
				. += facial_hair_gradient_overlay

	var/list/all_hair_overlays = list()
	if(!(show_debrained && (head_flags & HEAD_DEBRAIN)) && !hair_hidden && hairstyle && (head_flags & HEAD_HAIR))
		var/datum/sprite_accessory/hair/hair_sprite_accessory = SSaccessories.hairstyles_list[hairstyle]
		if(hair_sprite_accessory)
			//Hair masks
			var/icon/base_icon = icon(hair_sprite_accessory.getCachedIcon(hair_masks))
			//Overlay
			all_hair_overlays += image(base_icon, layer=-HAIR_LAYER, dir=image_dir)
			//If we have any hair appendages (ponytails, etc.) sticking out on a particular side, we need to add an additional hair layer to go above hats/helmets for the sides they stick out on
			if(LAZYLEN(hair_sprite_accessory.hair_appendages_outer))
				var/strictly_masked_zones = NONE
				for(var/datum/hair_mask/mask as anything in hair_masks)
					strictly_masked_zones |= mask.strict_coverage_zones
				for(var/appendage_icon_state in hair_sprite_accessory.hair_appendages_outer)
					var/appendage_zone = hair_sprite_accessory.hair_appendages_outer[appendage_icon_state]
					if(!(appendage_zone & strictly_masked_zones)) // if there are no strict masks in this zone
						all_hair_overlays += image(hair_sprite_accessory.icon, icon_state=appendage_icon_state, layer=-OUTER_HAIR_LAYER, dir=image_dir)
			for(var/image/hair_overlay as anything in all_hair_overlays)
				hair_overlay.alpha = hair_alpha
				hair_overlay.pixel_z = hair_sprite_accessory.y_offset
				//Emissive blocker
				if(blocks_emissive != EMISSIVE_BLOCK_NONE)
					hair_overlay.overlays += emissive_blocker(hair_overlay.icon, hair_overlay.icon_state, location, alpha = hair_alpha)
				//Offsets
				worn_face_offset?.apply_offset(hair_overlay)
				. += hair_overlay
				//Gradients
				var/hair_gradient_style = gradient_styles[GRADIENT_HAIR_KEY]
				if(hair_gradient_style != "None")
					var/hair_gradient_color = gradient_colors[GRADIENT_HAIR_KEY]
					var/image/hair_gradient_overlay = get_gradient_overlay(base_icon, hair_overlay.layer, SSaccessories.hair_gradients_list[hair_gradient_style], hair_gradient_color)
					hair_gradient_overlay.pixel_z = hair_sprite_accessory.y_offset
					. += hair_gradient_overlay

	if(show_debrained && (head_flags & HEAD_DEBRAIN))
		. += get_debrain_overlay(can_rotate = !dropped)

	if(show_eyeless && (head_flags & HEAD_EYEHOLES))
		. += get_eyeless_overlay(can_rotate = !dropped)

	//HAIR COLOR START
	if(override_hair_color)
		SET_OVERLAY_VALUE(facial_hair_overlay, color, override_hair_color)
		for(var/image/hair_overlay as anything in all_hair_overlays)
			SET_OVERLAY_VALUE(hair_overlay, color, override_hair_color)
	else if(fixed_hair_color)
		SET_OVERLAY_VALUE(facial_hair_overlay, color, fixed_hair_color)
		for(var/image/hair_overlay as anything in all_hair_overlays)
			SET_OVERLAY_VALUE(hair_overlay, color, fixed_hair_color)
	else
		SET_OVERLAY_VALUE(facial_hair_overlay, color, facial_hair_color)
		for(var/image/hair_overlay as anything in all_hair_overlays)
			SET_OVERLAY_VALUE(hair_overlay, color, hair_color)
	//HAIR COLOR END

	return .

#undef SET_OVERLAY_VALUE

/// Returns an appropriate debrained overlay
/obj/item/bodypart/head/proc/get_debrain_overlay(can_rotate = TRUE)
	RETURN_TYPE(/image)
	var/debrain_icon = 'icons/mob/species/human/human_face.dmi'
	var/debrain_icon_state = "debrained"
	if(bodytype & BODYTYPE_ALIEN)
		debrain_icon = 'icons/mob/human/species/alien/bodyparts.dmi'
		debrain_icon_state = "debrained_alien"
	else if(bodytype & BODYTYPE_LARVA_PLACEHOLDER)
		debrain_icon = 'icons/mob/human/species/alien/bodyparts.dmi'
		debrain_icon_state = "debrained_larva"

	var/image/debrain_overlay
	if(can_rotate)
		debrain_overlay = mutable_appearance(debrain_icon, debrain_icon_state, HAIR_LAYER)
	else
		debrain_overlay = image(debrain_icon, debrain_icon_state, -HAIR_LAYER, SOUTH)
	worn_face_offset?.apply_offset(debrain_overlay)
	return debrain_overlay

/// Returns an appropriate missing eyes overlay
/obj/item/bodypart/head/proc/get_eyeless_overlay(can_rotate = TRUE)
	RETURN_TYPE(/image)
	var/eyeless_icon_state = "eyes_missing"
	// Heads with eyes of their own can have their own empty sockets
	var/eyeless_icon = (eyes_icon && icon_exists(eyes_icon, eyeless_icon_state)) ? eyes_icon : 'icons/mob/species/human/human_face.dmi'

	var/image/eyeless_overlay
	if(can_rotate)
		eyeless_overlay = mutable_appearance(eyeless_icon, eyeless_icon_state, HAIR_LAYER)
	else
		eyeless_overlay = image(eyeless_icon, eyeless_icon_state, -HAIR_LAYER, SOUTH)
	worn_face_offset?.apply_offset(eyeless_overlay)
	return eyeless_overlay

/// Returns an appropriate hair/facial hair gradient overlay
/obj/item/bodypart/head/proc/get_gradient_overlay(icon/base_icon, layer, datum/sprite_accessory/gradient, grad_color)
	RETURN_TYPE(/mutable_appearance)

	var/mutable_appearance/gradient_overlay = mutable_appearance(layer = layer)
	var/icon/temp = icon(gradient.icon, gradient.icon_state)
	var/icon/temp_hair = icon(base_icon)
	temp.Blend(temp_hair, ICON_ADD)
	gradient_overlay.icon = temp
	gradient_overlay.color = grad_color
	worn_face_offset?.apply_offset(gradient_overlay)
	return gradient_overlay

/**
 * Used to update the makeup on a human and apply/remove lipstick traits, then store/unstore them on the head object in case it gets severed
 **/
/mob/living/proc/update_lips(new_style, new_color, apply_trait, update = TRUE)
	return

/mob/living/carbon/human/update_lips(new_style, new_color, apply_trait, update = TRUE)
	lip_style = new_style
	lip_color = new_color

	var/obj/item/bodypart/head/hopefully_a_head = get_bodypart(BODY_ZONE_HEAD)
	REMOVE_TRAITS_IN(src, LIPSTICK_TRAIT)
	if(hopefully_a_head)
		var/datum/action/innate/lipstick_kiss/existing_action = locate() in actions
		if(existing_action)
			qdel(existing_action)
		hopefully_a_head.stored_lipstick_trait = null
		hopefully_a_head.lip_style = new_style
		hopefully_a_head.lip_color = new_color
	if(new_style && apply_trait)
		ADD_TRAIT(src, apply_trait, LIPSTICK_TRAIT)
		hopefully_a_head?.stored_lipstick_trait = apply_trait
		var/datum/action/innate/lipstick_kiss/kiss_action = new(src)
		kiss_action.Grant(src)

	if(update)
		update_body_parts()

/**
 * A wrapper for [mob/living/carbon/human/proc/update_lips] that sets the lip style and color to null.
 **/
/mob/living/proc/clean_lips()
	return

/mob/living/carbon/human/clean_lips()
	if(!lip_style)
		return FALSE
	update_lips(null, null, update = TRUE)
	return TRUE

/datum/action/innate/lipstick_kiss
	name = "Blow Kiss"
	desc = "Prepare to blow a kiss at your target."
	button_icon = 'icons/mob/simple/animal.dmi'
	button_icon_state = "heart"

/datum/action/innate/lipstick_kiss/Activate()
	. = ..()
	owner.emote("kiss", intentional = TRUE)

/**
 * Set the hair style of a human.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_hairstyle(new_style, update = TRUE)
	return

/mob/living/carbon/human/set_hairstyle(new_style, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	hairstyle = new_style
	my_head?.hairstyle = new_style

	if(update)
		update_body_parts()

/**
 * Set the hair color of a human.
 * Override instead sets the override value, it will not be changed away from the override value until override is set to null.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_haircolor(hex_string, override, update = TRUE)
	return

/mob/living/carbon/human/set_haircolor(hex_string, override, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	if(override)
		// aight, no head? tough luck
		my_head?.override_hair_color = hex_string
	else
		hair_color = hex_string
		my_head?.hair_color = hex_string

	if(update)
		update_body_parts()

/**
 * Returns the hair-like features with these restyle flags (like vox quills) that we have instead of the hair or facial hair we can't grow.
 * restyle_flags: EXTERNAL_RESTYLE_HAIR and/or EXTERNAL_RESTYLE_FACIAL_HAIR
 * styled_only: only the ones that have a style, not shaved down to "None"
 */
/obj/item/bodypart/head/proc/get_hairlike_features(restyle_flags, styled_only = FALSE)
	RETURN_TYPE(/list)
	. = list()
	for(var/obj/item/organ/external/feature in src)
		if(!(feature.restyle_flags & restyle_flags))
			continue
		if(head_flags & ((feature.restyle_flags & EXTERNAL_RESTYLE_HAIR) ? HEAD_HAIR : HEAD_FACIAL_HAIR))
			continue // we grow the real thing
		if(styled_only && (!feature.bodypart_overlay.sprite_datum || feature.bodypart_overlay.sprite_datum.name == SPRITE_ACCESSORY_NONE))
			continue
		. += feature

/**
 * Shaves the head bald and/or the face clean, hair-like features (like vox quills) included.
 * Anything that takes hair away should call this, instead of setting the hairstyles itself.
 * Returns the hair-like features that were shaved, see shave_hairlike_features().
 */
/mob/living/carbon/human/proc/shave(head = TRUE, face = TRUE, update = TRUE)
	var/restyle_flags = NONE
	if(face)
		set_facial_hairstyle("Shaved", update = FALSE)
		restyle_flags |= EXTERNAL_RESTYLE_FACIAL_HAIR
	if(head)
		set_hairstyle("Bald", update = FALSE)
		restyle_flags |= EXTERNAL_RESTYLE_HAIR
	. = shave_hairlike_features(restyle_flags, update = FALSE)
	if(update)
		update_body_parts()

/// Whether there's hair or hair-like features (like vox quills) left to shave, on the head and/or the face
/mob/living/carbon/human/proc/has_hair(head = TRUE, face = TRUE)
	var/obj/item/bodypart/head/noggin = get_bodypart(BODY_ZONE_HEAD)
	if(!noggin)
		return FALSE
	if(head && (noggin.head_flags & HEAD_HAIR) && hairstyle != "Bald")
		return TRUE
	if(face && (noggin.head_flags & HEAD_FACIAL_HAIR) && facial_hairstyle != "Shaved")
		return TRUE
	var/restyle_flags = (head ? EXTERNAL_RESTYLE_HAIR : NONE) | (face ? EXTERNAL_RESTYLE_FACIAL_HAIR : NONE)
	return length(noggin.get_hairlike_features(restyle_flags, styled_only = TRUE)) > 0

/**
 * Shaves off the hair-like features of our head with these restyle flags (like vox quills), turning them to "None".
 * Returns what was shaved, organ slot -> the sprite accessory type it had, so it can be grown back.
 * Use shave() unless only the hair-like features should go.
 * * update: whether we're redrawn once they're shaved
 */
/mob/living/carbon/human/proc/shave_hairlike_features(restyle_flags, update = TRUE)
	. = list()
	var/obj/item/bodypart/head/head = get_bodypart(BODY_ZONE_HEAD)
	for(var/obj/item/organ/external/feature as anything in head?.get_hairlike_features(restyle_flags))
		var/datum/sprite_accessory/shaved = feature.bodypart_overlay.get_global_feature_list()[SPRITE_ACCESSORY_NONE]
		var/datum/sprite_accessory/old_style = feature.bodypart_overlay.sprite_datum
		if(!shaved || !old_style || old_style == shaved)
			continue
		.[feature.slot] = old_style.type
		feature.simple_change_sprite(shaved.type, update = FALSE)
	if(update && length(.))
		update_body_parts()

/**
 * Set the hair gradient style of a human.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_hair_gradient_style(new_style, new_color, update = TRUE)
	return

/mob/living/carbon/human/set_hair_gradient_style(new_style, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	grad_style[GRADIENT_HAIR_KEY] = new_style
	if(my_head)
		my_head.gradient_styles[GRADIENT_HAIR_KEY] = new_style

	if(update)
		update_body_parts()

/**
 * Set the hair gradient color of a human.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_hair_gradient_color(new_color, update = TRUE)
	return

/mob/living/carbon/human/set_hair_gradient_color(new_color, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	grad_color[GRADIENT_HAIR_KEY] = new_color
	if(my_head)
		my_head.gradient_colors[GRADIENT_HAIR_KEY] = new_color

	if(update)
		update_body_parts()

/**
 * Set the facial hair style of a human.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_facial_hairstyle(new_style, update = TRUE)
	return

/mob/living/carbon/human/set_facial_hairstyle(new_style, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	facial_hairstyle = new_style
	my_head?.facial_hairstyle = new_style

	if(update)
		update_body_parts()

/**
 * Set the facial hair color of a human.
 * Override instead sets the override value, it will not be changed away from the override value until override is set to null.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_facial_haircolor(hex_string, override, update = TRUE)
	return

/mob/living/carbon/human/set_facial_haircolor(hex_string, override, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	if(override)
		// so no head? tough luck
		my_head?.override_hair_color = hex_string
	else
		facial_hair_color = hex_string
		my_head?.facial_hair_color = hex_string

	if(update)
		update_body_parts()

/**
 * Set the facial hair gradient style of a human.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_facial_hair_gradient_style(new_style, update = TRUE)
	return

/mob/living/carbon/human/set_facial_hair_gradient_style(new_style, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	grad_style[GRADIENT_FACIAL_HAIR_KEY] = new_style
	if(my_head)
		my_head.gradient_styles[GRADIENT_FACIAL_HAIR_KEY] = new_style

	if(update)
		update_body_parts()

/**
 * Set the facial hair gradient color of a human.
 * Update calls update_body_parts().
 **/
/mob/living/proc/set_facial_hair_gradient_color(new_color, update = TRUE)
	return

/mob/living/carbon/human/set_facial_hair_gradient_color(new_color, update = TRUE)
	var/obj/item/bodypart/head/my_head = get_bodypart(BODY_ZONE_HEAD)

	grad_color[GRADIENT_FACIAL_HAIR_KEY] = new_color
	if(my_head)
		my_head.gradient_colors[GRADIENT_FACIAL_HAIR_KEY] = new_color

	if(update)
		update_body_parts()
