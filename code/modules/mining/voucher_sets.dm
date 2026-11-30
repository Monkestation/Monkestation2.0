/**
 * # Voucher Set
 *
 * A set consisting of a various equipment that can be then used as a reward for redeeming a mining voucher.
 *
 */
/datum/voucher_set
	/// Name of the set
	var/name
	/// Description of the set
	var/description
	/// Icon of the set
	var/icon
	/// Icon state of the set
	var/icon_state
	/// List of items contained in the set
	var/list/set_items = list()

/datum/voucher_set/mining/crusher_kit //monkestation edit
	name = "Crusher Kit"
	description = "Contains a kinetic crusher and a pocket fire extinguisher. Kinetic crusher is a versatile melee mining tool capable both of mining and fighting local fauna, however it is difficult to use effectively for anyone but most skilled and/or suicidal miners."
	icon = 'icons/obj/mining.dmi'
	icon_state = "crusher"
	set_items = list(
		/obj/item/extinguisher/mini,
		/obj/item/kinetic_crusher,
		)

/datum/voucher_set/mining/extraction_kit //monkestation edit
	name = "Extraction and Rescue Kit"
	description = "Contains a fulton extraction pack and a beacon signaller, which allows you to send back home minerals, items and dead bodies without having to use the mining shuttle. And as a bonus, you get 30 marker beacons to help you better mark your path."
	icon = 'icons/obj/fulton.dmi'
	icon_state = "extraction_pack"
	set_items = list(
		/obj/item/extraction_pack,
		/obj/item/fulton_core,
		/obj/item/stack/marker_beacon/thirty,
		)

/datum/voucher_set/mining/resonator_kit //monkestation edit
	name = "Resonator Kit"
	description = "Contains a resonator and a pocket fire extinguisher. Resonator is a handheld device that creates small fields of energy that resonate until they detonate, crushing rock. It does increased damage in low pressure."
	icon = 'icons/obj/mining.dmi'
	icon_state = "resonator"
	set_items = list(
		/obj/item/extinguisher/mini,
		/obj/item/resonator,
		)

/datum/voucher_set/mining/survival_capsule //monkestation edit
	name = "Survival Capsule and Explorer's Webbing"
	description = "Contains an explorer's webbing, which allows you to carry even more mining equipment and already has a spare shelter capsule in it."
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "explorer1"
	set_items = list(
		/obj/item/storage/belt/mining/vendor,
		)

/datum/voucher_set/mining/minebot_kit //monkestation edit
	name = "Minebot Kit"
	description = "Contains a little minebot companion that helps you in storing ore and hunting wildlife. Also comes with an upgraded industrial welding tool (80u), a welding mask and a KA modkit that allows shots to pass through the minebot."
	icon = 'icons/mob/silicon/aibots.dmi'
	icon_state = "mining_drone"
	set_items = list(
		/mob/living/basic/mining_drone,
		/obj/item/weldingtool/hugetank,
		/obj/item/clothing/head/utility/welding,
		/obj/item/borg/upgrade/modkit/minebot_passthrough,
		)

/datum/voucher_set/mining/conscription_kit //monkestation edit
	name = "Mining Conscription Kit"
	description = "Contains a whole new mining starter kit for one crewmember, consisting of a proto-kinetic accelerator, a survival knife, a seclite, an explorer's suit, a mesons, an automatic mining scanner, a mining satchel, a gas mask, a mining radio key and a special ID card with a basic mining access."
	icon = 'icons/obj/storage/backpack.dmi'
	icon_state = "duffel-explorer"
	set_items = list(
		/obj/item/storage/backpack/duffelbag/mining_conscript,
	)

/datum/voucher_set/mining/punching_mitts
	name = "Punching Mitts"
	description = "Contains a pair of punching mitts for turning the local wilderness into the local gravel pit with your BARE HANDS."
	icon = 'icons/obj/clothing/gloves.dmi'
	icon_state = "punch_mitts"
	set_items = list(
		/obj/item/clothing/gloves/fingerless/punch_mitts,
		/obj/item/clothing/head/cowboy,
	)

// monkestation explorer vouchers
/datum/voucher_set/explorer

