/datum/outfit/assaultops
	name = "Special Ops - Default"

	uniform = /obj/item/clothing/under/syndicate/sniper
	shoes = /obj/item/clothing/shoes/jackboots
	gloves =  /obj/item/clothing/gloves/combat
	back = /obj/item/storage/backpack/chameleon
	ears = /obj/item/radio/headset/syndicate/alt
	glasses = /obj/item/clothing/glasses/sunglasses
	mask = /obj/item/clothing/mask/gas/sechailer/syndicate

	l_pocket = /obj/item/switchblade

	id = /obj/item/card/id/advanced/chameleon
	id_trim = /datum/id_trim/chameleon/operative
	implants = list(/obj/item/implant/weapons_auth, /obj/item/implant/explosive, /obj/item/implant/tacmap/heads_of_staff)

	box = /obj/item/storage/box/survival/operative

/datum/outfit/assaultops/post_equip(mob/living/carbon/human/equipping_human)
	var/obj/item/uplink/nuclear/uplink = new(equipping_human, equipping_human.key, 25)
	equipping_human.equip_to_slot_or_del(uplink, ITEM_SLOT_RPOCKET)

	var/obj/item/radio/radio = equipping_human.ears
	radio.set_frequency(FREQ_SYNDICATE)
	radio.freqlock = TRUE
	radio.command = TRUE

	var/obj/item/implant/weapons_auth/weapons_authorisation = new/obj/item/implant/weapons_auth(equipping_human)
	weapons_authorisation.implant(equipping_human)

	var/obj/item/implant/explosive/explosive_implant = new/obj/item/implant/explosive(equipping_human)
	explosive_implant.implant(equipping_human)

	equipping_human.faction |= ROLE_SYNDICATE

	equipping_human.update_icons()

// ICONS FOR PREVIEW USE ONLY

/datum/outfit/assaultops_preview
	name = "Special Ops - Preview ONLY"

	back = /obj/item/mod/control/pre_equipped/empty/covert

/datum/outfit/assaultops_preview_background
	name = "Special Ops - Background Dudes - Preview ONLY"

	uniform = /obj/item/clothing/under/syndicate/sniper
	shoes = /obj/item/clothing/shoes/jackboots
	gloves =  /obj/item/clothing/gloves/combat
	ears = /obj/item/radio/headset/syndicate/alt
	glasses = /obj/item/clothing/glasses/sunglasses
	mask = /obj/item/clothing/mask/gas/sechailer/syndicate
