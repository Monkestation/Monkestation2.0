/datum/crafting_recipe/naturalpaper
	name = "Hand-Pressed Paper"
	time = 3 SECONDS
	reqs = list(/datum/reagent/water = 50, /obj/item/stack/sheet/mineral/wood = 1)
	tool_paths = list(/obj/item/hatchet)
	result = /obj/item/paper_bin/bundlenatural
	category = CAT_MISC

/datum/crafting_recipe/clipboard
	name = "Clipboard"
	time = 3 SECONDS
	reqs = list(/obj/item/stack/sheet/mineral/wood = 2, /obj/item/stack/rods = 1)
	tool_paths = list(/obj/item/wirecutters)
	result = /obj/item/clipboard
	category = CAT_MISC

/datum/crafting_recipe/clipboard/white
	name = "White Clipboard"
	result = /obj/item/clipboard/white
	reqs = list(/obj/item/stack/sheet/plastic = 2, /obj/item/stack/rods = 1)

/datum/crafting_recipe/clipboard/black
	name = "Black Clipboard"
	result = /obj/item/clipboard/black
	reqs = list(/obj/item/stack/sheet/iron = 2, /obj/item/stack/rods = 1)

/datum/crafting_recipe/skeleton_key
	name = "Skeleton Key"
	time = 3 SECONDS
	reqs = list(/obj/item/stack/sheet/bone = 5)
	result = /obj/item/skeleton_key
	always_available = FALSE
	category = CAT_MISC

/datum/crafting_recipe/coffee_cartridge
	name = "Bootleg Coffee Cartridge"
	result = /obj/item/coffee_cartridge/bootleg
	time = 2 SECONDS
	reqs = list(
		/obj/item/blank_coffee_cartridge = 1,
		/datum/reagent/toxin/coffeepowder = 10,
	)
	category = CAT_MISC

/datum/crafting_recipe/corporate_paper_slip
	name = "Corporate Plastic Card"
	result = /obj/item/paper/paperslip/corporate
	time = 3 SECONDS
	reqs = list(
		/obj/item/paper/paperslip = 1,
		/obj/item/stack/sheet/plastic = 3,
	)
	tool_paths = list(/obj/item/stamp/head/captain)
	category = CAT_MISC

/datum/crafting_recipe/silver_cuffs
	name = "Silver Cuffs"
	result = /obj/item/restraints/handcuffs/silver
	reqs = list(
		/obj/item/restraints/handcuffs = 1,
		/obj/item/stack/sheet/mineral/silver = 1,
	)
	time = 3 SECONDS
	category = CAT_MISC

/datum/crafting_recipe/comically_large_straw
	name = "Comically Large Straw"
	result = /obj/item/comically_large_straw
	time = 10 SECONDS
	reqs = list(/obj/item/stack/sheet/plastic = 10)
	tool_behaviors = list(TOOL_WELDER)
	category = CAT_MISC

/datum/crafting_recipe/cardboard_id
	name = "Cardboard ID Card"
	tool_behaviors = list(TOOL_WIRECUTTER)
	result = /obj/item/card/cardboard
	time = 4 SECONDS
	reqs = list(
		/obj/item/stack/sheet/cardboard = 1,
	)
	category = CAT_MISC
