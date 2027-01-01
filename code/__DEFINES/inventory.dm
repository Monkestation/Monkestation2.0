/*ALL DEFINES RELATED TO INVENTORY OBJECTS, MANAGEMENT, ETC, GO HERE*/

//ITEM INVENTORY WEIGHT, FOR w_class
/// Usually items smaller then a human hand, (e.g. playing cards, lighter, scalpel, coins/holochips)
#define WEIGHT_CLASS_TINY 1
/// Pockets can hold small and tiny items, (e.g. flashlight, multitool, grenades, GPS device)
#define WEIGHT_CLASS_SMALL 2
/// Standard backpacks can carry tiny, small & normal items, (e.g. fire extinguisher, stun baton, gas mask, metal sheets)
#define WEIGHT_CLASS_NORMAL 3
/// Items that can be wielded or equipped but not stored in an inventory, (e.g. defibrillator, backpack, space suits)
#define WEIGHT_CLASS_BULKY 4
/// Usually represents objects that require two hands to operate, (e.g. shotgun, two-handed melee weapons)
#define WEIGHT_CLASS_HUGE 5
/// Essentially means it cannot be picked up or placed in an inventory, (e.g. mech parts, safe)
#define WEIGHT_CLASS_GIGANTIC 6

/// Weight class that can fit in pockets
#define POCKET_WEIGHT_CLASS WEIGHT_CLASS_SMALL

//Inventory depth: limits how many nested storage items you can access directly.
//1: stuff in mob, 2: stuff in backpack, 3: stuff in box in backpack, etc
#define INVENTORY_DEPTH 3
#define STORAGE_VIEW_DEPTH 2

//ITEM INVENTORY SLOT BITMASKS
/// Suit slot (armors, costumes, space suits, etc.)
#define ITEM_SLOT_OCLOTHING (1<<0)
/// Jumpsuit slot
#define ITEM_SLOT_ICLOTHING (1<<1)
/// Glove slot
#define ITEM_SLOT_GLOVES (1<<2)
/// Glasses slot
#define ITEM_SLOT_EYES (1<<3)
/// Ear slot (radios, earmuffs)
#define ITEM_SLOT_EARS (1<<4)
/// Mask slot
#define ITEM_SLOT_MASK (1<<5)
/// Head slot (helmets, hats, etc.)
#define ITEM_SLOT_HEAD (1<<6)
/// Shoe slot
#define ITEM_SLOT_FEET (1<<7)
/// ID slot
#define ITEM_SLOT_ID (1<<8)
/// Belt slot
#define ITEM_SLOT_BELT (1<<9)
/// Back slot
#define ITEM_SLOT_BACK (1<<10)
/// Dextrous simplemob "hands" (used for Drones and Dextrous Guardians)
#define ITEM_SLOT_DEX_STORAGE (1<<11)
/// Neck slot (ties, bedsheets, scarves)
#define ITEM_SLOT_NECK (1<<12)
/// A character's hand slots
#define ITEM_SLOT_HANDS (1<<13)
/// Inside of a character's backpack
#define ITEM_SLOT_BACKPACK (1<<14)
/// Suit Storage slot
#define ITEM_SLOT_SUITSTORE (1<<15)
/// Left Pocket slot
#define ITEM_SLOT_LPOCKET (1<<16)
/// Right Pocket slot
#define ITEM_SLOT_RPOCKET (1<<17)
/// Handcuff slot
#define ITEM_SLOT_HANDCUFFED (1<<18)
/// Legcuff slot (bolas, beartraps)
#define ITEM_SLOT_LEGCUFFED (1<<19)

/// Total amount of slots
#define SLOTS_AMT 20 // Keep this up to date!

//SLOT GROUP HELPERS
#define ITEM_SLOT_POCKETS (ITEM_SLOT_LPOCKET|ITEM_SLOT_RPOCKET)
/// Slots that are physically on you
#define ITEM_SLOT_ON_BODY (ITEM_SLOT_ICLOTHING | ITEM_SLOT_OCLOTHING | ITEM_SLOT_GLOVES | ITEM_SLOT_EYES | ITEM_SLOT_EARS | \
	ITEM_SLOT_MASK | ITEM_SLOT_HEAD | ITEM_SLOT_FEET | ITEM_SLOT_ID | ITEM_SLOT_BELT | ITEM_SLOT_BACK | ITEM_SLOT_NECK )

