/obj/machinery/plantgenes
	name = "plant DNA manipulator"
	desc = "An advanced device designed to manipulate plant genetic makeup."
	icon = 'icons/obj/service/hydroponics/equipment.dmi'
	base_icon_state = "dnamod"
	icon_state = "dnamod"
	density = TRUE
	circuit = /obj/item/circuitboard/machine/plantgenes
	pass_flags = PASSTABLE
	idle_power_usage = BASE_MACHINE_IDLE_CONSUMPTION * 0.5
	active_power_usage = BASE_MACHINE_ACTIVE_CONSUMPTION * 0.5

	var/obj/item/seeds/seed
	var/obj/item/disk/plantgene/disk

	var/list/core_genes = list()
	var/list/reagent_genes = list()
	var/list/trait_genes = list()

	var/max_potency = 50 // See RefreshParts() for how these work
	var/max_yield = 2
	var/max_production = 12
	var/max_endurance = 10 // IMPT: ALSO AFFECTS LIFESPAN
	var/min_wchance = 67
	var/min_wrate = 10
	var/max_maturation = 10

/obj/machinery/plantgenes/RefreshParts() // comments are the extract caps at tier 1/2/3/4
	. = ..()
	for(var/datum/stock_part/manipulator/manipulator in component_parts)
		if(manipulator.tier > 3)
			max_potency = INFINITY
		else
			max_potency = initial(max_potency) + (manipulator.tier**3) // 51,58,77,no cap

		max_yield = initial(max_yield) + (manipulator.tier*2) // 4,6,8,10

	for(var/datum/stock_part/scanning_module/scanner in component_parts)
		if(scanner.tier > 3)
			max_production = INFINITY
			max_maturation = INFINITY
		else
			max_production = initial(max_production) + (scanner.tier**3) // 13,20,39,no cap
			max_maturation = initial(max_maturation) + (scanner.tier**3) // 11,18,37,no cap

		max_endurance = initial(max_endurance) + (scanner.tier * 25) // 35,60,85,110

	for(var/datum/stock_part/micro_laser/laser in component_parts)
		min_wrate = floor(10 - (laser.tier * 2.5)) // 7,5,2,0	You want this low
		min_wchance = 67 - (laser.tier * 16) // 51,35,19,3	You want this low

/obj/machinery/plantgenes/update_icon_state()
	. = ..()
	if((machine_stat & (BROKEN | NOPOWER)) || !anchored)
		icon_state = "[base_icon_state]-off"
	else
		icon_state = base_icon_state

/obj/machinery/plantgenes/update_overlays()
	. = ..()
	if(machine_stat & BROKEN)
		return
	if(seed)
		. += "[base_icon_state]-dna"
	if(panel_open)
		. += "[base_icon_state]-open"

/obj/machinery/plantgenes/wrench_act(mob/living/user, obj/item/tool)
	. = ..()
	default_unfasten_wrench(user, tool)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/plantgenes/screwdriver_act(mob/living/user, obj/item/tool)
	if(..())
		return TRUE
	return default_deconstruction_screwdriver(user, "dnamod", "dnamod", tool)

/obj/machinery/plantgenes/crowbar_act(mob/living/user, obj/item/tool)
	if(default_deconstruction_crowbar(tool))
		return TRUE

/obj/machinery/plantgenes/set_anchored(anchorvalue)
	. = ..()
	update_appearance(UPDATE_ICON)
	SStgui.update_uis(src)

/obj/machinery/plantgenes/on_set_panel_open(old_value)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)
	SStgui.update_uis(src)

/obj/machinery/plantgenes/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!anchored)
		return NONE
	if(istype(tool, /obj/item/seeds))
		if(!user.transferItemToLoc(tool, src))
			return ITEM_INTERACT_BLOCKING
		eject_seed(user)
		insert_seed(tool)
	else if(istype(tool, /obj/item/disk/plantgene))
		if(!user.transferItemToLoc(tool, src))
			return ITEM_INTERACT_BLOCKING
		eject_disk(user)
		disk = tool
	else
		return NONE
	to_chat(user, span_notice("You add [tool] to the machine."))
	SStgui.update_uis(src)
	interact(user)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/plantgenes/ui_status(mob/user, datum/ui_state/state)
	if(!anchored || panel_open)
		return UI_CLOSE
	return ..()

