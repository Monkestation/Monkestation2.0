/// A Syndicate-manufactured alternate rapid construction fabricator with its own recipe list.

/datum/design/omnilathe_shell
	name = "Omnilathe Shell"
	id = "omnilathe_shell"
	build_type = AUTOLATHE
	materials = list(/datum/material/iron = SMALL_MATERIAL_AMOUNT * 4)
	build_path = /obj/item/ammo_casing/shotgun/techshell
	category = list(RND_CATEGORY_WEAPONS + RND_SUBCATEGORY_WEAPONS_AMMO)

/datum/design/omnilathe_shell/techshell
	name = "Unloaded Technological Shell"
	id = "omnilathe_shell_techshell"
	build_path = /obj/item/ammo_casing/shotgun/techshell

/datum/design/omnilathe_shell/ion
	name = "Ion Shell"
	id = "omnilathe_shell_ion"
	build_path = /obj/item/ammo_casing/shotgun/ion

/datum/design/omnilathe_shell/dragonsbreath
	name = "Dragonsbreath Shell"
	id = "omnilathe_shell_dragonsbreath"
	build_path = /obj/item/ammo_casing/shotgun/dragonsbreath

/datum/design/omnilathe_shell/meteorslug
	name = "Meteor Slug"
	id = "omnilathe_shell_meteorslug"
	build_path = /obj/item/ammo_casing/shotgun/meteorslug

/obj/machinery/rnd/production/omnilathe
	name = "Omnilathe"
	desc = "A sleek, unmarked fabrication unit of Cybersun industries. Capable of producing advanced munitions and hacked autolathe designs. It has drive slots for accepting techfab circuit boards to unlock additional design sets."
	icon = 'monkestation/code/modules/blueshift/icons/machines.dmi'
	icon_state = "colony_lathe"
	base_icon_state = "colony_lathe"
	circuit = null
	allowed_buildtypes = AUTOLATHE
	ui_theme = "syndicate"
	light_color = LIGHT_COLOR_BLOOD_MAGIC
	light_power = 2
	link_on_init = FALSE
	production_speed_multiplier = 1
	/// The item we turn into when repacked.
	var/repacked_type = /obj/item/storage/toolbox/emergency/omnilathe
	/// The sound loop played while the fabricator is making something.
	var/datum/looping_sound/colony_fabricator_running/soundloop
	/// Current UI mode: lathe or ammo workbench.
	var/machine_mode = "lathe"
	/// Inserted ammo container to fill while in ammo mode.
	var/obj/item/ammo_box/loaded_magazine = null
	/// All ammo typepaths compatible with the loaded magazine.
	var/list/possible_ammo_types = list()
	/// Valid, printable casing typepaths for the current magazine.
	var/list/valid_casings = list()
	/// Material requirement strings matching the casing list.
	var/list/casing_mat_strings = list()
	/// Can print harmful ammo types.
	var/allowed_harmful = TRUE
	/// Can print advanced ammo types.
	var/allowed_advanced = TRUE
	// NO FUCKING FRAG-12 PLEASE I FUCKING BEG OF YOU
	// and no pulse slugs cuz NT is energy, syndie is ballistic
	/// Casings the omnilathe can print even though they're not normally printable.
	var/list/bonus_printable_casings = list(
		/obj/item/ammo_casing/shotgun/ion,
		/obj/item/ammo_casing/shotgun/dragonsbreath,
		/obj/item/ammo_casing/shotgun/meteorslug,
		/obj/item/ammo_casing/shotgun/dart/bioterror,
	)
	/// Casings (and their subtypes) the omnilathe will not print for reasons listed below
	var/list/blacklisted_casings = list(
		/obj/item/ammo_casing/shotgun/honkshot, // this is useless for antagging
		/obj/item/ammo_casing/shotgun/antitide, // im pretty sure this got removed from crew access for being stupidly OP
		/obj/item/ammo_casing/shotgun/beehive, // this shotty shell is kinda ass nobody should use this
		/obj/item/ammo_casing/shotgun/hydrakinetic, // These don't fit in regular shotgun rounds so there's no reason to let them be printable
		/obj/item/ammo_casing/shotgun/kinetic, // see above
		/obj/item/ammo_casing/shotgun/scatterlaser, // NT energy syndie ballistics
		/obj/item/ammo_casing/shotgun/dart, // bioterror darts are still printable Dont worry. im removing this because it's redundant. (I COMPILED THE GAME AND BIOTERROR DARTS SHOW)
	)
	/// Override a casing's current name with a custom one in the UI.
	var/list/casing_name_overrides = list(
		/obj/item/ammo_casing/shotgun/dart/bioterror = "bioterror shotgun dart",
	)
	/// Designs only the omnilathe can print, added to its autolathe recipe list by id.
	var/list/bonus_design_ids = list(
		"omnilathe_shell_techshell",
		"omnilathe_shell_ion",
		"omnilathe_shell_dragonsbreath",
		"omnilathe_shell_meteorslug",
	)
	/// Material cost multiplier per round in ammo mode.
	var/creation_efficiency = 1.0
	/// Time per round in ammo mode.
	var/time_per_round = 0.4 SECONDS
	/// Whether ammo fill loop is running.
	var/ammo_busy = FALSE
	/// Timer id for ammo fill loop.
	var/ammo_timer_id
	/// Ammo mode error message shown in UI.
	var/ammo_error_message = ""
	/// Ammo mode error color/type shown in UI.
	var/ammo_error_type = ""
	/// Designs imported from technology disks.
	var/list/imported_designs = list()
	/// Packed snapshot of local material amounts, keyed by material typepath.
	var/list/packed_materials = list()
	/// Which lathe recipe family is currently active in lathe mode.
	var/lathe_recipe_set = "autolathe"
	/// Additional recipe families unlocked by inserting matching machine boards.
	var/list/unlocked_recipe_sets = list()