//Bit flags for the flags_inv variable, which determine when a piece of clothing hides another. IE a helmet hiding glasses.
//Make sure to update obscured_slots if you add more.
#define HIDEGLOVES (1<<0)
#define HIDESUITSTORAGE (1<<1)
#define HIDEJUMPSUIT (1<<2) //these first four are only used in exterior suits
#define HIDESHOES (1<<3)
#define HIDEMASK (1<<4) //these next seven are only used in masks and headgear.
#define HIDEEARS (1<<5) // (ears means headsets and such)
#define HIDEEYES (1<<6) // Whether eyes and glasses are hidden
#define HIDEFACE (1<<7) // Whether we appear as unknown.
#define HIDEHAIR (1<<8)
#define HIDEFACIALHAIR (1<<9)
#define HIDENECK (1<<10)
/// for wigs, only obscures the headgear
#define HIDEHEADGEAR (1<<11)
///for lizard snouts, because some HIDEFACE clothes don't actually conceal that portion of the head.
#define HIDESNOUT (1<<12)
///hides mutant/moth wings, does not apply to functional wings
#define HIDEMUTWINGS (1<<13)
///hides belts and riggings
#define HIDEBELT (1<<14)
///hides antennae
#define HIDEANTENNAE (1<<15)
///hides tails
#define HIDETAIL (1<<16)

/// Hides every head feature covered by full-head masks, excluding the eyes
#define HIDE_ALL_HEAD (HIDEFACE|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT|HIDENECK|HIDEANTENNAE|HIDEHEADGEAR)

//Bitflags for hair appendage zones
#define HAIR_APPENDAGE_FRONT (1<<0)
#define HAIR_APPENDAGE_LEFT (1<<1)
#define HAIR_APPENDAGE_RIGHT (1<<2)
#define HAIR_APPENDAGE_REAR (1<<3)
#define HAIR_APPENDAGE_TOP (1<<4)
#define HAIR_APPENDAGE_HANGING_FRONT (1<<5)
#define HAIR_APPENDAGE_HANGING_REAR (1<<6)
#define HAIR_APPENDAGE_ALL (HAIR_APPENDAGE_FRONT|HAIR_APPENDAGE_LEFT|HAIR_APPENDAGE_RIGHT|HAIR_APPENDAGE_REAR|HAIR_APPENDAGE_TOP|HAIR_APPENDAGE_HANGING_FRONT|HAIR_APPENDAGE_HANGING_REAR)

//bitflags for clothing coverage - also used for limbs
#define HEAD (1<<0)
#define CHEST (1<<1)
#define GROIN (1<<2)
#define LEG_LEFT (1<<3)
#define LEG_RIGHT (1<<4)
#define LEGS (LEG_LEFT | LEG_RIGHT)
#define FOOT_LEFT (1<<5)
#define FOOT_RIGHT (1<<6)
#define FEET (FOOT_LEFT | FOOT_RIGHT)
#define ARM_LEFT (1<<7)
#define ARM_RIGHT (1<<8)
#define ARMS (ARM_LEFT | ARM_RIGHT)
#define HAND_LEFT (1<<9)
#define HAND_RIGHT (1<<10)
#define HANDS (HAND_LEFT | HAND_RIGHT)
#define NECK (1<<11)
#define FULL_BODY (~0)

//defines for the index of hands
#define LEFT_HANDS 1
#define RIGHT_HANDS 2
/// Checks if the value is "right" - same as ISEVEN, but used primarily for hand or foot index contexts
#define IS_RIGHT_INDEX(value) (value % 2 == 0)
/// Checks if the value is "left" - same as ISODD, but used primarily for hand or foot index contexts
#define IS_LEFT_INDEX(value) (value % 2 != 0)

