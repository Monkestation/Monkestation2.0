/datum/bodypart_overlay/mutant/pod_hair/get_overlay(obj/item/bodypart/limb, layer_index, layer_real)
	var/mutable_appearance/MA = mutable_appearance(layer = -HAIR_LAYER)
	var/list/created_overlays = list()
	created_overlays[MA] = overlay_flags
	for(var/hair_layer in list(EXTERNAL_ADJACENT, EXTERNAL_FRONT))
		var/mutable_appearance/returned = get_image(limb, hair_layer, -HAIR_LAYER)
		if(should_huskify(limb))
			huskify_image(returned, limb)
		else
			color_image(returned, limb, hair_layer)
		MA.overlays += returned
		add_emissive_blocker(created_overlays, returned, limb)
	return created_overlays

/datum/bodypart_overlay/mutant/pod_hair/get_image(obj/item/bodypart/limb, layer_index, layer_real)
	if(!sprite_datum)
		CRASH("Trying to call get_image() on [type] while it didn't have a sprite_datum. This shouldn't happen, report it as soon as possible.")

	var/list/icon_state_builder = list()
	icon_state_builder += "m" //Male is default because sprite accessories are so ancient they predate the concept of not hardcoding gender
	icon_state_builder += feature_key
	icon_state_builder += get_base_icon_state()
	icon_state_builder += layer_index

	var/icon = sprite_datum.icon
	var/finished_icon_state = icon_state_builder.Join("_")

	if(layer_index == EXTERNAL_ADJACENT && istype(limb, /obj/item/bodypart/head/floran))
		icon = 'icons/mob/human/species/floran/floran_hair.dmi'
		finished_icon_state = get_base_icon_state()

	var/mutable_appearance/appearance = mutable_appearance(icon, finished_icon_state, layer = -HAIR_LAYER)

	if(sprite_datum.center)
		center_image(appearance, sprite_datum.dimension_x, sprite_datum.dimension_y)

	return appearance
