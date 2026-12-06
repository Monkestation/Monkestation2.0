/**
* System for drawing organs with overlays. These overlays are drawn directly on the bodypart, attached to a person or not
* Works in tandem with the /datum/sprite_accessory datum to generate sprites
* Unlike normal organs, we're actually inside a persons limbs at all times
*/
/obj/item/organ/external
	name = "external organ"
	desc = "An external organ that is too external."

	organ_flags = ORGAN_ORGANIC | ORGAN_EDIBLE
	visual = TRUE

	/// The savefile_key of the preference this relates to. Used for the preferences UI.
	var/preference
	///With what DNA block do we mutate in mutate_feature() ? For genetics
	var/datum/dna_block/dna_block

	///The overlay datum that actually draws stuff on the limb
	var/datum/bodypart_overlay/mutant/bodypart_overlay
	///Reference to the limb we're inside of
	var/obj/item/bodypart/ownerlimb
	///If not null, overrides the appearance with this sprite accessory datum
	var/sprite_accessory_override
	///If TRUE, we're still added when our feature is "None", and draw nothing. For features that can be restyled back from nothing, like vox quills
	var/kept_without_style = FALSE

	///Set to EXTERNAL_BEHIND, EXTERNAL_FRONT or EXTERNAL_ADJACENT if you want to draw one of those layers as the object sprite. FALSE to use your own
	///This will not work if it doesn't have a limb to generate it's icon with
	var/use_mob_sprite_as_obj_sprite = FALSE
	///Which flags does a 'modification tool' need to have to restyle us, if it all possible (located in code/_DEFINES/mobs)
	var/restyle_flags = NONE

/**mob_sprite is optional if you havent set sprite_datums for the object, and is used mostly to generate sprite_datums from a persons DNA
* For _mob_sprite we make a distinction between "Round Snout" and "round". Round Snout is the name of the sprite datum, while "round" would be part of the sprite
* I'm sorry
*/
/obj/item/organ/external/Initialize(mapload, accessory_type)
	. = ..()

	bodypart_overlay = new bodypart_overlay()

	accessory_type = accessory_type ? accessory_type : sprite_accessory_override
	var/update_overlays = TRUE
	if(accessory_type)
		bodypart_overlay.set_appearance(accessory_type)
		bodypart_overlay.imprint_on_next_insertion = FALSE
	else if(loc) //we've been spawned into the world, and not in nullspace to be added to a limb (yes its fucking scuffed)
		bodypart_overlay.randomize_appearance()
	else
		update_overlays = FALSE

	if(use_mob_sprite_as_obj_sprite && update_overlays)
		update_appearance(UPDATE_OVERLAYS)

	if(restyle_flags)
		RegisterSignal(src, COMSIG_ATOM_RESTYLE, PROC_REF(on_attempt_feature_restyle))

/obj/item/organ/external/Destroy()
	if(owner)
		Remove(owner, special=TRUE)
	else if(ownerlimb)
		remove_from_limb()

	return ..()

/obj/item/organ/external/Insert(mob/living/carbon/receiver, special, drop_if_replaced)
	if(!should_external_organ_apply_to(type, receiver))
		stack_trace("adding a [type] to a [receiver.type] when it shouldn't be!")

	var/obj/item/bodypart/limb = receiver.get_bodypart(deprecise_zone(zone))

	if(!limb)
		return FALSE

	. = ..()

	if(!.)
		return

	if(bodypart_overlay.imprint_on_next_insertion) //We only want this set *once*

		bodypart_overlay.set_appearance_from_name(receiver.dna.features[bodypart_overlay.feature_key])
		bodypart_overlay.imprint_on_next_insertion = FALSE

	ownerlimb = limb
	add_to_limb(ownerlimb)

	if(external_bodytypes)
		receiver.synchronize_bodytypes()
	if(external_bodyshapes)
		receiver.synchronize_bodyshapes()

	receiver.update_body_parts()

/obj/item/organ/external/Remove(mob/living/carbon/organ_owner, special, moving)
	. = ..()

	if(ownerlimb && !moving)
		remove_from_limb()

		if(use_mob_sprite_as_obj_sprite)
			update_appearance(UPDATE_OVERLAYS)

	if(organ_owner)
		organ_owner.update_body_parts()


/obj/item/organ/external/on_remove(mob/living/carbon/organ_owner, special)
	. = ..()
	color = bodypart_overlay.draw_color // so a pink felinid doesn't drop a gray tail