//flags for female outfits: How much the game can safely "take off" the uniform without it looking weird
/// For when there's simply no need for a female version of this uniform.
#define NO_FEMALE_UNIFORM 0
/// For the game to take off everything, disregards other flags.
#define FEMALE_UNIFORM_FULL (1<<0)
/// For when you really need to avoid the game cutting off that one pixel between the legs, to avoid the comeback of the infamous "dixel".
#define FEMALE_UNIFORM_TOP_ONLY (1<<1)
/// For when you don't want the "breast" effect to be applied (the one that cuts two pixels in the middle of the front of the uniform when facing east or west).
#define FEMALE_UNIFORM_NO_BREASTS (1<<2)

//flags for alternate styles: These are hard sprited so don't set this if you didn't put the effort in
#define NORMAL_STYLE 0
#define ALT_STYLE 1
#define DIGITIGRADE_STYLE 2

///Inventory slots that can be blacklisted by a species from being equipped into
DEFINE_BITFIELD(no_equip_flags, list(
	"EXOSUIT" = ITEM_SLOT_OCLOTHING,
	"JUMPSUIT" = ITEM_SLOT_ICLOTHING,
	"GLOVES" = ITEM_SLOT_GLOVES,
	"GLASSES" = ITEM_SLOT_EYES,
	"EARPIECES" = ITEM_SLOT_EARS,
	"MASKS" = ITEM_SLOT_MASK,
	"HATS" = ITEM_SLOT_HEAD,
	"SHOES" = ITEM_SLOT_FEET,
	"BACKPACKS" = ITEM_SLOT_BACK,
	"TIES" = ITEM_SLOT_NECK,
))

//Flags (actual flags, fucker ^) for /obj/item/var/supports_variations_flags
///Has a sprite for digitigrade legs specifically.
#define CLOTHING_DIGITIGRADE_VARIATION (1<<0)
///The sprite works fine for digitigrade legs as-is.
#define CLOTHING_DIGITIGRADE_VARIATION_NO_NEW_ICON (1<<1)
/// Auto-generates the leg portion of the sprite with GAGS
#define CLOTHING_DIGITIGRADE_MASK (1<<2)
/// All variation flags which render "correctly" on a digitigrade leg setup
#define DIGITIGRADE_VARIATIONS (CLOTHING_DIGITIGRADE_VARIATION|CLOTHING_DIGITIGRADE_VARIATION_NO_NEW_ICON|CLOTHING_DIGITIGRADE_MASK)
/// The clothing flag which cuts away the legs
#define CLOTHING_CERULEAN_MASK_LEGS (1<<3)
///The clothing flag which cuts pixels between the legs
#define CLOTHING_CERULEAN_MASK_INBETWEEN (1<<4)
/// All variation flags which can render on cerulean bodyshapes
#define CERULEAN_MASKING (CLOTHING_CERULEAN_MASK_LEGS|CLOTHING_CERULEAN_MASK_INBETWEEN)

//flags for covering body parts
#define GLASSESCOVERSEYES (1<<0)
#define MASKCOVERSEYES (1<<1) // get rid of some of the other stupidness in these flags
#define HEADCOVERSEYES (1<<2) // feel free to realloc these numbers for other purposes
#define MASKCOVERSMOUTH (1<<3) // on other items, these are just for mask/head
#define HEADCOVERSMOUTH (1<<4)
#define PEPPERPROOF (1<<5) //protects against pepperspray
#define ALLOW_SURGERY_THROUGH (1<<6) //item will not obstruct body part access, such as for surgery, despite covering the body part

#define TINT_DARKENED 2 //Threshold of tint level to apply weld mask overlay
#define TINT_BLIND 3 //Threshold of tint level to obscure vision fully

// defines for AFK theft
/// How many messages you can remember while logged out before you stop remembering new ones
#define AFK_THEFT_MAX_MESSAGES 10
/// If someone logs back in and there are entries older than this, just tell them they can't remember who it was or when
#define AFK_THEFT_FORGET_DETAILS_TIME (5 MINUTES)
/// The index of the entry in 'afk_thefts' with the person's visible name at the time
#define AFK_THEFT_NAME 1
/// The index of the entry in 'afk_thefts' with the text
#define AFK_THEFT_MESSAGE 2
/// The index of the entry in 'afk_thefts' with the time it happened
#define AFK_THEFT_TIME 3

