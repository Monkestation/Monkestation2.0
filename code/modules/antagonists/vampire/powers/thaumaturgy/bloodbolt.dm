/datum/action/cooldown/vampire/targeted/bloodbolt
	name = "Thaumaturgy: Blood Bolt"
	desc = "Hurl a bolt of scalding blood that burns, drains, and knocks a victim out cold."
	button_icon_state = "power_bloodbolt"
	active_background_icon_state = "tremere_power_plat_on"
	base_background_icon_state = "tremere_power_plat_off"
	power_explanation = "Fires a fast bolt of boiling blood at a target.\n\
		On a living victim, it deals heavy burn damage, drains 50 blood, and knocks them unconscious for 3 seconds.\n\
		Hitting an airlock forces it open; hitting a locker blasts it open. Blocked by holy wards."
	vampire_power_flags = NONE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 75
	cooldown_time = 60 SECONDS
	target_range = 80 // Sniper :)
	power_activates_immediately = FALSE
	prefire_message = "Aim your Blood Bolt."
	ranged_mousepointer = 'icons/effects/mouse_pointers/vampire_bloodbolt.dmi'

/datum/action/cooldown/vampire/targeted/bloodbolt/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/living_owner = owner
	living_owner.balloon_alert(living_owner, "you fire a blood bolt!")
	living_owner.face_atom(target_atom)
	living_owner.changeNext_move(CLICK_CD_RANGE)
	living_owner.newtonian_move(get_dir(target_atom, living_owner))

	var/obj/projectile/magic/arcane_barrage/vampire/bolt = new(living_owner.loc)
	// bolt.vampire_power = src
	bolt.firer = living_owner
	bolt.fired_from = src
	bolt.original = target_atom
	bolt.def_zone = ran_zone(living_owner.zone_selected)
	bolt.aim_projectile(target_atom, living_owner)
	INVOKE_ASYNC(bolt, TYPE_PROC_REF(/obj/projectile, fire))

	playsound(living_owner, 'sound/effects/vampires/bloodbolt_fire.ogg', 60, TRUE)
	power_activated_sucessfully()

/**
 * 	# Blood Bolt
 *
 *	This is the projectile this Power will fire.
 */
/obj/projectile/magic/arcane_barrage/vampire
	name = "blood bolt"
	icon_state = "mini_leaper"
	damage = 40
	hitsound = 'sound/effects/vampires/bloodbolt.ogg'
	antimagic_flags = MAGIC_RESISTANCE_HOLY
	// var/datum/action/cooldown/vampire/targeted/bloodbolt/vampire_power

/obj/projectile/magic/arcane_barrage/vampire/on_hit(atom/target, blocked = 0, pierce_hit)
	if(istype(target, /obj/structure/closet))
		var/obj/structure/closet/hit_closet = target
		hit_closet.bust_open()
		qdel(src)
		return BULLET_ACT_HIT

	if(istype(target, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/airlock = target
		airlock.open(FORCING_DOOR_CHECKS)
		qdel(src)
		return BULLET_ACT_HIT

	if(isliving(target))
		var/mob/living/living_target = target
		living_target.blood_particles(5, angle = rand(0, 360), min_deviation = -180, max_deviation = 180)
		living_target.blood_volume = max(living_target.blood_volume - 50, 0)
		living_target.emote("scream")
		living_target.set_jitter_if_lower(6 SECONDS)
		living_target.Unconscious(3 SECONDS)
		living_target.visible_message(span_danger("[living_target]'s wounds spray boiling blood!"), span_userdanger("Your blood boils inside your veins!"))
		qdel(src)
		return BULLET_ACT_HIT
	. = ..()
