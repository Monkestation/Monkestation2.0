/obj/item/ammo_casing
	name = "bullet casing"
	desc = "A bullet casing."
	icon = 'icons/obj/weapons/guns/ammo.dmi'
	icon_state = "s-casing"
	worn_icon_state = "bullet"
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY
	custom_materials = list(/datum/material/iron = SMALL_MATERIAL_AMOUNT*5)
	override_notes = TRUE
	custom_materials = AMMO_MATS_BASIC
	///What sound should play when this ammo is fired
	var/fire_sound = null
	///Which kind of guns it can be loaded into
	var/caliber = null
	///The bullet type to create when New() is called
	var/projectile_type = null
	///the loaded projectile in this ammo casing
	var/obj/projectile/loaded_projectile = null
	///Pellets for spreadshot
	var/pellets = 1
	///Variance for inaccuracy fundamental to the casing
	var/variance = 0
	///Randomspread for automatics
	var/randomspread = 0
	///Delay for energy weapons
	var/delay = 0
	///Override this to make your gun have a faster fire rate, in tenths of a second. 4 is the default gun cooldown.
	var/click_cooldown_override = 0
	///the visual effect appearing when the ammo is fired.
	var/firing_effect_type = /obj/effect/temp_visual/dir_setting/firing_effect
	var/heavy_metal = TRUE
	///pacifism check for boolet, set to FALSE if bullet is non-lethal
	var/harmful = TRUE
	/// Can this bullet casing be printed at an ammunition workbench?
	var/can_be_printed = TRUE
	/// If it can be printed, does this casing require an advanced ammunition datadisk? Mainly for specialized ammo.
	/// Rubbers aren't advanced. Standard ammo (or FMJ if you're particularly pedantic) isn't advanced.
	/// Think more specialized or weird, niche ammo, like armor-piercing, incendiary, hollowpoint, or God forbid, phasic.
	var/advanced_print_req = FALSE
	/// sound we play when ejected a gun and hit the floor
	var/bullet_bounce_sound = null
	var/bullet_bounce_sound_volume = 50

/obj/item/ammo_casing/spent
	name = "spent bullet casing"
	loaded_projectile = null

/obj/item/ammo_casing/Initialize(mapload)
	. = ..()
	if(projectile_type)
		loaded_projectile = new projectile_type(src)
	pixel_x = base_pixel_x + rand(-10, 10)
	pixel_y = base_pixel_y + rand(-10, 10)
	setDir(pick(GLOB.alldirs))
	update_appearance()
	update_trash_trait()

/obj/item/ammo_casing/Destroy()
	var/turf/T = get_turf(src)
	if(T && !loaded_projectile && is_station_level(T.z))
		SSblackbox.record_feedback("tally", "station_mess_destroyed", 1, name)
	QDEL_NULL(loaded_projectile)
	return ..()

/obj/item/ammo_casing/add_weapon_description()
	AddElement(/datum/element/weapon_description, attached_proc = PROC_REF(add_notes_ammo))

/**
 *
 * Outputs type-specific weapon stats for ammunition based on the projectile loaded inside the casing.
 * Distinguishes between critting and stam-critting in separate lines
 *
 */
/obj/item/ammo_casing/proc/add_notes_ammo()
	// Try to get a projectile to derive stats from
	var/obj/projectile/exam_proj = projectile_type
	var/initial_damage = initial(exam_proj.damage)
	var/initial_stamina = initial(exam_proj.stamina)
	// projectile damage multiplier for guns with snowflaked damage multipliers
	var/proj_damage_mult = 1
	if(!ispath(exam_proj) || pellets == 0)
		return

	// are we in an ammo box?
	if(isammobox(loc))
		var/obj/item/ammo_box/our_box = loc
		// is our ammo box in a gun?
		if(isgun(our_box.loc))
			var/obj/item/gun/our_gun = our_box.loc
			// grab the damage multiplier
			proj_damage_mult = our_gun.projectile_damage_multiplier
	// if not, are we just in a gun e.g. chambered
	else if(isgun(loc))
		var/obj/item/gun/our_gun = loc
		// grab the damage multiplier.
		proj_damage_mult = our_gun.projectile_damage_multiplier
	var/list/readout = list()
	if(proj_damage_mult <= 0 || (initial_damage <= 0 && initial_stamina <= 0))
		return "Our legal team has determined the offensive nature of these [span_warning(caliber)] rounds to be esoteric."
	// No dividing by 0
	if(initial_damage)
		readout += "Most monkeys our legal team subjected to these [span_warning(caliber)] rounds succumbed to their wounds after [span_warning("[HITS_TO_CRIT((initial(exam_proj.damage) * proj_damage_mult) * pellets)] round\s")] at point-blank, taking [span_warning("[pellets] projectile\s")] per round."
	if(initial_stamina)
		readout += "[!readout.len ? "Most monkeys" : "More fortunate monkeys"] collapsed from exhaustion after [span_warning("[HITS_TO_CRIT((initial(exam_proj.stamina) * proj_damage_mult) * pellets)]")] of these [span_warning("[caliber]")] rounds."
	if(pellets > 1)
		var/list/pellet_totals = list()
		if(initial_damage)
			pellet_totals += "[span_warning("[round(initial_damage * proj_damage_mult * pellets, 0.01)] damage")] ([round(initial_damage * proj_damage_mult, 0.01)] per pellet)"
		if(initial_stamina)
			pellet_totals += "[span_warning("[round(initial_stamina * proj_damage_mult * pellets, 0.01)] stamina")] ([round(initial_stamina * proj_damage_mult, 0.01)] per pellet)"
		readout += "Each round fires [span_warning("[pellets] pellets")], dealing [english_list(pellet_totals)] in total if every pellet lands."
	if(initial(exam_proj.armour_penetration) > 0)
		readout += "These [span_warning("[caliber]")] rounds [span_warning("ignore [initial(exam_proj.armour_penetration)]% of armor")]."
	else if(initial(exam_proj.armour_penetration) < 0)
		readout += "Armor is [span_warning("[abs(initial(exam_proj.armour_penetration))]% more effective")] against these [span_warning("[caliber]")] rounds."
	if(initial(exam_proj.weak_against_armour))
		readout += "These [span_warning("[caliber]")] rounds are [span_warning("weak against armor")], so armor is [ARMOR_WEAKENED_MULTIPLIER]x as effective."
	return readout.Join("\n") // Sending over a single string, rather than the whole list