/obj/machinery/rnd/production/omnilathe/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/repackable, repacked_type, 5 SECONDS)
	AddElement(/datum/element/manufacturer_examine, COMPANY_CYBERSUN)
	soundloop = new(src, FALSE)
	soundloop.volume = 50
	// This variant is intended to run on local storage and accept broader item inputs.
	if(materials?.mat_container)
		materials.mat_container.allowed_item_typecache = null
	rebuild_cached_designs()
	update_ammotypes()
	if(!mapload)
		flick("colony_lathe_deploy", src)

/obj/machinery/rnd/production/omnilathe/Destroy()
	if(ammo_timer_id)
		deltimer(ammo_timer_id)
		ammo_timer_id = null
	if(loaded_magazine)
		loaded_magazine.forceMove(drop_location())
		loaded_magazine = null
	QDEL_NULL(soundloop)
	return ..()

/obj/machinery/rnd/production/omnilathe/default_deconstruction_screwdriver(mob/user, icon_state_open, icon_state_closed, obj/item/screwdriver)
	return NONE

/obj/machinery/rnd/production/omnilathe/default_deconstruction_crowbar(obj/item/crowbar, ignore_panel, custom_deconstruct)
	return NONE

/obj/machinery/rnd/production/omnilathe/default_pry_open(obj/item/crowbar, close_after_pry, open_density, closed_density)
	return NONE

/obj/machinery/rnd/production/omnilathe/finalize_build()
	. = ..()
	soundloop?.stop()
	set_light(l_outer_range = 0)
	icon_state = base_icon_state
	update_appearance()
	flick("colony_lathe_finish_print", src)

/obj/machinery/rnd/production/omnilathe/RefreshParts()
	. = ..()
	// Flatpacker original code is stupid and uses stock parts but doesnt have stock parts so I just hardcode ts
	if(materials && !materials.silo)
		materials.set_local_size(10000 * SHEET_MATERIAL_AMOUNT)
	efficiency_coeff = 1
	creation_efficiency = 1.0
	time_per_round = 0.4 SECONDS
	update_ammotypes()


