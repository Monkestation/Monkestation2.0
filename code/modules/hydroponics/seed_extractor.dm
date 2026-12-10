/**
 * Finds and extracts seeds from an object
 *
 * Checks if the object is such that creates a seed when extracted.  Used by seed
 * extractors or posably anything that would create seeds in some way.  The seeds
 * are dropped either at the extractor, if it exists, or where the original object
 * was and it qdel's the object
 *
 * Arguments:
 * * O - Object containing the seed, can be the loc of the dumping of seeds
 * * t_max - Amount of seed copies to dump, -1 is ranomized
 * * extractor - Seed Extractor, used as the dumping loc for the seeds and seed multiplier
 * * user - checks if we can remove the object from the inventory
 * *
 */
/proc/seedify(obj/item/object, t_max, obj/machinery/seed_extractor/extractor, mob/living/user)
	//try to get the seed from this item
	var/obj/item/seeds/seed = object.get_plant_seed()
	if(isnull(seed))
		return null

	//generate a random multiplier if value is not specified
	var/list/seeds = list()
	if(t_max == -1)
		if(extractor)
			t_max = rand(1,4) * extractor.seed_multiplier
		else
			t_max = rand(1,4)
	//drop location for the newly generated seeds
	var/seedloc = object.loc
	if(extractor)
		seedloc = extractor.loc

	//multiply the seeds and delete the item
	if(user && !user.temporarilyRemoveItemFromInventory(object)) //couldn't drop the item
		return null
	for(var/_ in 0 to t_max)
		var/obj/item/seeds/t_prod = seed.Copy()
		seeds.Add(t_prod)
		t_prod.forceMove(seedloc)
	qdel(object)
	return seeds

/// Everything the ui shows about a kind of seed except its stats. Sent to the ui once, piles point at it by id.
/datum/seed_extractor_variety
	var/id
	var/hash
	/// What the ui gets for this variety
	var/list/info
	var/pile_count = 0

/// Seeds of one variety that also share all six stats. One row in the ui.
/datum/seed_extractor_pile
	var/id
	var/hash
	var/datum/seed_extractor_variety/variety
	/// Weakrefs to the seeds in the machine
	var/list/seeds = list()
	/// Potency, yield, endurance, lifespan, maturation, production. Same order the ui reads them.
	var/list/stats

/obj/machinery/seed_extractor
	name = "seed extractor"
	desc = "Extracts and bags seeds from produce."
	icon = 'icons/obj/service/hydroponics/equipment.dmi'
	icon_state = "sextractor"
	density = TRUE
	circuit = /obj/item/circuitboard/machine/seed_extractor
	/// Pile hash to pile
	var/list/piles = list()
	/// Pile id (as text) to pile, the ui asks for piles by id
	var/list/piles_by_id = list()
	/// Variety hash to variety
	var/list/varieties = list()
	var/next_id = 1
	/// Set when a variety the ui hasn't been sent yet appears, so the next refresh resends static data
	var/new_variety_added = FALSE
	/// Seeds held in the piles. length(contents) would count the circuit board and stock parts too.
	var/stored_seeds = 0
	var/max_seeds = 1000
	var/seed_multiplier = 1
	/// Plant trait ui data, built on first use. Traits are sent to the ui as indexes into this.
	var/static/list/trait_db
	/// Trait type to its index in trait_db
	var/static/list/trait_indexes
	/// Product type to the juice, grind and ferment results of its produce
	var/static/list/product_results = list()

/obj/machinery/seed_extractor/Initialize(mapload, obj/item/seeds/new_seed)
	. = ..()
	register_context()

/obj/machinery/seed_extractor/add_context(
	atom/source,
	list/context,
	obj/item/held_item,
	mob/living/user,
)

	if(held_item?.get_plant_seed())
		context[SCREENTIP_CONTEXT_LMB] = "Make seeds"
		context[SCREENTIP_CONTEXT_RMB] = "Make & Store seeds"
		return CONTEXTUAL_SCREENTIP_SET

	if(istype(held_item, /obj/item/storage/bag/plants) && (locate(/obj/item/seeds) in held_item.contents))
		context[SCREENTIP_CONTEXT_LMB] = "Store seeds"
		return CONTEXTUAL_SCREENTIP_SET

	return NONE