/datum/voucher_set/explorer/retro_laser
	name = "Laser Gun Kit"
	description = "Contains a low capacity but recharging laser gun, and a knife and flashlight to attach to it. It's firing pin won't work on the station or in NanoTrasen controlled space. No connection has been found by NT to any alleged 'war crimes' and the distrubition of this weapon to an incredibly accident prone workforce."
	icon = 'icons/obj/guns/explorer.dmi'
	icon_state = "explorer"
	set_items = list(
		/obj/item/gun/energy/laser/explorer,
		/obj/item/flashlight/seclite,
		/obj/item/knife/combat/survival,
		)

/datum/voucher_set/explorer/extraction_kit
	name = "Medevac Kit"
	description = "Contains some fulton extraction packs and a beacon signaller, which allows you to send back dead bodies using your cargo teleporter. Smack the cargo teleporter with the fulton packs, and set up the signaller in a safe place. Comes with a regular first aid kit."
	icon = 'icons/obj/fulton.dmi'
	icon_state = "extraction_pack"
	set_items = list(
		/obj/item/extraction_pack,
		/obj/item/fulton_core,
		/obj/item/storage/medkit/regular,
		)

/datum/voucher_set/explorer/survival_capsule
	name = "Survival Kit"
	description = "Contains an explorer's webbing with a surival capsule inside, a tube of ointment for burns, a roll of sutures for bruises and a coagulant injector for bleeding."
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "explorer1"
	set_items = list(
		/obj/item/storage/belt/mining/vendor,
		/obj/item/stack/medical/ointment = 1,
		/obj/item/stack/medical/suture = 1,
		/obj/item/reagent_containers/medipen/deforest/coagulants,
		)

/datum/voucher_set/explorer/breacher_kit
	name = "Breaching Kit"
	description = "Contains three breaching charges. Like c-4, but cannot be attached to living things."
	icon = 'icons/obj/items/breachingcharge.dmi'
	icon_state = "breaching-charge0"
	set_items = list(
		/obj/item/grenade/c4/explosivecharge,
		/obj/item/grenade/c4/explosivecharge,
		/obj/item/grenade/c4/explosivecharge,
		)

/datum/voucher_set/explorer/outback
	name = "Bushman Kit"
	description = "Contains a robust bowie knife and sheathe to keep it secure. Comes with a stocked frontier medical kit for tending your injuries."
	icon = 'monkestation/code/modules/blueshift/icons/bowie.dmi'
	icon_state = "bowiehand"
	set_items = list(
		/obj/item/storage/belt/bowie_sheath,
		/obj/item/storage/medkit/frontier/stocked,
		/obj/item/clothing/head/cowboy/brown,
		)

/datum/voucher_set/explorer/first_mate
	name = "Explorer Conscription Kit"
	description = "The captain of every voyage needs a trusty right hand spaceman. Bring a buddy along into the abyss with a duffel bag containing a spare mining hardsuit, jetpack, gps device, a proto-kinetic accelerator, a survival knife, a seclite, a mesons, an automatic mining scanner, a mining satchel, a gas mask, a mining radio key and a special ID card with a basic mining access."
	icon = 'icons/obj/storage/backpack.dmi'
	icon_state = "duffel-explorer"
	set_items = list(
		/obj/item/storage/backpack/duffelbag/explorer_conscript = 1,
		)

/obj/item/card/id/advanced/explorer
	name = "explorer ID"
	trim = /datum/id_trim/job/explorer/spare

/obj/item/storage/backpack/duffelbag/explorer_conscript
	name = "explorer conscription kit"
	desc = "A kit containing everything a crewmember needs to join the exploration force."
	icon = 'icons/obj/storage/backpack.dmi'
	icon_state = "duffel-explorer"
	inhand_icon_state = "duffel-explorer"

/obj/item/storage/backpack/duffelbag/explorer_conscript/PopulateContents()
	new /obj/item/clothing/glasses/meson(src)
	new /obj/item/t_scanner/adv_mining_scanner/lesser(src)
	new /obj/item/storage/bag/ore(src)
	new /obj/item/storage/box/emergency_eva/explorer(src)
	new /obj/item/encryptionkey/headset_mining(src)
	new /obj/item/clothing/mask/gas/explorer(src)
	new /obj/item/card/id/advanced/explorer(src)
	new /obj/item/gun/energy/recharge/kinetic_accelerator(src)
	new /obj/item/knife/combat/survival(src)
	new /obj/item/flashlight/seclite(src)
	new /obj/item/cargo_teleporter(src)