///Transfers the organ to the limb, and to the limb's owner, if it has one.
/obj/item/organ/external/transfer_to_limb(obj/item/bodypart/bodypart, mob/living/carbon/bodypart_owner)
	if(owner)
		Remove(owner, moving = TRUE)
	else if(ownerlimb)
		remove_from_limb()

	if(bodypart_owner)
		Insert(bodypart_owner, TRUE)
	else
		add_to_limb(bodypart)

/obj/item/organ/external/add_to_limb(obj/item/bodypart/bodypart)
	bodypart.external_organs += src
	ownerlimb = bodypart
	ownerlimb.add_bodypart_overlay(bodypart_overlay)
	return ..()

/obj/item/organ/external/remove_from_limb()
	if(!QDELETED(ownerlimb))
		ownerlimb.external_organs -= src
		ownerlimb.remove_bodypart_overlay(bodypart_overlay)
		if(ownerlimb.owner && external_bodytypes)
			ownerlimb.owner.synchronize_bodytypes()
		if(ownerlimb.owner && external_bodyshapes)
			ownerlimb.owner.synchronize_bodyshapes()
	ownerlimb = null
	return ..()

/proc/should_external_organ_apply_to(obj/item/organ/external/organpath, mob/living/carbon/target)
	if(isnull(organpath) || isnull(target))
		stack_trace("passed a null path or mob to 'should_external_organ_apply_to'")
		return FALSE

	if(initial(organpath.kept_without_style))
		return TRUE

	var/datum/bodypart_overlay/mutant/bodypart_overlay = initial(organpath.bodypart_overlay)
	var/feature_key = !isnull(bodypart_overlay) && initial(bodypart_overlay.feature_key)
	if(isnull(feature_key))
		return TRUE

	if(target.dna.features[feature_key] != SPRITE_ACCESSORY_NONE)
		return TRUE
	return FALSE

///Update our features after something changed our appearance
/obj/item/organ/external/proc/mutate_feature(features, mob/living/carbon/human/human)
	if(!dna_block)
		return

	var/list/feature_list = bodypart_overlay.get_global_feature_list()

	var/datum/dna_block/feature/feature_block = GLOB.dna_feature_blocks[dna_block]
	bodypart_overlay.set_appearance_from_name(feature_list[deconstruct_block(feature_block.get_block(features), length(feature_list))])

/**
 * If you need to change an external_organ for simple one-offs, use this. Pass the accessory type : /datum/accessory/something
 * * update: whether our owner is redrawn now. Pass FALSE when changing several at once, and redraw them yourself after.
 */
/obj/item/organ/external/proc/simple_change_sprite(accessory_type, update = TRUE)
	var/datum/sprite_accessory/typed_accessory = accessory_type //we only take types for maintainability

	bodypart_overlay.set_appearance(typed_accessory)

	if(owner) //are we in a person?
		if(ishuman(owner) && bodypart_overlay.feature_key) // keep their DNA in sync, so the new look survives DNA changes
			var/mob/living/carbon/human/human_owner = owner
			human_owner.dna.features[bodypart_overlay.feature_key] = bodypart_overlay.sprite_datum.name
			if(dna_block)
				human_owner.dna.update_uf_block(dna_block)
		if(update)
			owner.update_body_parts()
	else if(ownerlimb) //are we in a limb?
		ownerlimb.update_icon_dropped()
	//else if(use_mob_sprite_as_obj_sprite) //are we out in the world, unprotected by flesh?

/obj/item/organ/external/on_life(seconds_per_tick, times_fired)
	return

/obj/item/organ/external/update_overlays()
	. = ..()

	if(!use_mob_sprite_as_obj_sprite)
		return

	//Build the mob sprite and use it as our overlay
	. += bodypart_overlay.get_all_overlays(ownerlimb)

///The horns of a lizard!
/obj/item/organ/external/horns
	name = "horns"
	desc = "Why do lizards even have horns? Well, this one obviously doesn't."
	icon_state = "horns"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_HORNS

	preference = "feature_lizard_horns"
	dna_block = /datum/dna_block/feature/accessory/horn
	restyle_flags = EXTERNAL_RESTYLE_ENAMEL

	bodypart_overlay = /datum/bodypart_overlay/mutant/horns

/datum/bodypart_overlay/mutant/horns
	layers = list(EXTERNAL_ADJACENT = BODY_ADJ_LAYER)
	feature_key = FEATURE_HORNS
	offset_location = UPPER_BODY
	draw_on_husks = HUSK_OVERLAY_NORMAL

/datum/bodypart_overlay/mutant/horns/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/human = bodypart_owner.owner
	if(!istype(human))
		return TRUE
	return !(human.obscured_slots & HIDEHAIR)