/// Recipe set defs keyed by id, each entry with name/build_type/department
/obj/machinery/rnd/production/omnilathe/proc/get_recipe_set_definitions()
	var/static/list/recipe_sets
	if(isnull(recipe_sets))
		recipe_sets = list(
			"autolathe" = list(
				"name" = "Autolathe",
			),
			"techfab_engineering" = list(
				"name" = "Techfab - Engineering",
				"build_type" = PROTOLATHE | IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_ENGINEERING,
			),
			"techfab_service" = list(
				"name" = "Techfab - Service",
				"build_type" = PROTOLATHE | IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_SERVICE,
			),
			"techfab_medical" = list(
				"name" = "Techfab - Medical",
				"build_type" = PROTOLATHE | IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_MEDICAL,
			),
			"techfab_cargo" = list(
				"name" = "Techfab - Cargo",
				"build_type" = PROTOLATHE | IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_CARGO,
			),
			"techfab_science" = list(
				"name" = "Techfab - Science",
				"build_type" = PROTOLATHE | IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_SCIENCE,
			),
			"techfab_security" = list(
				"name" = "Techfab - Security",
				"build_type" = PROTOLATHE | IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_SECURITY,
			),
			"mechfab" = list(
				"name" = "Exosuit Fabricator",
				"build_type" = MECHFAB,
			),
			"protolathe" = list(
				"name" = "Protolathe",
				"build_type" = PROTOLATHE,
			),
			"protolathe_away" = list(
				"name" = "Ancient Protolathe",
				"build_type" = AWAY_LATHE,
			),
			"protolathe_department" = list(
				"name" = "Department Protolathe",
				"build_type" = PROTOLATHE,
			),
			"protolathe_engineering" = list(
				"name" = "Protolathe - Engineering",
				"build_type" = PROTOLATHE,
				"department" = DEPARTMENT_BITFLAG_ENGINEERING,
			),
			"protolathe_service" = list(
				"name" = "Protolathe - Service",
				"build_type" = PROTOLATHE,
				"department" = DEPARTMENT_BITFLAG_SERVICE,
			),
			"protolathe_medical" = list(
				"name" = "Protolathe - Medical",
				"build_type" = PROTOLATHE,
				"department" = DEPARTMENT_BITFLAG_MEDICAL,
			),
			"protolathe_cargo" = list(
				"name" = "Protolathe - Cargo",
				"build_type" = PROTOLATHE,
				"department" = DEPARTMENT_BITFLAG_CARGO,
			),
			"protolathe_science" = list(
				"name" = "Protolathe - Science",
				"build_type" = PROTOLATHE,
				"department" = DEPARTMENT_BITFLAG_SCIENCE,
			),
			"protolathe_security" = list(
				"name" = "Protolathe - Security",
				"build_type" = PROTOLATHE,
				"department" = DEPARTMENT_BITFLAG_SECURITY,
			),
			"imprinter" = list(
				"name" = "Circuit Imprinter",
				"build_type" = IMPRINTER,
			),
			"imprinter_away" = list(
				"name" = "Ancient Circuit Imprinter",
				"build_type" = AWAY_IMPRINTER,
			),
			"imprinter_department" = list(
				"name" = "Department Circuit Imprinter",
				"build_type" = IMPRINTER,
			),
			"imprinter_department_science" = list(
				"name" = "Department Circuit Imprinter - Science",
				"build_type" = IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_SCIENCE,
			),
			"imprinter_department_engineering" = list(
				"name" = "Department Circuit Imprinter - Engineering",
				"build_type" = IMPRINTER,
				"department" = DEPARTMENT_BITFLAG_ENGINEERING,
			),
		)
	return recipe_sets

/// Board typepath used for recipe set id mappings
/obj/machinery/rnd/production/omnilathe/proc/get_board_recipe_set_map()
	var/static/list/board_map
	if(isnull(board_map))
		board_map = list(
			list(/obj/item/circuitboard/machine/techfab/department/engineering, "techfab_engineering"),
			list(/obj/item/circuitboard/machine/techfab/department/service, "techfab_service"),
			list(/obj/item/circuitboard/machine/techfab/department/medical, "techfab_medical"),
			list(/obj/item/circuitboard/machine/techfab/department/cargo, "techfab_cargo"),
			list(/obj/item/circuitboard/machine/techfab/department/science, "techfab_science"),
			list(/obj/item/circuitboard/machine/techfab/department/security, "techfab_security"),
			list(/obj/item/circuitboard/machine/protolathe/offstation, "protolathe_away"),
			list(/obj/item/circuitboard/machine/protolathe/department/engineering, "protolathe_engineering"),
			list(/obj/item/circuitboard/machine/protolathe/department/service, "protolathe_service"),
			list(/obj/item/circuitboard/machine/protolathe/department/medical, "protolathe_medical"),
			list(/obj/item/circuitboard/machine/protolathe/department/cargo, "protolathe_cargo"),
			list(/obj/item/circuitboard/machine/protolathe/department/science, "protolathe_science"),
			list(/obj/item/circuitboard/machine/protolathe/department/security, "protolathe_security"),
			list(/obj/item/circuitboard/machine/protolathe/department, "protolathe_department"),
			list(/obj/item/circuitboard/machine/protolathe, "protolathe"),
			list(/obj/item/circuitboard/machine/mechfab, "mechfab"),
			list(/obj/item/circuitboard/machine/circuit_imprinter/offstation, "imprinter_away"),
			list(/obj/item/circuitboard/machine/circuit_imprinter/department/science, "imprinter_department_science"),
			list(/obj/item/circuitboard/machine/circuit_imprinter/department/engineering, "imprinter_department_engineering"),
			list(/obj/item/circuitboard/machine/circuit_imprinter/department, "imprinter_department"),
			list(/obj/item/circuitboard/machine/circuit_imprinter, "imprinter"),
		)
	return board_map