/datum/voucher_set/explorer/conscription_kit
	name = "Lavaland Kit"
	description = "Contains the classic lavaland mining kit, and a proto-kinetic crusher for exploring the lavaland wastes. Consisting of a proto-kinetic accelerator, a survival knife, a seclite, an explorer's suit, a mesons, an automatic mining scanner, a mining satchel, a gas mask, a mining radio key and a special ID card with a basic mining access."
	icon = 'icons/obj/mining.dmi'
	icon_state = "crusher"
	set_items = list(
		/obj/item/storage/backpack/duffelbag/mining_conscript,
		/obj/item/kinetic_crusher,
	)

//categories
/datum/voucher_set/security

/datum/voucher_set/security/primary

/datum/voucher_set/security/utility

/datum/voucher_set/security/brig_physician

/datum/voucher_set/security/assistant //don't know a better name

/datum/voucher_set/security/primary/disabler
	name = "Disabler"
	description = "The standard issue energy gun of Nanotrasen security forces. Comes with it's own holster."
	icon = 'icons/obj/weapons/guns/energy.dmi'
	icon_state = "disabler"
	set_items = list(
		/obj/item/storage/belt/holster/energy/disabler,
		/obj/item/gun/energy/disabler,
		)

/datum/voucher_set/security/primary/advanced_taser
	name = "Hybrid Taser"
	description = "A dual-mode taser designed to fire both short-range high-power electrodes and long-range disabler beams."
	icon = 'icons/obj/weapons/guns/energy.dmi'
	icon_state = "advtaser"
	set_items = list(
		/obj/item/gun/energy/e_gun/advtaser,
		)

/datum/voucher_set/security/primary/disabler_smg
	name = "Disabler SMG"
	description = "An automatic disabler variant, as opposed to the conventional model, boasts a higher ammunition capacity at the cost of slightly reduced beam effectiveness."
	icon = 'icons/obj/weapons/guns/energy.dmi'
	icon_state = "disabler_smg"
	set_items = list(
		/obj/item/gun/energy/disabler/smg,
		)

/datum/voucher_set/security/primary/paco
	name = "Paco"
	description = "A modern and reliable sidearm for the soldier in the field. Commonly issued as a sidearm to Security Officers. Uses standard and rubber .35 Auto and high capacity magazines. Comes with its own holster."
	icon = 'monkestation/code/modules/security/icons/paco_ammo.dmi'
	icon_state = "35r-16"
	set_items = list(
		/obj/item/storage/belt/holster/duty,
		/obj/item/gun/ballistic/automatic/pistol/paco/no_mag,
		/obj/item/ammo_box/magazine/m35/rubber,
		/obj/item/ammo_box/magazine/m35/rubber,
		)

/datum/voucher_set/security/primary/strobe_shield
	name = "Strobe Shield"
	description = "A shield with a built in, high intensity light capable of blinding and disorienting suspects. Takes regular handheld flashes as bulbs."
	icon = 'icons/obj/weapons/shields.dmi'
	icon_state = "flashshield"
	set_items = list(
		/obj/item/shield/riot/flash,
		)

/datum/voucher_set/security/primary/judo // Paradise port
	name = "Judo Belt"
	description = "A belt that uses nanomachines to allow you to perform Judo while worn. Fight crime with your fists."
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "judobelt"
	set_items = list(
		/obj/item/storage/belt/security/blueshield/corpjudo,
	)

/datum/voucher_set/security/utility/nv_hud
	name = "Night Vision Security HUD"
	description = "An advanced heads-up display that provides ID data and vision in complete darkness."
	icon = 'icons/obj/clothing/glasses.dmi'
	icon_state = "securityhudnight"
	set_items = list(
		/obj/item/clothing/glasses/hud/security/night,
		)