/obj/machinery/seed_extractor/RefreshParts()
	. = ..()
	for(var/datum/stock_part/matter_bin/matter_bin in component_parts)
		max_seeds = initial(max_seeds) * matter_bin.tier
	for(var/datum/stock_part/manipulator/manipulator in component_parts)
		seed_multiplier = initial(seed_multiplier) * manipulator.tier

/obj/machinery/seed_extractor/examine(mob/user)
	. = ..()
	if(in_range(user, src) || isobserver(user))
		. += span_notice("The status display reads: Extracting <b>[seed_multiplier] to [seed_multiplier * 4]</b> seed(s) per piece of produce.<br>Machine can store up to <b>[max_seeds]</b> seeds.")

/obj/machinery/seed_extractor/wrench_act(mob/living/user, obj/item/tool)
	. = ..()
	default_unfasten_wrench(user, tool)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/seed_extractor/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!isliving(user) || (user.istate & ISTATE_HARM))
		return ..()

	if(default_deconstruction_screwdriver(user, "sextractor_open", "sextractor", attacking_item))
		return TRUE

	if(default_pry_open(attacking_item, close_after_pry = TRUE))
		return TRUE

	if(default_deconstruction_crowbar(attacking_item))
		return TRUE

	if(istype(attacking_item, /obj/item/storage/bag/plants))
		var/loaded = 0
		for(var/obj/item/seeds/to_store in attacking_item.contents)
			if(stored_seeds >= max_seeds)
				to_chat(user, span_warning("[src] is full."))
				break
			if(!add_seed(to_store, attacking_item))
				continue
			loaded = TRUE

		if(loaded)
			refresh_uis()
			to_chat(user, span_notice("You put as many seeds from [attacking_item] into [src] as you can."))
		else
			to_chat(user, span_warning("There are no seeds in [attacking_item]."))

		return TRUE

	var/list/generated_seeds = seedify(attacking_item, -1, src, user)
	if(!isnull(generated_seeds))
		if((user.istate & ISTATE_SECONDARY))
			//find all seeds lying on the turf and add them to the machine
			var/loaded = FALSE
			for(var/obj/item/seeds/seed as anything in generated_seeds)
				//machine is full
				if(stored_seeds >= max_seeds)
					to_chat(user, span_warning("[src] is full."))
					break
				//add seed to machine. second argument is null which means just force move into the machine
				if(add_seed(seed))
					loaded = TRUE
			if(loaded)
				to_chat(user, span_notice("You extract some seeds."))
				refresh_uis()
		return TRUE

	else if(istype(attacking_item, /obj/item/seeds))
		if(stored_seeds >= max_seeds)
			to_chat(user, span_warning("[src] is full."))
		else if(add_seed(attacking_item, user))
			to_chat(user, span_notice("You add [attacking_item] to [src]."))
			refresh_uis()
		else
			to_chat(user, span_warning("You can't seem to add [attacking_item] to [src]."))
		return TRUE

	else if(!attacking_item.tool_behaviour) // Using the wrong tool shouldn't assume you want to turn it into seeds.
		to_chat(user, span_warning("You can't extract any seeds from [attacking_item]!"))
		return TRUE

	return ..()

/**
 * Generate seed string
 *
 * Creates a string out of everything the ui shows about a seed. Seeds with the same string
 * share a pile.
 *
 * Arguments:
 * * seed - seed to generate the string from
 */
/obj/machinery/seed_extractor/proc/generate_seed_hash(obj/item/seeds/seed)
	return "[json_encode(get_variety_data(seed))];[seed.potency];[seed.yield];[seed.endurance];[seed.lifespan];[seed.maturation];[seed.production]"

/// Fills trait_db and trait_indexes the first time anything needs them.
/obj/machinery/seed_extractor/proc/build_trait_cache()
	if(trait_db)
		return
	trait_db = list()
	trait_indexes = list()
	for(var/trait_path in subtypesof(/datum/plant_gene/trait))
		var/datum/plant_gene/trait/trait = new trait_path
		trait_indexes[trait_path] = length(trait_db)
		trait_db += list(list(
			"name" = trait.name,
			"icon" = trait.icon,
			"description" = trait.description,
		))