/obj/machinery/rnd/production/omnilathe/proc/rebuild_cached_designs()
	var/previous_design_count = length(cached_designs)
	cached_designs.Cut()

	var/list/recipe_sets = get_recipe_set_definitions()
	var/list/set_data = recipe_sets[lathe_recipe_set]
	if(isnull(set_data))
		lathe_recipe_set = "autolathe"
		set_data = recipe_sets["autolathe"]

	if(lathe_recipe_set == "autolathe")
		for(var/design_id in SSresearch.techweb_designs)
			var/datum/design/design = SSresearch.techweb_designs[design_id]
			if(!(design.build_type & AUTOLATHE))
				continue
			if(!(RND_CATEGORY_INITIAL in design.category) && !(RND_CATEGORY_HACKED in design.category))
				continue
			cached_designs |= design

		for(var/design_id in bonus_design_ids)
			var/datum/design/design = SSresearch.techweb_design_by_id(design_id)
			if(design && !(design in cached_designs))
				cached_designs |= design

		for(var/design_id in imported_designs)
			var/datum/design/design = SSresearch.techweb_design_by_id(design_id)
			if(design && !(design in cached_designs))
				cached_designs |= design
	else
		var/buildtype_mask = set_data["build_type"]
		var/department_flag = set_data["department"]
		var/datum/techweb/research_source = SSresearch.science_tech
		if(isnull(research_source) || !buildtype_mask)
			return

		for(var/design_id in research_source.researched_designs)
			var/datum/design/design = SSresearch.techweb_design_by_id(design_id)
			if(!istype(design))
				continue
			if(!(design.build_type & buildtype_mask))
				continue
			if(!isnull(department_flag) && !(design.departmental_flags & department_flag))
				continue
			cached_designs |= design

	var/design_delta = length(cached_designs) - previous_design_count
	if(design_delta > 0)
		say("Received [design_delta] new design[design_delta == 1 ? "" : "s"].")
		playsound(src, 'sound/machines/beep/twobeep_high.ogg', 25, TRUE)

	update_static_data_for_all_viewers()

/obj/machinery/rnd/production/omnilathe/update_designs()
	rebuild_cached_designs()

/obj/machinery/rnd/production/omnilathe/proc/build_packed_material_cache()
	packed_materials = list()
	if(!materials?.mat_container)
		return

	for(var/datum/material/material_ref as anything in materials.mat_container.materials)
		var/amount = materials.mat_container.materials[material_ref]
		if(amount > 0)
			packed_materials[material_ref.type] = amount

/obj/machinery/rnd/production/omnilathe/proc/prepare_for_packing()
	if(materials?.silo)
		return

	if(!materials?.mat_container)
		return

	build_packed_material_cache()

	for(var/datum/material/material_ref as anything in materials.mat_container.materials)
		materials.mat_container.materials[material_ref] = 0

/obj/machinery/rnd/production/omnilathe/proc/transfer_contents_to_packed_item(obj/item/new_pack)
	if(!new_pack)
		return

	/// Drop magazine on ground if there is one inside
	if(loaded_magazine)
		if(ammo_busy)
			ammo_fill_finish(FALSE)
		loaded_magazine.forceMove(drop_location())
		loaded_magazine = null

	atom_storage?.remove_all(new_pack)
	for(var/obj/item/stored_item in contents)
		if(stored_item?.loc == src)
			stored_item.forceMove(new_pack)

/// Copies current state into the toolbox with contents
/obj/machinery/rnd/production/omnilathe/proc/pack_into(obj/item/new_pack)
	var/obj/item/storage/toolbox/emergency/omnilathe/toolbox = new_pack
	if(!istype(toolbox))
		return

	if(length(imported_designs))
		toolbox.imported_designs = imported_designs.Copy()
	if(length(packed_materials))
		toolbox.packed_materials = packed_materials.Copy()
	if(length(unlocked_recipe_sets))
		toolbox.unlocked_recipe_sets = unlocked_recipe_sets.Copy()
	if(lathe_recipe_set)
		toolbox.lathe_recipe_set = lathe_recipe_set

	transfer_contents_to_packed_item(toolbox)

/obj/machinery/rnd/production/omnilathe/proc/restore_packed_material_cache()
	if(!length(packed_materials) || !materials?.mat_container)
		return

	for(var/material_type in packed_materials)
		var/amount = packed_materials[material_type]
		if(amount <= 0)
			continue
		var/datum/material/material_ref = GET_MATERIAL_REF(material_type)
		if(!material_ref)
			continue
		materials.mat_container.insert_amount_mat(amount, material_ref)

	packed_materials = list()