/datum/voucher_set/security/utility/sec_projector
	name = "Security Holobarrier Projector"
	description = "A holographic projector that creates holographic security barriers along with holographic handcuffs."
	icon = 'icons/obj/devices/tool.dmi'
	icon_state = "signmaker_sec"
	set_items = list(
		/obj/item/holosign_creator/security,
		)

/datum/voucher_set/security/utility/citationinator
	name = "Citationinator"
	description = "A cheaply made plastic handheld doohickey, capable of issuing fines to ner-do-wells, and printing out a slip of paper with the details of the fine."
	icon = 'icons/obj/items/secass.dmi'
	icon_state = "doohickey_closed"
	set_items = list(
		/obj/item/citationinator,
		)

/datum/voucher_set/security/utility/donut_box
	name = "Variety Box of Donuts"
	description = "Tantalizing..."
	icon = 'icons/obj/food/donuts.dmi'
	icon_state = "donutbox"
	set_items = list(
		/obj/item/storage/fancy/donut_box/random,
		/obj/item/reagent_containers/cup/glass/coffee,
		)

/datum/voucher_set/security/utility/smokebombs
	name = "Box of Smoke Grenades"
	description = "<B>WARNING: %$#SYTEM_ERROR#$#.</B>"
	icon = 'icons/obj/weapons/grenade.dmi'
	icon_state = "smokered"
	set_items = list(
		/obj/item/storage/box/sec_smokebomb,
		)

/datum/voucher_set/security/utility/barrier
	name = "Barrier Grenades"
	description = "Three barrier grenades."
	icon = 'icons/obj/weapons/grenade.dmi'
	icon_state = "wallbang"
	set_items = list(
		/obj/item/grenade/barrier,
		/obj/item/grenade/barrier,
		/obj/item/grenade/barrier,
		)

/datum/voucher_set/security/utility/webbing
	name = "Security Webbing"
	description = "Unique and versatile chest rig, can hold security gear."
	icon = 'icons/obj/clothing/belts.dmi'
	icon_state = "securitywebbing"
	set_items = list(
		/obj/item/storage/belt/security/webbing,
		)

/datum/voucher_set/security/utility/justice_helmet
	name = "Helmet of Justice"
	description = "Crime fears the helmet of justice."
	icon = 'icons/obj/clothing/head/helmet.dmi'
	icon_state = "justice"
	set_items = list(
		/obj/item/clothing/mask/gas/sechailer/swat,
		/obj/item/clothing/head/helmet/toggleable/justice,
		)

/datum/voucher_set/security/utility/pinpointer_pairs
	name = "Pinpointer Pair"
	description = "A pair of handheld tracking devices that lock onto the other half of the matching pair."
	icon = 'icons/obj/device.dmi'
	icon_state = "pinpointer"
	set_items = list(
		/obj/item/storage/box/pinpointer_pairs,
		)

/datum/voucher_set/security/utility/tackling_gloves
	name = "Gripper Gloves"
	description = "Special gloves that manipulate the blood vessels in the wearer's hands, granting them the ability to launch headfirst into walls."
	icon = 'icons/obj/clothing/gloves.dmi'
	icon_state = "tackle"
	set_items = list(
		/obj/item/clothing/gloves/tackler,
		)

/datum/voucher_set/security/utility/swat
	name = "SWAT Helmet"
	description = "An extremely robust helmet with the Nanotrasen logo emblazoned on the top."
	icon = 'icons/obj/clothing/head/helmet.dmi'
	icon_state = "swat"
	set_items = list(
		/obj/item/clothing/mask/gas/sechailer/swat,
		/obj/item/clothing/head/helmet/swat/nanotrasen,
		)

/datum/voucher_set/security/utility/laptop
	name = "Security Laptop"
	description = "A laptop pre-loaded with security software."
	icon = 'icons/obj/devices/modular_laptop.dmi'
	icon_state = "laptop-closed"
	set_items = list(
		/obj/item/modular_computer/laptop/preset/security,
	)

/obj/item/modular_computer/laptop/preset/security
	starting_programs = list(
		/datum/computer_file/program/chatclient,
		/datum/computer_file/program/crew_manifest,
		/datum/computer_file/program/records/security,
		/datum/computer_file/program/secureye,
	)