/// String for items placed into the left pocket.
#define LOCATION_LPOCKET "in your left pocket"
/// String for items placed into the right pocket
#define LOCATION_RPOCKET "in your right pocket"
/// String for items placed into the backpack.
#define LOCATION_BACKPACK "in your backpack"
/// String for items placed into the hands.
#define LOCATION_HANDS "in your hands"
/// String for items placed in the glove slot.
#define LOCATION_GLOVES "on your hands"
/// String for items placed in the eye/glasses slot.
#define LOCATION_EYES "covering your eyes"
/// Items placed in the mask slot.
#define LOCATION_MASK "covering your face"
/// String for items placed on the head/hat slot.
#define LOCATION_HEAD "on your head"
/// String for items placed in the neck slot.
#define LOCATION_NECK "around your neck"
/// String for items placed in the id slot
#define LOCATION_ID "in your ID slot"

/// A list of things that any suit storage can hold
/// Should consist of ubiquitous, non-specialized items
/// or items that are meant to be "suit storage agnostic" as
/// a benefit, which of the time of this commit only applies
/// to the captain's jetpack, here
GLOBAL_LIST_INIT(any_suit_storage, typecacheof(list(
	/obj/item/clipboard,
	/obj/item/flashlight,
	/obj/item/tank/internals/emergency_oxygen,
	/obj/item/tank/internals/plasmaman,
	/obj/item/vaporizer,
	/obj/item/lighter,
	/obj/item/pen,
	/obj/item/modular_computer/pda,
	/obj/item/toy,
	/obj/item/radio,
	/obj/item/storage/bag/books,
	/obj/item/storage/fancy/cigarettes,
	/obj/item/tank/jetpack/oxygen/captain,
	/obj/item/stack/spacecash,
	/obj/item/storage/wallet,
	/obj/item/folder,
	/obj/item/storage/box/matches,
	/obj/item/clothing/mask/cigarette,
	/obj/item/gun/energy/laser/bluetag,
	/obj/item/gun/energy/laser/redtag,
	/obj/item/storage/belt/holster
)))

//Allowed equipment lists for security vests.

GLOBAL_LIST_INIT(detective_vest_allowed, list(
	/obj/item/ammo_box,
	/obj/item/ammo_casing,
	/obj/item/detective_scanner,
	/obj/item/flashlight,
	/obj/item/gun/ballistic,
	/obj/item/gun/energy,
	/obj/item/gun/microfusion,
	/obj/item/lighter,
	/obj/item/melee/baton,
	/obj/item/reagent_containers/spray/pepper,
	/obj/item/restraints/handcuffs,
	/obj/item/storage/fancy/cigarettes,
	/obj/item/taperecorder,
	/obj/item/tank/internals/emergency_oxygen,
	/obj/item/tank/internals/plasmaman,
	/obj/item/vaporizer,
	/obj/item/storage/belt/holster/detective,
	/obj/item/storage/belt/holster/nukie,
	/obj/item/storage/belt/holster/energy,
	/obj/item/gun/energy/laser/scatter/shotty/compact,
))

GLOBAL_LIST_INIT(security_vest_allowed, list(
	/obj/item/ammo_box,
	/obj/item/ammo_casing,
	/obj/item/flashlight,
	/obj/item/gun/ballistic,
	/obj/item/gun/energy,
	/obj/item/gun/microfusion,
	/obj/item/knife/combat,
	/obj/item/melee/baton,
	/obj/item/reagent_containers/spray/pepper,
	/obj/item/restraints/handcuffs,
	/obj/item/tank/internals/emergency_oxygen,
	/obj/item/tank/internals/plasmaman,
	/obj/item/vaporizer,
	/obj/item/storage/belt/holster/detective,
	/obj/item/storage/belt/holster/nukie,
	/obj/item/storage/belt/holster/energy,
	/obj/item/clothing/mask/breath/sec_bandana,
	/obj/item/gun/energy/laser/scatter/shotty/compact,
))