/obj/machinery/rnd/production/omnilathe/proc/get_recipe_set_name(recipe_set)
	var/list/set_data = get_recipe_set_definitions()[recipe_set]
	if(isnull(set_data))
		return "Autolathe"
	return set_data["name"]

/obj/machinery/rnd/production/omnilathe/proc/get_available_recipe_sets()
	var/list/available_sets = list("autolathe")
	for(var/set_id in unlocked_recipe_sets)
		if(unlocked_recipe_sets[set_id])
			available_sets += set_id
	return available_sets

/obj/machinery/rnd/production/omnilathe/proc/get_recipe_set_from_board(obj/item/circuitboard/machine/board)
	for(var/list/entry as anything in get_board_recipe_set_map())
		if(istype(board, entry[1]))
			return entry[2]
	return null

/obj/machinery/rnd/production/omnilathe/item_interaction(mob/user, obj/item/tool, list/modifiers)
	if(istype(tool, /obj/item/circuitboard/machine) && isliving(user))
		if(machine_stat & (NOPOWER|BROKEN))
			return ITEM_INTERACT_BLOCKING
		var/mob/living/living_user = user
		var/obj/item/circuitboard/machine/board = tool
		var/recipe_set = get_recipe_set_from_board(board)
		if(isnull(recipe_set))
			return ITEM_INTERACT_BLOCKING
		if(unlocked_recipe_sets[recipe_set])
			balloon_alert(living_user, "department recipes already unlocked")
			return ITEM_INTERACT_BLOCKING
		if(!living_user.transferItemToLoc(tool, src))
			return ITEM_INTERACT_BLOCKING
		living_user.visible_message(span_notice("[living_user] begins loading [tool] into [src]..."),
			balloon_alert(living_user, "loading board..."),
			span_hear("You hear the chatter of a drive slot."))
		if(!do_after(living_user, 1.5 SECONDS, target = src))
			if(tool?.loc == src)
				try_put_in_hand(tool, living_user)
			balloon_alert(living_user, "interrupted!")
			return ITEM_INTERACT_BLOCKING
		qdel(tool)
		unlocked_recipe_sets[recipe_set] = TRUE
		lathe_recipe_set = recipe_set
		rebuild_cached_designs()
		balloon_alert(living_user, "department recipes unlocked")
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/disk/design_disk) && isliving(user))
		if(machine_stat & (NOPOWER|BROKEN))
			return ITEM_INTERACT_BLOCKING
		var/mob/living/living_user = user
		living_user.visible_message(span_notice("[living_user] begins to load [tool] into [src]..."),
			balloon_alert(living_user, "uploading design..."),
			span_hear("You hear the chatter of a floppy drive."))
		if(!do_after(living_user, 1.5 SECONDS, target = src))
			balloon_alert(living_user, "interrupted!")
			return ITEM_INTERACT_BLOCKING
		var/obj/item/disk/design_disk/disky = tool
		var/list/not_imported
		for(var/datum/design/blueprint as anything in disky.blueprints)
			if(!blueprint)
				continue
			if(blueprint.can_import_to_autolathe())
				imported_designs[blueprint.id] = TRUE
			else
				LAZYADD(not_imported, blueprint.name)
		if(not_imported)
			to_chat(living_user, span_warning("The following design[length(not_imported) > 1 ? "s" : ""] couldn't be imported: [english_list(not_imported)]"))
		rebuild_cached_designs()
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/ammo_box) && isliving(user) && !(user.istate & ISTATE_HARM))
		var/mob/living/living_user = user
		if(!living_user.transferItemToLoc(tool, src))
			return ITEM_INTERACT_SUCCESS
		if(loaded_magazine)
			loaded_magazine.forceMove(drop_location())
			living_user.put_in_hands(loaded_magazine)
		loaded_magazine = tool
		if(ammo_busy)
			ammo_fill_finish(FALSE)
		update_ammotypes()
		update_appearance()
		playsound(loc, 'sound/items/weapons/autoguninsert.ogg', 18, TRUE)
		return ITEM_INTERACT_SUCCESS

	if(istype(tool, /obj/item/ammo_box))
		balloon_alert(user, "disable combat mode to load!")
		return ITEM_INTERACT_BLOCKING

	if(isliving(user) && materials?.mat_container)
		var/mob/living/living_user = user
		materials.mat_container.user_insert(tool, living_user, src)
		return ITEM_INTERACT_SUCCESS

	return ..()