/obj/machinery/plantgenes/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PlantDnaManipulator", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/machinery/plantgenes/ui_data(mob/user)
	var/list/data = list()
	data["seed"] = seed ? list("name" = seed.name, "icon" = seed.icon, "icon_state" = seed.icon_state) : null
	data["yields"] = seed?.yield != -1
	data["can_insert"] = !!(seed && disk?.gene?.can_add(seed))

	data["disk"] = null
	if(disk)
		var/list/disk_gene = null
		if(disk.gene)
			var/kind = "trait"
			if(istype(disk.gene, /datum/plant_gene/core))
				kind = "core"
			else if(istype(disk.gene, /datum/plant_gene/reagent))
				kind = "reagent"
			disk_gene = list("name" = disk.gene.get_name(), "kind" = kind, "type" = "[disk.gene.type]")
		data["disk"] = list("read_only" = disk.read_only, "gene" = disk_gene)

	var/list/core_data = list()
	for(var/datum/plant_gene/core/gene as anything in core_genes)
		core_data += list(list(
			"ref" = REF(gene),
			"type" = "[gene.type]",
			"name" = gene.name,
			"icon" = gene.icon,
			"value" = gene.value,
			"extract_value" = extract_value(gene),
			"removable" = gene.mutability_flags & PLANT_GENE_REMOVABLE,
		))
	data["core_genes"] = core_data

	var/list/reagent_data = list()
	for(var/datum/plant_gene/reagent/gene as anything in reagent_genes)
		reagent_data += list(list(
			"ref" = REF(gene),
			"type" = "[gene.type]",
			"name" = gene.get_name(),
			"removable" = gene.mutability_flags & PLANT_GENE_REMOVABLE,
		))
	data["reagent_genes"] = reagent_data

	var/list/trait_data = list()
	for(var/datum/plant_gene/trait/gene as anything in trait_genes)
		trait_data += list(list(
			"ref" = REF(gene),
			"type" = "[gene.type]",
			"name" = gene.get_name(),
			"icon" = gene.icon,
			"description" = gene.description,
			"removable" = gene.mutability_flags & PLANT_GENE_REMOVABLE,
		))
	data["trait_genes"] = trait_data
	return data

/obj/machinery/plantgenes/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	switch(action)
		if("eject_seed")
			var/obj/item/seeds/held_seed = user.get_active_held_item()
			if(!istype(held_seed))
				eject_seed(user)
				return TRUE
			if(!user.transferItemToLoc(held_seed, src))
				return
			eject_seed(user)
			insert_seed(held_seed)
			to_chat(user, span_notice("You add [held_seed] to the machine."))
			SStgui.update_uis(src)
			return TRUE

		if("eject_disk")
			var/obj/item/disk/plantgene/held_disk = user.get_active_held_item()
			if(!istype(held_disk))
				eject_disk(user)
				SStgui.update_uis(src)
				return TRUE
			if(!user.transferItemToLoc(held_disk, src))
				return
			eject_disk(user)
			disk = held_disk
			to_chat(user, span_notice("You add [held_disk] to the machine."))
			SStgui.update_uis(src)
			return TRUE

		if("insert")
			if(!seed || !disk?.gene || istype(disk.gene, /datum/plant_gene/core) || !disk.gene.can_add(seed))
				return
			var/datum/plant_gene/new_gene = disk.gene.Copy()
			seed.genes += new_gene
			new_gene.on_new_seed(seed)
			if(istype(new_gene, /datum/plant_gene/reagent))
				seed.reagents_from_genes()
			repaint_seed()
			update_genes()
			SStgui.update_uis(src)
			return TRUE

		if("remove", "extract", "replace")
			if(!seed)
				return
			var/datum/plant_gene/gene = locate(params["gene"]) in seed.genes
			if(!(gene?.mutability_flags & PLANT_GENE_REMOVABLE))
				return
			switch(action)
				if("remove")
					remove_gene(gene)
				if("extract")
					extract_gene(gene)
				if("replace")
					replace_gene(gene)
			update_genes()
			SStgui.update_uis(src)
			return TRUE

/obj/machinery/plantgenes/proc/remove_gene(datum/plant_gene/gene)
	if(istype(gene, /datum/plant_gene/core))
		return
	seed.genes -= gene
	gene.on_removed(seed)
	if(istype(gene, /datum/plant_gene/reagent))
		seed.reagents_from_genes()
	repaint_seed()

/// Moves the gene onto the disk, capped by our parts. The rest of the sample is destroyed.
/obj/machinery/plantgenes/proc/extract_gene(datum/plant_gene/gene)
	if(!disk || disk.read_only)
		return
	seed.genes -= gene
	gene.on_removed(seed)
	if(istype(gene, /datum/plant_gene/core))
		var/datum/plant_gene/core/core_gene = gene
		core_gene.value = extract_value(core_gene)
	disk.gene = gene
	disk.update_disk_name()
	QDEL_NULL(seed)
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/plantgenes/proc/replace_gene(datum/plant_gene/gene)
	if(!istype(gene, /datum/plant_gene/core) || !istype(disk?.gene, gene.type) || !disk.gene.can_add(seed))
		return
	var/datum/plant_gene/core/disk_core = disk.gene
	var/datum/plant_gene/core/new_core = disk_core.Copy()
	new_core.value = disk_core.value
	seed.genes -= gene
	seed.genes += new_core
	new_core.apply_stat(seed)
	repaint_seed()

