/datum/bodypart_overlay/simple/proc/unique_properties(obj/item/organ/internal/cyberimp/called_from)
	return

/obj/item/organ/internal/cyberimp
	organ_flags = ORGAN_ROBOTIC

	///are we a visual implant
	var/visual_implant = FALSE
	/// The bodypart overlay datum we should apply to whatever mob we are put into
	var/datum/bodypart_overlay/simple/bodypart_overlay
	///how many times we failed to hack this
	var/failed_count = 0

/obj/item/organ/internal/cyberimp/Initialize(mapload)
	. = ..()
	if(iscarbon(loc))
		Insert(loc)
	if(implant_overlay) // <- this is old code that is better replaced with bodypart_overlays
		var/mutable_appearance/overlay = mutable_appearance(icon, implant_overlay)
		overlay.color = implant_color
		add_overlay(overlay)
	update_icon()

/obj/item/organ/internal/cyberimp/on_bodypart_insert(obj/item/bodypart/limb)
	. = ..()
	if(!visual_implant)
		return
	var/bodypart_overlay_path = src::bodypart_overlay
	if(ispath(bodypart_overlay_path))
		bodypart_overlay = new bodypart_overlay_path
		bodypart_overlay.unique_properties(src)
		limb.add_bodypart_overlay(bodypart_overlay)
	if(limb.owner)
		limb.owner.update_body_parts()
	else
		limb.update_icon_dropped()

/obj/item/organ/internal/cyberimp/on_bodypart_remove(obj/item/bodypart/limb, movement_flags)
	if(istype(bodypart_overlay))
		limb.remove_bodypart_overlay(bodypart_overlay)
		QDEL_NULL(bodypart_overlay)
		if(limb.owner)
			limb.owner.update_body_parts()
		else if(!QDELETED(limb))
			limb.update_icon_dropped()
	return ..()