///The frills of a lizard (like weird fin ears)
/obj/item/organ/external/frills
	name = "frills"
	desc = "Ear-like external organs often seen on aquatic reptillians."
	icon_state = "frills"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_FRILLS

	preference = "feature_lizard_frills"
	dna_block = /datum/dna_block/feature/accessory/frill
	restyle_flags = EXTERNAL_RESTYLE_FLESH

	bodypart_overlay = /datum/bodypart_overlay/mutant/frills

/datum/bodypart_overlay/mutant/frills
	layers = list(EXTERNAL_ADJACENT = BODY_ADJ_LAYER)
	feature_key = FEATURE_FRILLS
	color_source = ORGAN_COLOR_OVERRIDE
	offset_location = UPPER_BODY

/datum/bodypart_overlay/mutant/frills/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/human = bodypart_owner.owner
	if(!istype(human))
		return TRUE
	return !(human.obscured_slots & HIDEEARS)

/datum/bodypart_overlay/mutant/frills/override_color(obj/item/bodypart/bodypart_owner)
	if(bodypart_owner.owner?.get_organ_by_type(/obj/item/organ/external/tail/fish/cerulean)) //if we are fish frills
		return bodypart_owner.owner.dna.features[FEATURE_TAIL_FISH_COLOR]
	return bodypart_owner.draw_color

///Guess what part of the lizard this is?
/obj/item/organ/external/snout
	name = "lizard snout"
	desc = "Take a closer look at that snout!"
	icon_state = "snout"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_SNOUT

	preference = "feature_lizard_snout"
	external_bodyshapes = BODYSHAPE_SNOUTED

	dna_block = /datum/dna_block/feature/accessory/snout
	restyle_flags = EXTERNAL_RESTYLE_FLESH

	bodypart_overlay = /datum/bodypart_overlay/mutant/snout

	/// Offset to apply to equipment worn on the mouth we give to the head.
	var/datum/worn_feature_offset/worn_mask_offset

/obj/item/organ/external/snout/add_to_limb(obj/item/bodypart/head/bodypart)
	. = ..()
	if(isnull(bodypart.worn_mask_offset))
		worn_mask_offset = bodypart.worn_mask_offset = new(
			attached_part = bodypart,
			feature_key = OFFSET_FACEMASK,
			offset_x = list("east" = 1, "west" = -1),
		)

/obj/item/organ/external/snout/remove_from_limb()
	var/obj/item/bodypart/head/head_part = ownerlimb
	if(worn_mask_offset)
		QDEL_NULL(worn_mask_offset)
		head_part.worn_mask_offset = null
	return ..()

/datum/bodypart_overlay/mutant/snout
	layers = list(EXTERNAL_ADJACENT = BODY_ADJ_LAYER)
	feature_key = FEATURE_SNOUT
	offset_location = UPPER_BODY
	draw_on_husks = HUSK_OVERLAY_GRAYSCALE

/datum/bodypart_overlay/mutant/snout/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/human = bodypart_owner.owner
	if(!istype(human))
		return TRUE
	return !(human.obscured_slots & HIDESNOUT)

///A moth's antennae
/obj/item/organ/external/antennae
	name = "moth antennae"
	desc = "A moths antennae. What is it telling them? What are they sensing?"
	icon_state = "antennae"

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_ANTENNAE

	preference = "feature_moth_antennae"
	dna_block = /datum/dna_block/feature/accessory/moth_antenna
	restyle_flags = EXTERNAL_RESTYLE_FLESH

	bodypart_overlay = /datum/bodypart_overlay/mutant/antennae

	///Are we burned?
	var/burnt = FALSE
	///Store our old datum here for if our antennae are healed
	var/original_sprite_datum

/obj/item/organ/external/antennae/Insert(mob/living/carbon/receiver, special, drop_if_replaced)
	. = ..()
	if(!.)
		return
	RegisterSignal(receiver, COMSIG_HUMAN_BURNING, PROC_REF(try_burn_antennae))
	RegisterSignal(receiver, COMSIG_LIVING_POST_FULLY_HEAL, PROC_REF(heal_antennae))

/obj/item/organ/external/antennae/Remove(mob/living/carbon/organ_owner, special, moving)
	. = ..()
	UnregisterSignal(organ_owner, list(COMSIG_HUMAN_BURNING, COMSIG_LIVING_POST_FULLY_HEAL))

///check if our antennae can burn off ;_;
/obj/item/organ/external/antennae/proc/try_burn_antennae(mob/living/carbon/human/human)
	SIGNAL_HANDLER

	if(!burnt && human.bodytemperature >= 800 && human.fire_stacks > 0) //do not go into the extremely hot light. you will not survive
		to_chat(human, span_danger("Your precious antennae burn to a crisp!"))

		burn_antennae()
		human.update_body_parts()

