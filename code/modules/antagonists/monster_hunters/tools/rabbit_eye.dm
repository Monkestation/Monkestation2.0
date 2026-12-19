/obj/item/rabbit_eye
	name = "Rabbit Eye"
	desc = "An item that resonates with trick weapons."
	icon_state = "rabbit_eye"
	icon = 'icons/obj/items/monster_hunter.dmi'
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/obj/item/rabbit_eye/proc/upgrade(obj/item/melee/trick_weapon/weapon, mob/user)
	if(weapon.upgrade_level >= 3)
		user.balloon_alert(user, "already fully upgraded!")
		return
	weapon.upgrade_weapon()
	balloon_alert(user, "[src] crumbles away...")
	playsound(src, 'sound/effects/weaponsmithing.ogg', vol = 50)
	qdel(src)

/// Consumes this eye on an empty Weapon Forge to upgrade The Ordinary Rabbit martial art.
/obj/item/rabbit_eye/proc/upgrade_martial_art(datum/martial_art/ordinary_rabbit/style, mob/user)
	if(!style.upgrade_style())
		user.balloon_alert(user, "already fully upgraded!")
		return
	balloon_alert(user, "[src] crumbles away... (+[style.upgrade_level])")
	playsound(src, 'sound/effects/weaponsmithing.ogg', vol = 50)
	user.add_filter("rabbit_forge_upgrade", 2, outline_filter(size = 2, color = "#c4143c"))
	user.transition_filter("rabbit_forge_upgrade", outline_filter(size = 0, color = "#c4143c"), 0.4 SECONDS)
	addtimer(CALLBACK(user, TYPE_PROC_REF(/datum, remove_filter), "rabbit_forge_upgrade"), 0.4 SECONDS, TIMER_UNIQUE)
	user.log_message("upgraded The Ordinary Rabbit (+[style.upgrade_level]) using a Rabbit Eye", LOG_GAME)
	qdel(src)
