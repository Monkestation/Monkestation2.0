
/obj/item/storage/belt/holster
	name = "shoulder holster"
	desc = "A rather plain but still cool looking holster that can hold a handgun."
	icon_state = "holster"
	inhand_icon_state = "holster"
	worn_icon_state = "holster"
	alternate_worn_layer = UNDER_SUIT_LAYER
	w_class = WEIGHT_CLASS_BULKY

/obj/item/storage/belt/holster/equipped(mob/user, slot)
	. = ..()
	if(slot & (ITEM_SLOT_BELT|ITEM_SLOT_SUITSTORE))
		ADD_CLOTHING_TRAIT(user, TRAIT_GUNFLIP)

/obj/item/storage/belt/holster/dropped(mob/user)
	. = ..()
	REMOVE_CLOTHING_TRAIT(user, TRAIT_GUNFLIP)

/// don't try and cheese this by puting the holster in your hand or a bag of holding. Won't work
/obj/item/storage/belt/holster/proc/is_worn()
	var/mob/living/wearer = loc
	if(!isliving(wearer))
		return FALSE
	return wearer.get_item_by_slot(ITEM_SLOT_BELT) == src || wearer.get_item_by_slot(ITEM_SLOT_SUITSTORE) == src

/// Pull gun out of holster for buff. (Can also spin gun to trigger buff)
/obj/item/storage/belt/holster/proc/on_item_removed(datum/storage/source, obj/item/thing, atom/new_loc, silent)
	SIGNAL_HANDLER
	if(!isgun(thing) || !is_worn())
		return
	// Drawing puts the gun straight into a hand in the same tick it comes out, so only watch until the next one
	RegisterSignal(thing, COMSIG_ITEM_EQUIPPED, PROC_REF(on_drawn_gun_equipped))
	addtimer(CALLBACK(src, PROC_REF(stop_watching_draw), thing), 0)

/obj/item/storage/belt/holster/proc/on_drawn_gun_equipped(obj/item/source, mob/living/user, slot)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_ITEM_EQUIPPED)
	if(user != loc || !(slot & ITEM_SLOT_HANDS))
		return
	try_quickdraw(user, source)

/obj/item/storage/belt/holster/proc/try_quickdraw(mob/living/user, obj/item/gun/gun)
	if(user.has_status_effect(/datum/status_effect/quickdraw_cooldown))
		return FALSE
	user.apply_status_effect(/datum/status_effect/quickdraw)
	user.apply_status_effect(/datum/status_effect/quickdraw_cooldown)
	quickdraw_tell(user, gun)
	return TRUE

/// It's high noon...
/obj/item/storage/belt/holster/proc/quickdraw_tell(mob/living/user, obj/item/gun/gun)
	var/hand_index = user.get_held_index_of_item(gun) || user.active_hand_index
	var/left = IS_LEFT_INDEX(hand_index)
	var/side = left ? "left" : "right"

	// The sprite names are from the viewer's side, so "_l" is the mob's right eye (so sorry for being confusing lol)
	var/flash_state = "quickdraw_flash_[left ? "r" : "l"]"
	var/mutable_appearance/flash = mutable_appearance('icons/effects/quickdraw_flash.dmi', flash_state, ABOVE_ALL_MOB_LAYER, user, ABOVE_LIGHTING_PLANE)
	flash.dir = user.dir
	flash.appearance_flags |= RESET_COLOR
	flash.overlays += emissive_appearance('icons/effects/quickdraw_flash.dmi', flash_state, user)
	user.flick_overlay_view(flash, 0.4 SECONDS)
// I MADE THESE SOUNDS MYSELF. IT'S NOT A STOCK SOUND. I AM A LEGEND.
	playsound(user, pick(
		'sound/items/weapons/quickdraw_glint_flash1.ogg',
		'sound/items/weapons/quickdraw_glint_flash2.ogg',
		'sound/items/weapons/quickdraw_glint_flash3.ogg',
	), 50, TRUE)
	user.visible_message(
		span_warning("[user]'s [side] eye flashes a bright yellow!"),
		span_notice("Your hands settle and your trigger finger itches. It's high noon..."),
	)

/// No cheese with bluespace compressor. Gun must be it's actual true size not it's squished one from the compressor
/obj/item/storage/belt/holster/proc/can_quickdraw(obj/item/gun/gun)
	if(!is_worn())
		return FALSE
	if(!isnull(atom_storage.can_hold) && !is_type_in_typecache(gun, atom_storage.can_hold))
		return FALSE
	return gun.get_true_w_class() <= atom_storage.max_specific_storage