///Burn our antennae off ;_;
/obj/item/organ/external/antennae/proc/burn_antennae()
	var/datum/bodypart_overlay/mutant/antennae/antennae = bodypart_overlay
	antennae.burnt = TRUE
	burnt = TRUE

///heal our antennae back up!!
/obj/item/organ/external/antennae/proc/heal_antennae(datum/source, heal_flags)
	SIGNAL_HANDLER

	if(!burnt)
		return

	if(heal_flags & (HEAL_LIMBS|HEAL_ORGANS))
		var/datum/bodypart_overlay/mutant/antennae/antennae = bodypart_overlay
		antennae.burnt = FALSE
		burnt = FALSE

///Moth antennae datum, with full burning functionality
/datum/bodypart_overlay/mutant/antennae
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
		EXTERNAL_BEHIND = BODY_BEHIND_LAYER,
	)
	feature_key = FEATURE_MOTH_ANTENNAE
	palette = /datum/color_palette/generic_colors
	palette_key = "antennae_color"
	offset_location = UPPER_BODY
	///Accessory datum of the burn sprite
	var/datum/sprite_accessory/burn_datum = /datum/sprite_accessory/moth_antennae/burnt_off
	///Are we burned? If so we draw differently
	var/burnt = FALSE

/datum/bodypart_overlay/mutant/antennae/New()
	. = ..()

	burn_datum = fetch_sprite_datum(burn_datum) //turn the path into the singleton instance

/datum/bodypart_overlay/mutant/antennae/get_base_icon_state()
	return burnt ? burn_datum.icon_state : sprite_datum.icon_state

/datum/bodypart_overlay/mutant/antennae/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/human = bodypart_owner.owner
	if(!istype(human))
		return TRUE
	return !(human.obscured_slots & HIDEANTENNAE)

///The leafy hair of a podperson
/obj/item/organ/external/pod_hair
	name = "podperson hair"
	desc = "Base for many-o-salads."

	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_POD_HAIR

	preference = "feature_pod_hair"
	use_mob_sprite_as_obj_sprite = TRUE

	dna_block = /datum/dna_block/feature/accessory/pod_hair
	restyle_flags = EXTERNAL_RESTYLE_PLANT

	bodypart_overlay = /datum/bodypart_overlay/mutant/pod_hair

///Podperson bodypart overlay, with special coloring functionality to render the flowers in the inverse color
/datum/bodypart_overlay/mutant/pod_hair
	// layers = EXTERNAL_FRONT|EXTERNAL_ADJACENT monkestation edit - original
	layers = list(EXTERNAL_FRONT = BODY_FRONT_LAYER)
	feature_key = FEATURE_POD_HAIR
	overlay_flags = NONE

	///This layer will be colored differently than the rest of the organ. So we can get differently colored flowers or something
	var/color_swapped_layer = EXTERNAL_FRONT
	///The individual rgb colors are subtracted from this to get the color shifted layer
	var/color_inverse_base = 255
	color_source = ORGAN_COLOR_OVERRIDE
	palette = /datum/color_palette/generic_colors
	palette_key = "pod_color"


/datum/bodypart_overlay/mutant/pod_hair/color_image(image/overlay, obj/item/bodypart/limb, layer_index)
	if(layer_index != color_swapped_layer)
		return ..()

	if(draw_color) // can someone explain to me why draw_color is allowed to EVER BE AN EMPTY STRING
		var/list/rgb_list = rgb2num(draw_color)
		overlay.color = rgb(color_inverse_base - rgb_list[1], color_inverse_base - rgb_list[2], color_inverse_base - rgb_list[3]) //inversa da color
	else
		overlay.color = null

/datum/bodypart_overlay/mutant/pod_hair/can_draw_on_bodypart(obj/item/bodypart/bodypart_owner, mob/living/carbon/owner)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/human = bodypart_owner.owner
	if(!istype(human))
		return TRUE
	return !(human.obscured_slots & HIDEHAIR)

// used for shadekin ears
/obj/item/organ/external/ears
	name = "ears"
	desc = "A pair of ears."
	zone = BODY_ZONE_HEAD
	slot = ORGAN_SLOT_EXTERNAL_EARS
	preference = "ears"
	bodypart_overlay = /datum/bodypart_overlay/mutant/ears


/datum/bodypart_overlay/mutant/ears
	layers = list(
		EXTERNAL_FRONT = BODY_FRONT_LAYER,
		EXTERNAL_ADJACENT = BODY_ADJ_LAYER,
	)
	feature_key = FEATURE_EARS