/// Juice, grind and ferment results of the produce a seed grows, as reagent names. Built once per product type.
/obj/machinery/seed_extractor/proc/get_product_results(product_type)
	if(!ispath(product_type, /obj/item))
		return null
	if(product_results[product_type])
		return product_results[product_type]
	var/obj/item/product = new product_type
	var/list/results = list(
		"juice_results" = list(),
		"grind_results" = list(),
	)
	if(istype(product, /obj/item/food/grown))
		var/obj/item/food/grown/grown_product = product
		var/datum/reagent/distill_reagent = grown_product.distill_reagent
		if(distill_reagent)
			results["distill_reagent"] = initial(distill_reagent.name)
	for(var/datum/reagent/reagent as anything in product.juice_results)
		results["juice_results"] += initial(reagent.name)
	for(var/datum/reagent/reagent as anything in product.grind_results)
		results["grind_results"] += initial(reagent.name)
	qdel(product)
	product_results[product_type] = results
	return results

/// Everything the ui shows about a seed except its stats.
/obj/machinery/seed_extractor/proc/get_variety_data(obj/item/seeds/seed)
	build_trait_cache()
	var/list/variety_data = list()
	variety_data["icon"] = seed.icon
	variety_data["icon_state"] = seed.icon_state
	variety_data["name"] = capitalize(replacetext(seed.name, "pack of ", ""))
	variety_data["traits"] = list()
	for(var/datum/plant_gene/trait/trait in seed.genes)
		variety_data["traits"] += trait_indexes[trait.type]
	variety_data["reagents"] = list()
	for(var/datum/plant_gene/reagent/reagent in seed.genes)
		variety_data["reagents"] += list(list(
			"name" = reagent.name,
			"rate" = reagent.rate,
		))
	var/datum/plant_gene/trait/maxchem/volume_trait = locate(/datum/plant_gene/trait/maxchem) in seed.genes
	var/datum/plant_gene/trait/modified_volume/volume_unit_trait = locate(/datum/plant_gene/trait/modified_volume) in seed.genes
	variety_data["volume_mod"] = volume_trait ? volume_trait.rate : 1
	variety_data["volume_units"] = volume_unit_trait ? volume_unit_trait.new_capcity : PLANT_REAGENT_VOLUME
	variety_data["mutatelist"] = list()
	for(var/obj/item/seeds/mutant as anything in seed.mutatelist)
		variety_data["mutatelist"] += initial(mutant.plantname)
	var/list/product_data = get_product_results(seed.product)
	variety_data["distill_reagent"] = product_data?["distill_reagent"]
	variety_data["juice_results"] = product_data?["juice_results"] || list()
	variety_data["grind_results"] = product_data?["grind_results"] || list()
	return variety_data


/** Add Seeds Proc.
 *
 * Adds the seeds to the contents and to an associated list that pregenerates the data
 * needed to go to the ui handler
 *
 * to_add - what seed are we adding?
 * taking_from - where are we taking the seed from? A mob, a bag, etc? If null its means its just laying on the turf so force move it in
 **/
/obj/machinery/seed_extractor/proc/add_seed(obj/item/seeds/to_add, atom/taking_from)
	if(!isnull(taking_from))
		if(ismob(taking_from))
			var/mob/mob_loc = taking_from
			if(!mob_loc.transferItemToLoc(to_add, src))
				return FALSE

		else if(!taking_from.atom_storage?.attempt_remove(to_add, src, silent = TRUE))
			return FALSE
	else
		to_add.forceMove(src)

	var/pile_hash = generate_seed_hash(to_add)
	var/datum/seed_extractor_pile/pile = piles[pile_hash]
	if(!pile)
		var/list/variety_data = get_variety_data(to_add)
		var/variety_hash = json_encode(variety_data)
		var/datum/seed_extractor_variety/variety = varieties[variety_hash]
		if(!variety)
			variety = new
			variety.id = next_id++
			variety.hash = variety_hash
			variety.info = variety_data
			varieties[variety_hash] = variety
			new_variety_added = TRUE
		variety.pile_count++
		pile = new
		pile.id = next_id++
		pile.hash = pile_hash
		pile.variety = variety
		pile.stats = list(to_add.potency, to_add.yield, to_add.endurance, to_add.lifespan, to_add.maturation, to_add.production)
		piles[pile_hash] = pile
		piles_by_id["[pile.id]"] = pile
	pile.seeds += WEAKREF(to_add)
	stored_seeds++
	return TRUE