/obj/item/storage/belt/holster/proc/stop_watching_draw(obj/item/thing)
	if(!QDELETED(thing))
		UnregisterSignal(thing, COMSIG_ITEM_EQUIPPED)

/obj/item/storage/belt/holster/Initialize(mapload)
	. = ..()
	RegisterSignal(atom_storage, COMSIG_STORAGE_REMOVED_ITEM, PROC_REF(on_item_removed))
	atom_storage.max_slots = 1
	atom_storage.max_total_storage = 16
	atom_storage.set_holdable(list(
		/obj/item/gun/ballistic/automatic/pistol,
		/obj/item/gun/ballistic/revolver,
		/obj/item/gun/energy/e_gun/mini,
		/obj/item/gun/energy/disabler,
		/obj/item/gun/energy/taser,
		/obj/item/gun/energy/dueling,
		/obj/item/food/grown/banana,
		/obj/item/gun/energy/laser/thermal,
		/obj/item/gun/ballistic/rifle/boltaction, //fits if you make it an obrez
		/obj/item/gun/ballistic/shotgun/doublebarrel, //fits if you saw it off
		/obj/item/gun/energy/laser/captain,
		/obj/item/gun/energy/e_gun/hos,
	))

/obj/item/storage/belt/holster/energy
	name = "energy shoulder holsters"
	desc = "A rather plain pair of shoulder holsters with a bit of insulated padding inside. Designed to hold energy weaponry."

/obj/item/storage/belt/holster/energy/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 2
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL
	atom_storage.set_holdable(list(
		/obj/item/gun/energy/e_gun/mini,
		/obj/item/gun/energy/disabler,
		/obj/item/gun/energy/taser,
		/obj/item/gun/energy/dueling,
		/obj/item/food/grown/banana,
		/obj/item/gun/energy/laser/thermal,
		/obj/item/gun/energy/recharge/ebow,
		/obj/item/gun/energy/laser/captain,
		/obj/item/gun/energy/e_gun/hos,
	))

/obj/item/storage/belt/holster/energy/thermal
	name = "thermal shoulder holsters"
	desc = "A rather plain pair of shoulder holsters with a bit of insulated padding inside. Meant to hold a twinned pair of thermal pistols, but can fit several kinds of energy handguns as well."

/obj/item/storage/belt/holster/energy/thermal/PopulateContents()
	generate_items_inside(list(
		/obj/item/gun/energy/laser/thermal/inferno = 1,
		/obj/item/gun/energy/laser/thermal/cryo = 1,
	),src)

/obj/item/storage/belt/holster/energy/disabler
	desc = "A rather plain pair of shoulder holsters with a bit of insulated padding inside. Designed to hold energy weaponry. A production stamp indicates that it was shipped with a disabler."

/obj/item/storage/belt/holster/energy/disabler/PopulateContents()
	generate_items_inside(list(
		/obj/item/gun/energy/disabler = 1,
	),src)

/obj/item/storage/belt/holster/energy/smoothbore
	desc = "A rather plain pair of shoulder holsters with a bit of insulated padding inside. Designed to hold energy weaponry. Seems it was meant to fit two smoothbores."

/obj/item/storage/belt/holster/energy/smoothbore/PopulateContents()
	generate_items_inside(list(
		/obj/item/gun/energy/disabler/smoothbore = 2,
	),src)

/obj/item/storage/belt/holster/duty
	name = "duty holster"
	desc = "A sturdy shoulder holster with a spare pouch on the strap. Fits most sidearms, with room left over for a reload."

/obj/item/storage/belt/holster/duty/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 2
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL
	atom_storage.set_holdable(list(
		/obj/item/gun/ballistic/automatic/pistol,
		/obj/item/ammo_box/magazine/m9mm,
		/obj/item/ammo_box/magazine/m9mm_aps,
		/obj/item/ammo_box/magazine/r10mm,
		/obj/item/ammo_box/magazine/m10mm,
		/obj/item/ammo_box/magazine/m35,
		/obj/item/ammo_box/magazine/m45,
		/obj/item/ammo_box/magazine/m50,
		/obj/item/ammo_box/magazine/c35sol_pistol,
		/obj/item/ammo_box/magazine/c585trappiste_pistol,
		/obj/item/ammo_box/magazine/whispering_jester_45_magazine,
		/obj/item/gun/ballistic/revolver,
		/obj/item/gun/ballistic/modular/mk_58, // I don't think this is actually obtainable outside of admins.
		/obj/item/gun/ballistic/shotgun/doublebarrel,
		/obj/item/ammo_box/c38,
		/obj/item/ammo_box/a357,
		/obj/item/ammo_box/a762,
		/obj/item/ammo_box/magazine/toy/pistol,
		))