/obj/item/ammo_casing/update_icon_state()
	icon_state = "[initial(icon_state)][loaded_projectile ? "-live" : null]"
	return ..()

/obj/item/ammo_casing/update_desc()
	desc = "[initial(desc)][loaded_projectile ? null : " This one is spent."]"
	return ..()

/*
 * On accidental consumption, 'spend' the ammo, and add in some gunpowder
 */
/obj/item/ammo_casing/on_accidental_consumption(mob/living/carbon/victim, mob/living/carbon/user, obj/item/source_item,  discover_after = TRUE)
	if(loaded_projectile)
		loaded_projectile = null
		update_appearance()
		victim.reagents?.add_reagent(/datum/reagent/gunpowder, 3)
		source_item?.reagents?.add_reagent(/datum/reagent/gunpowder, source_item.reagents.total_volume*(2/3))
	update_trash_trait()
	return ..()

//proc to magically refill a casing with a new projectile
/obj/item/ammo_casing/proc/newshot() //For energy weapons, syringe gun, shotgun shells and wands (!).
	if(!loaded_projectile)
		loaded_projectile = new projectile_type(src, src)
	update_trash_trait()

/obj/item/ammo_casing/attackby(obj/item/attacking_item, mob/user, list/modifiers, list/attack_modifiers)
	if(istype(attacking_item, /obj/item/ammo_box))
		var/obj/item/ammo_box/box = attacking_item
		if(isturf(loc))
			var/boolets = 0
			for(var/obj/item/ammo_casing/bullet in loc)
				if (box.stored_ammo.len >= box.max_ammo)
					break
				if (bullet.loaded_projectile)
					if (box.give_round(bullet, 0))
						boolets++
				else
					continue
			if (boolets > 0)
				box.update_appearance()
				to_chat(user, span_notice("You collect [boolets] shell\s. [box] now contains [box.stored_ammo.len] shell\s."))
			else
				to_chat(user, span_warning("You fail to collect anything!"))
	else
		return ..()

/obj/item/ammo_casing/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	bounce_away(bounce_angle = rand(0, 360), spread_multiplier = 0.75, still_warm = FALSE, sound_delay = 0)
	return ..()

/obj/item/ammo_casing/proc/bounce_away(bounce_angle, spread_multiplier = 1, pixel_mess = TRUE, still_warm = FALSE, sound_delay = 3)
	if(!heavy_metal)
		return
	update_appearance()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return
	if(pixel_mess)
		pixel_x = base_pixel_x + rand(-world.icon_size/4, world.icon_size/4)
		pixel_y = base_pixel_y + rand(-world.icon_size/4, world.icon_size/4)
	SpinAnimation(speed = 10, loops = 1)
	if(!isnull(bounce_angle))
		//cool awesome physics this is so sick tbh
		AddComponent(/datum/component/movable_physics, \
			physics_flags = MPHYSICS_QDEL_WHEN_NO_MOVEMENT, \
			angle = bounce_angle, \
			horizontal_velocity = rand(4.5 * 100, 5.5 * 100) * spread_multiplier * 0.01, \
			vertical_velocity = -rand(4 * 100, 4.5 * 100) * spread_multiplier * 0.01, \
			horizontal_friction = rand(0.2 * 100, 0.24 * 100) * spread_multiplier * 0.01, \
			vertical_friction = 10 * spread_multiplier * 0.05, \
			z_floor = 0, \
		)
	if(still_warm && our_turf.bullet_sizzle)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), src, 'sound/items/tools/welder.ogg', 20, 1), sound_delay) //If the turf is made of water and the shell casing is still hot, make a sizzling sound when it's ejected.
		return
	if(bullet_bounce_sound)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), src, bullet_bounce_sound, bullet_bounce_sound_volume, 1), sound_delay)
		return
	if(our_turf.bullet_bounce_sound)
		addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(playsound), src, our_turf.bullet_bounce_sound, 20, 1), sound_delay) //Soft / non-solid turfs that shouldn't make a sound when a shell casing is ejected over them.

/obj/item/ammo_casing/throw_proj(atom/target, turf/targloc, mob/living/user, params, spread, atom/fired_from)
	. = ..()
	update_trash_trait()

/obj/item/ammo_casing/refresh_shot()
	. = ..()
	update_trash_trait()

/obj/item/ammo_casing/proc/update_trash_trait()
	if(QDELETED(loaded_projectile))
		ADD_TRAIT(src, TRAIT_TRASH_ITEM, TRAIT_GENERIC)
	else
		REMOVE_TRAIT(src, TRAIT_TRASH_ITEM, TRAIT_GENERIC)
