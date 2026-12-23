/obj/item/organ/external/chelicerae
	name = "arachnid chelicerae"
	desc = "Some fang things, spooky."
	icon_state = "chelicerae"
	icon = 'icons/obj/medical/organs/organs.dmi'

	preference = "feature_arachnid_chelicerae"
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_SNOUT

	use_mob_sprite_as_obj_sprite = TRUE
	bodypart_overlay = /datum/bodypart_overlay/mutant/arachnid_chelicerae

/datum/bodypart_overlay/mutant/arachnid_chelicerae
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
		EXTERNAL_BEHIND = BODY_BEHIND_LAYER,
	)
	feature_key = FEATURE_ARACHNID_CHELICERAE

/datum/bodypart_overlay/mutant/arachnid_chelicerae/get_base_icon_state()
	return sprite_datum.icon_state //i still hate you

/datum/bodypart_overlay/mutant/arachnid_chelicerae/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/human = bodypart_owner.owner
	if(!istype(human))
		return TRUE
	if(!(human.wear_mask?.flags_inv & HIDESNOUT) && !(human.head?.flags_inv & HIDESNOUT))
		return TRUE
	return FALSE
