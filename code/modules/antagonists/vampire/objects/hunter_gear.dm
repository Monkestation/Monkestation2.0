/obj/item/clothing/suit/armor/vamphunter
	name = "vampire hunter garb"
	desc = "A weathered longcoat stitched with hidden padding and pockets for stakes, garlic, and scripture. It has seen more than a few long nights."
	allowed = list(
		/obj/item/book/bible,
		/obj/item/book/kindred,
		/obj/item/food/garlic_kimchi,
		/obj/item/food/garlicbread,
		/obj/item/food/grown/garlic,
		/obj/item/reagent_containers/cup/glass/bottle/garlic_extract,
		/obj/item/reagent_containers/cup/glass/bottle/holywater,
		/obj/item/stake,
	)
	icon = 'icons/obj/antags/vampire/vamp_obj.dmi'
	worn_icon = 'icons/mob/clothing/vampire_hunter.dmi'
	icon_state = "monsterhunter"
	inhand_icon_state = null
	body_parts_covered = CHEST|GROIN|LEGS|ARMS
	armor_type = /datum/armor/jacket_curator
	strip_delay = 8 SECONDS
	equip_delay_other = 6 SECONDS

/datum/armor/jacket_curator
	melee = 25
	bullet = 10
	laser = 25
	energy = 10
	acid = 45
	wound =  10

/obj/item/clothing/head/helmet/vamphunter_hat
	name = "vampire hunter hat"
	desc = "A wide-brimmed leather hat scarred by rain, soot, and worse. Pull it low and keep your eyes out of theirs."
	icon = 'icons/obj/antags/vampire/vamp_obj.dmi'
	worn_icon = 'icons/mob/clothing/vampire_hunter.dmi'
	icon_state = "monsterhunterhat"
	inhand_icon_state = null
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDEEYES
	armor_type = /datum/armor/helmet_chaplain
	strip_delay = 8 SECONDS
	dog_fashion = null
