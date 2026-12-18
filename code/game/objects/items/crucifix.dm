/obj/item/clothing/neck/crucifix
	name = "crucifix"
	desc = "A heavy silver crucifix. Held in hand it wards against unholy blood magic; worn at the neck, its blessing scorches any vampire who tries to feed on you."
	w_class = WEIGHT_CLASS_SMALL
	resistance_flags = FIRE_PROOF | ACID_PROOF
	icon = 'icons/obj/antags/vampire/vamp_obj.dmi'
	icon_state = "crucifix"
	worn_icon = 'icons/mob/clothing/donator/neck.dmi'
	worn_icon_state = "cross"

/obj/item/clothing/neck/crucifix/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/anti_magic, \
		antimagic_flags = MAGIC_RESISTANCE_HOLY, \
		inventory_flags = ITEM_SLOT_HANDS, \
	)

/obj/item/clothing/neck/crucifix/rosary
	name = "rosary beads"
	desc = "Strung wooden rosary beads ending in a small crucifix. Held in hand it wards against unholy magic; worn at the neck, it turns away a vampire's bite."
	resistance_flags = FLAMMABLE
	icon_state = "rosary"