/obj/machinery/rnd/production/omnilathe/ui_data(mob/user)
	. = ..()

	.["machine_mode"] = machine_mode
	.["mode_toggle_label"] = machine_mode == "lathe" ? "Switch to Ammo Workbench" : "Switch to Lathe"
	var/list/available_sets = get_available_recipe_sets()
	var/list/set_options = list()
	for(var/set_id in available_sets)
		set_options += list(list(
			"displayText" = get_recipe_set_name(set_id),
			"value" = set_id,
		))
	.["lathe_recipe_label"] = get_recipe_set_name(lathe_recipe_set)
	.["lathe_recipe_set"] = lathe_recipe_set
	.["lathe_recipe_sets"] = set_options
	.["lathe_recipe_can_switch"] = length(available_sets) > 1
	.["mag_loaded"] = !!loaded_magazine
	.["system_busy"] = ammo_busy
	.["error"] = ammo_error_message
	.["error_type"] = ammo_error_type
	.["available_rounds"] = list()

	if(!loaded_magazine)
		if(machine_mode == "ammo" && !ammo_busy && !ammo_error_message)
			.["error"] = "NO MAGAZINE IS INSERTED"
		return

	.["mag_name"] = loaded_magazine.name
	.["current_rounds"] = length(loaded_magazine.stored_ammo)
	.["max_rounds"] = loaded_magazine.max_ammo

	for(var/casing_index in 1 to length(valid_casings))
		var/typepath = valid_casings[casing_index]
		.["available_rounds"] += list(list(
			"name" = valid_casings[typepath],
			"typepath" = typepath,
			"mats_list" = casing_mat_strings[casing_index]
		))

/obj/machinery/rnd/production/omnilathe/ui_act(action, list/params, datum/tgui/ui)
	if(action == "build")
		if(machine_mode != "lathe")
			return TRUE
		return start_lathe_build(params)

	. = ..()
	if(.)
		return

	switch(action)
		if("switch_mode")
			if(busy || ammo_busy)
				say("Warning: machine is busy!")
				return TRUE
			machine_mode = machine_mode == "lathe" ? "ammo" : "lathe"
			ammo_error_message = ""
			ammo_error_type = ""
			SStgui.update_uis(src)
			return TRUE
		if("set_recipe_set")
			if(machine_mode != "lathe" || busy || ammo_busy)
				return TRUE
			var/list/available_sets = get_available_recipe_sets()
			if(length(available_sets) <= 1)
				return TRUE
			var/selected_recipe_set = params["recipe_set"]
			if(!selected_recipe_set || !(selected_recipe_set in available_sets) || selected_recipe_set == lathe_recipe_set)
				return TRUE
			lathe_recipe_set = selected_recipe_set
			rebuild_cached_designs()
			SStgui.update_uis(src)
			return TRUE
		if("EjectMag")
			eject_magazine()
			return TRUE
		if("FillMagazine")
			if(machine_mode != "ammo")
				return TRUE
			var/type_to_pass = text2path(params["selected_type"])
			fill_magazine_start(type_to_pass)
			return TRUE

/obj/machinery/rnd/production/omnilathe/proc/start_lathe_build(list/params)
	if(busy)
		say("Warning: fabricator is busy!")
		return TRUE

	var/design_id = params["ref"]
	if(!design_id)
		return TRUE

	var/datum/design/design = SSresearch.techweb_design_by_id(design_id)
	if(!istype(design) || !(design in cached_designs))
		return TRUE

	var/print_quantity = text2num(params["amount"])
	if(isnull(print_quantity))
		return TRUE
	print_quantity = clamp(print_quantity, 1, 50)

	var/coefficient = (ispath(design.build_path, /obj/item/stack/sheet) || ispath(design.build_path, /obj/item/stack/ore/bluespace_crystal)) ? 1 : efficiency_coeff
	if(!materials.can_use_resource())
		return TRUE
	if(!materials.mat_container.has_materials(design.materials, coefficient, print_quantity))
		say("Not enough materials to complete prototype[print_quantity > 1 ? "s" : ""].")
		return TRUE

	var/charge_per_item = 0
	for(var/material in design.materials)
		charge_per_item += design.materials[material]
	charge_per_item = ROUND_UP((charge_per_item / (MAX_STACK_SIZE * SHEET_MATERIAL_AMOUNT)) * coefficient * active_power_usage)
	var/build_time_per_item = (design.construction_time * design.lathe_time_factor * efficiency_coeff) ** 0.8

	busy = TRUE
	soundloop.start()
	set_light(l_outer_range = 1.5)
	icon_state = "colony_lathe_working"
	update_appearance()
	SStgui.update_uis(src)
	var/turf/target_location
	if(drop_direction)
		target_location = get_step(src, drop_direction)
		if(isclosedturf(target_location))
			target_location = get_turf(src)
	else
		target_location = get_turf(src)
	addtimer(CALLBACK(src, PROC_REF(do_make_item), design, print_quantity, build_time_per_item, coefficient, charge_per_item, target_location), build_time_per_item)
	return TRUE