/// Security Assistant Kits
/obj/item/storage/box/security_kit
	name = "boxed security kit"
	desc = "A specially marked box."
	icon_state = "secbox"
	illustration = "ntlogo"

/datum/voucher_set/security/assistant/nightwatch
	name = "Nightwatch Kit"
	description = "All the clothing you will need to stay warm patrolling the darker out of sight areas of the station."
	icon = 'icons/obj/clothing/suits/wintercoat.dmi'
	icon_state = "coatsecurity"
	set_items = list(
		/obj/item/storage/box/security_kit/nightwatch,
	)

/obj/item/storage/box/security_kit/nightwatch/PopulateContents()
	new /obj/item/clothing/head/soft/sec(src)
	new /obj/item/clothing/mask/thermal_balaclava(src)
	new /obj/item/clothing/suit/hooded/wintercoat/security(src)
	new /obj/item/clothing/gloves/color/black(src)
	new /obj/item/radio/off(src)
	new /obj/item/crowbar/red(src)
	new /obj/item/flashlight/seclite(src)
	new /obj/item/modular_computer/laptop/preset/security(src)
	new /obj/item/storage/fancy/donut_box(src)
	new /obj/item/reagent_containers/cup/glass/coffee(src)

/datum/voucher_set/security/assistant/brig
	name = "Brig Assistant Kit"
	description = "A collection of tools to assist in the operation of the perma wing and watch over prisoners."
	icon = 'icons/obj/toys/plushes.dmi'
	icon_state = "pkplush"
	set_items = list(
		/obj/item/storage/box/security_kit/brig_assistant,
		)

/obj/item/storage/box/security_kit/brig_assistant/PopulateContents()
	new /obj/item/clothing/head/soft/sec(src)
	new /obj/item/cargo_teleporter(src)
	new /obj/item/clipboard(src)
	new /obj/item/storage/crayons(src)
	new /obj/item/storage/box/hug/plushes(src)
	new /obj/item/modular_computer/laptop/preset/security(src)
	new /obj/item/storage/medkit/regular(src)
	new /obj/item/storage/pill_bottle/mannitol(src)
	new /obj/item/storage/pill_bottle/neurine(src)

/datum/voucher_set/security/assistant/detective
	name = "Forensics Assistant Kit"
	description = "Serial litterer on the loose? This will help you track them down."
	icon = 'icons/obj/device.dmi'
	icon_state = "tape_red"
	set_items = list(
		/obj/item/storage/box/security_kit/detective,
		)

/obj/item/storage/box/security_kit/detective/PopulateContents()
	new /obj/item/camera(src)
	new /obj/item/taperecorder(src)
	new /obj/item/tape/random(src)
	new /obj/item/folder/red(src)
	new /obj/item/clipboard(src)
	new /obj/item/storage/box/evidence(src)
	new /obj/item/toy/crayon/white(src)
	new /obj/item/binoculars(src)
	new /obj/item/clothing/under/rank/security/detective/kim(src)
	new /obj/item/clothing/suit/jacket/det_suit/kim(src)
	new /obj/item/clothing/shoes/kim(src)
	new /obj/item/clothing/gloves/kim(src)
	new /obj/item/clothing/glasses/regular/kim(src)
	new /obj/item/storage/fancy/cigarettes/cigpack_candy(src)
	new /obj/item/lighter/greyscale(src)
	new /obj/item/clothing/gloves/latex(src)

/datum/voucher_set/security/assistant/buddy_cop
	name = "Buddy Cop Kit"
	description = "Pair up with a security officer and help them in their day to day duties."
	icon = 'icons/obj/clothing/hats.dmi'
	icon_state = "helmet"
	set_items = list(
		/obj/item/storage/box/security_kit/buddycop,
		)

/obj/item/storage/box/security_kit/buddycop/PopulateContents()
	new /obj/item/clothing/head/helmet/surplus(src)
	new /obj/item/clothing/suit/armor/surplus(src)
	new /obj/item/clothing/glasses/sunglasses(src)
	new /obj/item/gun/energy/taser/old(src)
	new /obj/item/storage/box/pinpointer_pairs(src)
	new /obj/item/book/manual/wiki/security_space_law(src)