GLOBAL_LIST_INIT(security_wintercoat_allowed, list(
	/obj/item/ammo_box,
	/obj/item/ammo_casing,
	/obj/item/gun/ballistic,
	/obj/item/gun/energy,
	/obj/item/gun/microfusion,
	/obj/item/melee/baton,
	/obj/item/reagent_containers/spray/pepper,
	/obj/item/restraints/handcuffs,
	/obj/item/storage/belt/holster/detective,
	/obj/item/storage/belt/holster/nukie,
	/obj/item/storage/belt/holster/energy,
	/obj/item/gun/energy/laser/scatter/shotty/compact,
))

//Allowed list for all mining suits

GLOBAL_LIST_INIT(mining_suit_allowed, list(
	/obj/item/t_scanner/adv_mining_scanner,
	/obj/item/melee/cleaving_saw,
	/obj/item/climbing_hook,
	/obj/item/flashlight,
	/obj/item/tank/internals,
	/obj/item/vaporizer,
	/obj/item/gun/energy/recharge/kinetic_accelerator,
	/obj/item/kinetic_crusher,
	/obj/item/knife,
	/obj/item/mining_scanner,
	/obj/item/organ/internal/monster_core,
	/obj/item/storage/bag/ore,
	/obj/item/pickaxe,
	/obj/item/resonator,
	/obj/item/spear,
	/obj/item/tank/jetpack,
	/obj/item/gun/ballistic/shotgun/semiauto/kinetic,
	/obj/item/gun/ballistic/automatic/proto/pksmg/kineticlmg,
	/obj/item/gun/ballistic/shotgun/doublebarrel/kinetic,
	/obj/item/gun/ballistic/automatic/proto/pksmg,
	/obj/item/gun/ballistic/revolver/grenadelauncher/kinetic,
	/obj/item/gun/ballistic/revolver/govmining,
	/obj/item/gun/energy/laser/explorer,
	/obj/item/melee/sledgehammer,
))

/// Allowed list for science winter coats and bio suits.
GLOBAL_LIST_INIT(science_suit_allowed, list(
	/obj/item/analyzer,
	/obj/item/dnainjector,
	/obj/item/hypospray,
	/obj/item/paper,
	/obj/item/reagent_containers/cup/beaker,
	/obj/item/reagent_containers/cup/bottle,
	/obj/item/reagent_containers/cup/tube,
	/obj/item/reagent_containers/dropper,
	/obj/item/reagent_containers/medipen,
	/obj/item/reagent_containers/pill,
	/obj/item/reagent_containers/syringe,
	/obj/item/storage/bag/xeno,
	/obj/item/storage/pill_bottle,
))

/// The items the frontier clothing can hold
GLOBAL_LIST_INIT(colonist_suit_allowed, list(
	/obj/item/ammo_box,
	/obj/item/ammo_casing,
	/obj/item/flashlight,
	/obj/item/gun,
	/obj/item/melee,
	/obj/item/tank/internals,
	/obj/item/storage/belt/holster,
	/obj/item/construction,
	/obj/item/fireaxe,
	/obj/item/pipe_dispenser,
	/obj/item/storage/bag,
	/obj/item/pickaxe,
	/obj/item/resonator,
	/obj/item/t_scanner,
	/obj/item/analyzer,
))

// For [pressure_protected_bodyparts]
#define PRESSURE_HEAD_PROTECTED_BY_EQUIPMENT (1<<0)
#define PRESSURE_CHEST_PROTECTED_BY_EQUIPMENT (1<<1)

#define PRESSURE_EQUIPMENT_FLAGS (PRESSURE_HEAD_PROTECTED_BY_EQUIPMENT | PRESSURE_CHEST_PROTECTED_BY_EQUIPMENT)

DEFINE_BITFIELD(pressure_protected_bodyparts, list(
	"Head (equipment)" = PRESSURE_HEAD_PROTECTED_BY_EQUIPMENT,
	"Chest (equipment)" = PRESSURE_CHEST_PROTECTED_BY_EQUIPMENT,
))