/obj/machinery/rnd/production/omnilathe/proc/eject_magazine(mob/living/user)
	if(loaded_magazine)
		loaded_magazine.forceMove(drop_location())
		if(user)
			try_put_in_hand(loaded_magazine, user)
		loaded_magazine = null
	if(ammo_busy)
		ammo_fill_finish(FALSE)
	ammo_error_message = ""
	ammo_error_type = ""
	update_ammotypes()
	update_appearance()

/obj/machinery/rnd/production/omnilathe/proc/update_ammotypes()
	LAZYCLEARLIST(valid_casings)
	LAZYCLEARLIST(casing_mat_strings)
	if(!loaded_magazine)
		return

	var/obj/item/ammo_casing/ammo_type = loaded_magazine.ammo_type
	var/ammo_caliber = initial(ammo_type.caliber)
	var/obj/item/ammo_casing/ammo_parent_type = type2parent(ammo_type)

	if(loaded_magazine.multitype)
		if(ammo_caliber == initial(ammo_parent_type.caliber) && !isnull(ammo_caliber))
			ammo_type = ammo_parent_type
		possible_ammo_types = typesof(ammo_type)
	else
		possible_ammo_types = list(ammo_type)

	for(var/obj/item/ammo_casing/our_casing as anything in possible_ammo_types)
		var/casing_blacklisted = FALSE
		// Explicit bonus entries override the blacklist (a blacklisted parent shouldn't hide a bonus subtype).
		for(var/blacklisted_path in (our_casing in bonus_printable_casings) ? list() : blacklisted_casings)
			if(ispath(our_casing, blacklisted_path))
				casing_blacklisted = TRUE
				break
		if(casing_blacklisted)
			continue
		if(!(initial(our_casing.can_be_printed)) && !(our_casing in bonus_printable_casings))
			continue
		if(initial(our_casing.harmful) && !allowed_harmful)
			continue
		if(initial(our_casing.advanced_print_req) && !allowed_advanced)
			continue
		if(isnull(initial(our_casing.projectile_type)))
			continue

		var/obj/item/ammo_casing/casing_actual = new our_casing
		var/list/raw_casing_mats = casing_actual.get_material_composition()
		qdel(casing_actual)

		var/list/efficient_casing_mats = list()
		for(var/material in raw_casing_mats)
			efficient_casing_mats[material] = raw_casing_mats[material] * creation_efficiency

		var/mat_string = ""
		for(var/i in 1 to length(efficient_casing_mats))
			var/datum/material/our_material = efficient_casing_mats[i]
			mat_string += "[efficient_casing_mats[our_material]] cm^3 [our_material.name]"
			if(i == length(efficient_casing_mats))
				mat_string += " per cartridge"
			else
				mat_string += ", "

		valid_casings += our_casing
		valid_casings[our_casing] = casing_name_overrides[our_casing] || initial(our_casing.name)
		casing_mat_strings += mat_string

/obj/machinery/rnd/production/omnilathe/proc/fill_magazine_start(casing_type)
	if(machine_stat & (NOPOWER|BROKEN))
		if(ammo_busy)
			ammo_fill_finish(FALSE)
		return

	ammo_error_message = ""
	ammo_error_type = ""

	if(!(casing_type in possible_ammo_types))
		ammo_error_message = "AMMUNITION MISMATCH"
		ammo_error_type = "bad"
		return

	if(!loaded_magazine)
		ammo_error_message = "NO MAGAZINE INSERTED"
		return

	if(length(loaded_magazine.stored_ammo) >= loaded_magazine.max_ammo)
		ammo_error_message = "MAGAZINE IS FULL"
		ammo_error_type = "good"
		return

	if(ammo_busy)
		return

	ammo_busy = TRUE
	soundloop.start()
	set_light(l_outer_range = 1.5)
	icon_state = "colony_lathe_working"
	update_appearance()
	ammo_timer_id = addtimer(CALLBACK(src, PROC_REF(fill_round), casing_type), time_per_round, TIMER_STOPPABLE)

