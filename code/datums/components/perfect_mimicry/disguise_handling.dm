#define INTEGRITY_PER_WCLASS 10
#define MIMIC_SPOOF_RESIST_MASK ( \
	LAVA_PROOF | \
	FIRE_PROOF | \
	FREEZE_PROOF | \
	SHUTTLE_CRUSH_PROOF | \
	FLAMMABLE | \
	UNACIDABLE | \
	ACID_PROOF | \
	INDESTRUCTIBLE \
) // Filter for specific item flags so disguises cannot be invincible while still maintaining the appearance that they are.

/// Proc to duplicate setup and handle edge cases for the mimic's disguise.
/datum/component/perfect_mimicry/proc/create_disguise(obj/mimic_target)
	RETURN_TYPE(/obj)

	var/mob/living/mimic = parent
	var/obj/new_object

	if(istype(mimic_target, /obj/item/disk/nuclear)) // Can mimic disk, but it is fake and can be destroyed.
		var/obj/item/disk/nuclear/fake/nuclear = new(mimic.drop_location())
		var/datum/component/stationloving/stationcomp = nuclear.GetComponent(/datum/component/stationloving)
		if(stationcomp)
			stationcomp.allow_item_destruction = TRUE
		new_object = nuclear
	else
		new_object = duplicate_object(mimic_target, mimic.drop_location())

	if(QDELETED(new_object))
		return null

	if(isitem(new_object)) // Handles specific flags and integrity for the new item
		var/obj/item/new_item = new_object
		new_object.remove_filter(HOVER_OUTLINE_FILTER)
		new_item.item_flags &= ~(IN_INVENTORY | IN_STORAGE) // Remove inherited inventory flags. Prevents selection borders from mimicking inventory items.
		new_item.item_flags |= NO_MAT_REDEMPTION

		// Set item plane to undo possible inventory fullbrightness in the world plane.
		new_item.layer = initial(new_item.layer)
		SET_PLANE_EXPLICIT(new_item, initial(new_item.plane), new_item.loc)
		new_item.appearance_flags &= ~NO_CLIENT_COLOR

		// Give the disguise a small random offset from its normal position.
		if(!(new_item.item_flags & NO_PIXEL_RANDOM_DROP))
			new_item.pixel_x = new_item.base_pixel_x + rand(-5, 5)
			new_item.pixel_y = new_item.base_pixel_y + rand(-5, 5)

		new_item.grind_results = null
		new_item.juice_results = null
		if(istype(new_item, /obj/item/reagent_containers/cup/glass))
			var/obj/item/reagent_containers/cup/glass/glass_item = new_item
			glass_item.isGlass = FALSE
		if(istype(new_item, /obj/item/storage)) // For storage specific items like clearing out preloading inventories.
			var/obj/item/storage/box_item = new_item
			if(box_item.atom_storage)
				var/list/contents = box_item.atom_storage.return_inv()
				box_item.atom_storage.remove_all(update_storage = FALSE)
				for(var/obj/item/contained_item in contents)
					qdel(contained_item, TRUE)
		if(istype(new_item, /obj/item/card/id))
			var/obj/item/card/id/new_id = new_item
			var/obj/item/card/id/original_id = mimic_target
			new_id.trim = original_id.trim
			new_id.wildcard_slots = deep_copy_list(original_id.wildcard_slots)
			new_id.clear_access()
			if(new_id.registered_account && original_id.registered_account)
				new_id.registered_account.account_holder = original_id.registered_account.account_holder
			new_id.update_appearance()
		if(istype(new_item, /obj/item/clothing))
			var/obj/item/clothing/clothing = new_item
			clothing.clothing_flags |= INEDIBLE_CLOTHING
		if(istype(new_item, /obj/item/clothing/gloves))
			var/obj/item/clothing/gloves/gloves = new_item
			gloves.cut_type = null
		if(istype(new_item, /obj/item/clothing/shoes))
			var/obj/item/clothing/shoes/shoes = new_item
			if(shoes.can_be_tied && shoes.tied != SHOES_TIED)
				shoes.adjust_laces(shoes.tied, null)
		if(istype(new_item, /obj/item/clothing/under))
			var/obj/item/clothing/under/uniform = new_item
			uniform.attached_accessories = null
			uniform.accessory_overlay = null
			uniform.current_armored_accessory = null
		if(istype(new_item, /obj/item/toy/plush))
			var/obj/item/toy/plush/plush = new_item
			plush.scorned = list()
			plush.scorned_by = list()
		if(new_item.uses_integrity) // Mimicked items can break easier.
			var/weight_multiplier = max(1, new_item.w_class)
			var/adjusted_integrity = 5 + (weight_multiplier * INTEGRITY_PER_WCLASS)
			new_item.modify_max_integrity(clamp(adjusted_integrity, 10, 60), can_break = FALSE)
			new_item.update_integrity(new_item.max_integrity)
		var/atom/made_item = new_item
		if(made_item.reagents)
			made_item.reagents.clear_reagents()
		new_item.update_icon(UPDATE_OVERLAYS)

	// Store the original resistance flags before adjusting the disguise.
	spoofed_flags = new_object.resistance_flags
	new_object.resistance_flags &= ~MIMIC_SPOOF_RESIST_MASK
	new_object.obj_flags |= CAN_BE_HIT | NO_CRAFTING_USE
	RegisterSignal(new_object, COMSIG_ATOM_EXAMINE_RESISTANCE_FLAGS, PROC_REF(override_examine_flags))
	RegisterSignal(new_object, COMSIG_ATOM_TAKE_DAMAGE, PROC_REF(transfer_damage))
	RegisterSignal(new_object, COMSIG_PROJECTILE_PREHIT, PROC_REF(on_hit_projectile))
	RegisterSignal(new_object, COMSIG_ATOM_ITEM_INTERACTION, PROC_REF(on_item_interaction))
	RegisterSignal(new_object, COMSIG_ITEM_DROPPED, PROC_REF(on_dropped))

	return new_object

#undef INTEGRITY_PER_WCLASS
#undef MIMIC_SPOOF_RESIST_MASK

/// Cleans up disguise for deletion releasing dropping or otherwise handling extra mechanics based on disguise type
/datum/component/perfect_mimicry/proc/cleanup_disguise()
	if(istype(mimicked_object, /obj/item/clothing/under))
		var/obj/item/clothing/under/uniform = mimicked_object
		uniform.dump_attachments()
	if(mimicked_object.atom_storage)
		mimicked_object.atom_storage.remove_all(mimicked_object.drop_location())
	if(istype(mimicked_object, /obj/item/toy/plush))
		var/obj/item/toy/plush/plush = mimicked_object
		if(!QDELETED(plush.grenade))
			plush.grenade.forceMove(plush.drop_location())
	var/atom/reagent_holder = mimicked_object
	if(reagent_holder?.reagents?.total_volume > 0)
		var/turf/splash_zone = get_turf(reagent_holder)
		if(splash_zone)
			splash_zone.add_liquid_from_reagents(reagent_holder.reagents, chem_temp = reagent_holder.reagents.chem_temp)