/// What a core gene's value turns into when we extract it, capped by our parts.
/obj/machinery/plantgenes/proc/extract_value(datum/plant_gene/core/gene)
	switch(gene.type)
		if(/datum/plant_gene/core/potency)
			return min(gene.value, max_potency)
		if(/datum/plant_gene/core/yield)
			return min(gene.value, max_yield)
		if(/datum/plant_gene/core/production)
			return min(gene.value, max_production)
		if(/datum/plant_gene/core/maturation)
			return min(gene.value, max_maturation)
		if(/datum/plant_gene/core/endurance, /datum/plant_gene/core/lifespan)
			return min(gene.value, max_endurance)
		if(/datum/plant_gene/core/weed_rate)
			return max(gene.value, min_wrate)
		if(/datum/plant_gene/core/weed_chance)
			return max(gene.value, min_wchance)
	return gene.value

/obj/machinery/plantgenes/proc/insert_seed(obj/item/seeds/S)
	if(!istype(S) || seed)
		return
	S.forceMove(src)
	seed = S
	update_genes()
	update_appearance(UPDATE_OVERLAYS)

/obj/machinery/plantgenes/proc/eject_disk(mob/user)
	if(!disk)
		return
	if(!user.Adjacent(src) || issilicon(user) || !user.put_in_hands(disk))
		disk.forceMove(drop_location())
	disk = null
	update_genes()

/obj/machinery/plantgenes/proc/eject_seed(mob/user)
	if(!seed)
		return
	if(!user.Adjacent(src) || issilicon(user) || !user.put_in_hands(seed))
		seed.forceMove(drop_location())
	seed = null
	update_appearance(UPDATE_OVERLAYS)
	update_genes()

/obj/machinery/plantgenes/proc/update_genes()
	core_genes = list()
	reagent_genes = list()
	trait_genes = list()

	if(seed)
		var/gene_paths = list(
			/datum/plant_gene/core/potency,
			/datum/plant_gene/core/yield,
			/datum/plant_gene/core/production,
			/datum/plant_gene/core/maturation,
			/datum/plant_gene/core/endurance,
			/datum/plant_gene/core/lifespan,
			/datum/plant_gene/core/weed_rate,
			/datum/plant_gene/core/weed_chance,
			)
		for(var/path in gene_paths)
			var/datum/plant_gene/core/gene = seed.get_gene(path)
			if(gene)
				core_genes += gene

		for(var/datum/plant_gene/reagent/G in seed.genes)
			reagent_genes += G

		for(var/datum/plant_gene/trait/G in seed.genes)
			trait_genes += G

/obj/machinery/plantgenes/proc/repaint_seed()
	if(!seed)
		return
	if(copytext(seed.name, 1, 13) == "experimental")//13 == length("experimental") + 1
		return // Already modded name and icon
	seed.name = "experimental " + seed.name
	seed.icon = 'icons/obj/service/hydroponics/seeds.dmi'
	seed.icon_state = "seed-x"
/*
 *  Plant DNA disk
 */

/obj/item/disk/plantgene
	name = "plant data disk"
	desc = "A disk for storing plant genetic data."
	icon_state = "datadisk_hydro"
	custom_materials = list(/datum/material/iron=30, /datum/material/glass=10)
	var/datum/plant_gene/gene
	var/read_only = FALSE //Well, it's still a floppy disk
	obj_flags = UNIQUE_RENAME

/obj/item/disk/plantgene/syndicate
	gene = new /datum/plant_gene/trait/noreact
	read_only = TRUE

/obj/item/disk/plantgene/Initialize(mapload)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)
	src.pixel_x = rand(-5, 5)
	src.pixel_y = rand(-5, 5)

/obj/item/disk/plantgene/update_overlays()
	. = ..()
	. += "datadisk_gene"

/obj/item/disk/plantgene/proc/update_disk_name()
	if(gene)
		name = "[gene.get_name()] (plant data disk)"
	else
		name = "plant data disk"

/obj/item/disk/plantgene/attack_self(mob/user)
	read_only = !read_only
	to_chat(user, span_notice("You flip the write-protect tab to [src.read_only ? "protected" : "unprotected"]."))

/obj/item/disk/plantgene/examine(mob/user)
	. = ..()
	if(gene && (istype(gene, /datum/plant_gene/core/potency)))
		. += span_notice("Percent is relative to potency, not maximum volume of the plant.")
	. += "The write-protect tab is set to [src.read_only ? "protected" : "unprotected"]."

/obj/item/storage/box/plant_gene
	name = "disk storage box"

/obj/item/storage/box/plant_gene/PopulateContents()
	for(var/i in 1 to 6)
		new /obj/item/disk/plantgene(src)