/// Resends whatever the open uis need after seeds came or went. Static data only goes out when there's a new variety to show.
/obj/machinery/seed_extractor/proc/refresh_uis()
	if(new_variety_added)
		new_variety_added = FALSE
		INVOKE_ASYNC(src, TYPE_PROC_REF(/datum, update_static_data_for_all_viewers))
		return
	SStgui.update_uis(src)

/// Drops a pile that has no seeds left, and its variety if nothing else uses it.
/obj/machinery/seed_extractor/proc/remove_pile(datum/seed_extractor_pile/pile)
	piles -= pile.hash
	piles_by_id -= "[pile.id]"
	var/datum/seed_extractor_variety/variety = pile.variety
	if(--variety.pile_count <= 0)
		varieties -= variety.hash

/obj/machinery/seed_extractor/ui_state(mob/user)
	return GLOB.notcontained_state

/obj/machinery/seed_extractor/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SeedExtractor", name)
		ui.set_autoupdate(FALSE) // monkestation edit: lagfixing
		ui.open()

/obj/machinery/seed_extractor/ui_data()
	var/list/pile_rows = list()
	for(var/id in piles_by_id)
		var/datum/seed_extractor_pile/pile = piles_by_id[id]
		pile_rows += list(list(pile.id, pile.variety.id, length(pile.seeds)) + pile.stats)
	return list("piles" = pile_rows)

/obj/machinery/seed_extractor/ui_static_data(mob/user)
	build_trait_cache()
	var/list/varieties_by_id = list()
	for(var/variety_hash in varieties)
		var/datum/seed_extractor_variety/variety = varieties[variety_hash]
		varieties_by_id["[variety.id]"] = variety.info
	return list(
		"cycle_seconds" = HYDROTRAY_CYCLE_DELAY / 10,
		"trait_db" = trait_db,
		"varieties" = varieties_by_id,
	)

/// Takes the newest seed of a pile that still exists out of the pile, throwing away weakrefs to seeds that got deleted.
/obj/machinery/seed_extractor/proc/pop_seed(datum/seed_extractor_pile/pile)
	while(length(pile.seeds))
		var/datum/weakref/seed_ref = pop(pile.seeds)
		stored_seeds--
		var/obj/item/seeds/found_seed = seed_ref.resolve()
		if(found_seed)
			. = found_seed
			break
	if(!length(pile.seeds))
		remove_pile(pile)

/obj/machinery/seed_extractor/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return

	var/datum/seed_extractor_pile/pile = piles_by_id["[params["item"]]"]
	if(!pile)
		return

	switch(action)
		if("scrap")
			for(var/datum/weakref/seed_ref as anything in pile.seeds)
				qdel(seed_ref.resolve())
			stored_seeds -= length(pile.seeds)
			pile.seeds.Cut()
			remove_pile(pile)
			return TRUE
		if("take")
			var/obj/item/seeds/found_seed = pop_seed(pile)
			if(!found_seed)
				return TRUE
			var/mob/user = ui.user
			if(user.put_in_hands(found_seed))
				to_chat(user, span_notice("You take [found_seed] out of the slot."))
			else
				to_chat(user, span_notice("[found_seed] falls onto the floor."))
			return TRUE

/obj/machinery/seed_extractor/perftest/Initialize(mapload, obj/item/seeds/new_seed)
	. = ..()
	INVOKE_ASYNC(src, PROC_REF(add_random_seeds))

/obj/machinery/seed_extractor/perftest/proc/add_random_seeds()
	for(var/i = 1 to 500)
		add_seed(new /obj/item/seeds/random)
	var/list/seed_types = subtypesof(/obj/item/seeds)
	for(var/i = 1 to 250)
		var/seed_type = pick(seed_types)
		add_seed(new seed_type)