/obj/machinery/rnd/production/omnilathe/proc/fill_round(casing_type)
	if(machine_stat & (NOPOWER|BROKEN))
		ammo_fill_finish(FALSE)
		return

	if(!loaded_magazine || !materials?.mat_container)
		ammo_fill_finish(FALSE)
		return

	var/obj/item/ammo_casing/new_casing = new casing_type
	var/list/required_materials = new_casing.get_material_composition()
	var/list/efficient_materials = list()

	for(var/material in required_materials)
		efficient_materials[material] = required_materials[material] * creation_efficiency

	if(!materials.mat_container.has_materials(efficient_materials))
		ammo_error_message = "INSUFFICIENT MATERIALS"
		ammo_error_type = "bad"
		ammo_fill_finish(FALSE)
		qdel(new_casing)
		return

	if(!(new_casing.type in possible_ammo_types) || !loaded_magazine.give_round(new_casing))
		ammo_error_message = "AMMUNITION MISMATCH"
		ammo_error_type = "bad"
		ammo_fill_finish(FALSE)
		qdel(new_casing)
		return

	materials.mat_container.use_materials(efficient_materials)
	new_casing.set_custom_materials(efficient_materials)
	loaded_magazine.update_appearance()
	flick("ammobench_process", src)
	directly_use_energy(ROUND_UP(initial(active_power_usage) * 0.1))
	playsound(loc, 'sound/machines/piston/piston_raise.ogg', 30, TRUE)

	if(length(loaded_magazine.stored_ammo) >= loaded_magazine.max_ammo)
		ammo_error_message = "CONTAINER IS FULL"
		ammo_error_type = "good"
		ammo_fill_finish(TRUE)
		return

	SStgui.update_uis(src)
	ammo_timer_id = addtimer(CALLBACK(src, PROC_REF(fill_round), casing_type), time_per_round, TIMER_STOPPABLE)

/obj/machinery/rnd/production/omnilathe/proc/ammo_fill_finish(successfully = TRUE)
	ammo_busy = FALSE
	if(ammo_timer_id)
		deltimer(ammo_timer_id)
		ammo_timer_id = null
	soundloop.stop()
	set_light(l_outer_range = 0)
	icon_state = base_icon_state
	if(successfully)
		playsound(loc, 'sound/machines/ping.ogg', 20, TRUE)
		flick("colony_lathe_finish_print", src)
	else
		playsound(loc, 'sound/machines/buzz/buzz-sigh.ogg', 20, TRUE)
	update_appearance()
	SStgui.update_uis(src)

// Undeployed printer disguised as a normal emergency toolbox.

/obj/item/storage/toolbox/emergency/omnilathe
	var/deploy_time = 4 SECONDS
	/// Imported autolathe design IDs preserved while packed.
	var/list/imported_designs = list()
	/// Packed snapshot of local material amounts, keyed by material typepath.
	var/list/packed_materials = list()
	/// Recipe families unlocked before this printer was packed.
	var/list/unlocked_recipe_sets = list()
	/// Last selected lathe recipe set before this printer was packed.
	var/lathe_recipe_set = "autolathe"

/obj/item/storage/toolbox/emergency/omnilathe/PopulateContents()
	return

/obj/item/storage/toolbox/emergency/omnilathe/proc/transfer_contents_to_deployed_object(obj/machinery/rnd/production/omnilathe/deployed_object)
	if(!deployed_object)
		return

	atom_storage?.remove_all(deployed_object)
	for(var/obj/item/stored_item in contents)
		if(stored_item?.loc == src)
			stored_item.forceMove(deployed_object)

/obj/item/storage/toolbox/emergency/omnilathe/attack_self(mob/user)
	if(!user.can_perform_action(src, NEED_DEXTERITY))
		return

	var/turf/deploy_location = get_step(user, user.dir)
	if(deploy_location.is_blocked_turf(TRUE))
		balloon_alert(user, "insufficient room to deploy here.")
		return

	balloon_alert(user, "deploying...")
	playsound(src, 'sound/items/tools/ratchet.ogg', 25, TRUE)
	if(!do_after(user, deploy_time, src))
		return

	deploy_location = get_step(user, user.dir)
	if(deploy_location.is_blocked_turf(TRUE))
		balloon_alert(user, "insufficient room to deploy here.")
		return

	var/obj/machinery/rnd/production/omnilathe/deployed_object = new /obj/machinery/rnd/production/omnilathe(deploy_location)
	if(length(imported_designs))
		deployed_object.imported_designs = imported_designs.Copy()
	if(length(packed_materials))
		deployed_object.packed_materials = packed_materials.Copy()
	if(length(unlocked_recipe_sets))
		deployed_object.unlocked_recipe_sets = unlocked_recipe_sets.Copy()
	if(lathe_recipe_set)
		deployed_object.lathe_recipe_set = lathe_recipe_set
	transfer_contents_to_deployed_object(deployed_object)
	deployed_object.restore_packed_material_cache()
	deployed_object.rebuild_cached_designs()
	deployed_object.setDir(user.dir)
	deployed_object.modify_max_integrity(max_integrity)
	deployed_object.update_appearance()
	deployed_object.add_fingerprint(user)
	qdel(src)