/obj/item/storage/belt/holster/detective
	name = "detective's holster"
	desc = "A holster able to carry handguns and some ammo. WARNING: Badasses only."
	w_class = WEIGHT_CLASS_BULKY

/obj/item/storage/belt/holster/detective/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 3
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL
	atom_storage.set_holdable(list(
		/obj/item/gun/ballistic/automatic/pistol,
		/obj/item/ammo_box/magazine/m9mm, // Pistol magazines.
		/obj/item/ammo_box/magazine/m9mm_aps,
		/obj/item/ammo_box/magazine/r10mm,
		/obj/item/ammo_box/magazine/m10mm,
		/obj/item/ammo_box/magazine/m35,
		/obj/item/ammo_box/magazine/m45,
		/obj/item/ammo_box/magazine/m50,
		/obj/item/ammo_box/magazine/c35sol_pistol,
		/obj/item/ammo_box/magazine/c585trappiste_pistol,
		/obj/item/ammo_box/magazine/whispering_jester_45_magazine,
		/obj/item/gun/ballistic/revolver,
		/obj/item/gun/ballistic/modular/mk_58,
		/obj/item/gun/ballistic/shotgun/doublebarrel,
		/obj/item/ammo_box/c38, // Revolver speedloaders.
		/obj/item/ammo_box/a357,
		/obj/item/ammo_box/a762,
		/obj/item/ammo_box/magazine/toy/pistol,
		/obj/item/gun/energy/e_gun/mini,
		/obj/item/gun/energy/disabler,
		/obj/item/gun/energy/taser,
		/obj/item/gun/energy/dueling,
		/obj/item/gun/energy/laser/thermal,
		/obj/item/gun/energy/laser/captain,
		/obj/item/gun/energy/e_gun/hos,
		/obj/item/gun/ballistic/rifle/boltaction, //fits if you make it an obrez
		))

/obj/item/storage/belt/holster/detective/full/PopulateContents()
	generate_items_inside(list(
		/obj/item/gun/ballistic/revolver/c38/detective = 1,
		/obj/item/ammo_box/c38 = 2,
	), src)

/obj/item/storage/belt/holster/detective/bis/full/PopulateContents()
	generate_items_inside(list(
		/obj/item/gun/ballistic/revolver/c38 = 1,
		/obj/item/ammo_box/c38 = 2,
	), src)

/obj/item/storage/belt/holster/detective/full/ert
	name = "marine's holster"
	desc = "Wearing this makes you feel badass, but you suspect it's just a repainted detective's holster from the NT surplus."
	icon_state = "syndicate_holster"
	inhand_icon_state = "syndicate_holster"
	worn_icon_state = "syndicate_holster"

/obj/item/storage/belt/holster/detective/full/ert/PopulateContents()
	generate_items_inside(list(
		/obj/item/gun/ballistic/automatic/pistol/m1911 = 1,
		/obj/item/ammo_box/magazine/m45 = 2,
	),src)

/obj/item/storage/belt/holster/nukie
	name = "operative holster"
	desc = "A deep shoulder holster capable of holding almost any form of firearm and its ammo."
	icon_state = "syndicate_holster"
	inhand_icon_state = "syndicate_holster"
	worn_icon_state = "syndicate_holster"
	w_class = WEIGHT_CLASS_BULKY

/obj/item/storage/belt/holster/nukie/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 2
	atom_storage.max_specific_storage = WEIGHT_CLASS_BULKY
	atom_storage.set_holdable(list(
		/obj/item/gun, // ALL guns.
		/obj/item/ammo_box/magazine, // ALL magazines.
		/obj/item/ammo_box/c38, //There isn't a speedloader parent type, so I just put these three here by hand.
		/obj/item/ammo_box/a357, //I didn't want to just use /obj/item/ammo_box, because then this could hold huge boxes of ammo.
		/obj/item/ammo_box/a762,
		/obj/item/ammo_casing, // For shotgun shells, rockets, launcher grenades, and a few other things.
		/obj/item/grenade, // All regular grenades, the big grenade launcher fires these.
		))


/obj/item/storage/belt/holster/nukie/cowboy
	desc = "A deep shoulder holster capable of holding almost any form of small firearm and its ammo. This one's specialized for handguns."

/obj/item/storage/belt/holster/nukie/cowboy/Initialize(mapload)
	. = ..()
	atom_storage.max_slots = 3
	atom_storage.max_specific_storage = WEIGHT_CLASS_NORMAL

/obj/item/storage/belt/holster/nukie/cowboy/full/PopulateContents()
	generate_items_inside(list(
		/obj/item/gun/ballistic/revolver/syndicate/cowboy = 1,
		/obj/item/ammo_box/a357 = 2,
	), src)
