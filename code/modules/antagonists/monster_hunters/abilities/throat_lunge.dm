/// Active click-to-aim lunge granted instead of Mind Your Things when claiming The Ordinary Rabbit.
/datum/action/cooldown/mob_cooldown/charge/throat_lunge
	name = "Throat Lunge"
	desc = "Launch yourself up to four tiles at your target, smashing through tables and normal glass to rip into their throat. Against monsters, also briefly knocks them down and silences them."
	background_icon_state = "bg_wonderland"
	overlay_icon_state = null
	active_overlay_icon_state = null
	button_icon = 'icons/mob/rabbit.dmi'
	button_icon_state = "killer_rabbit"
	ranged_mousepointer = 'icons/effects/mouse_pointers/visor_reticule.dmi'
	check_flags = AB_CHECK_CONSCIOUS | AB_CHECK_HANDS_BLOCKED | AB_CHECK_INCAPACITATED
	shared_cooldown = NONE
	cooldown_time = 20 SECONDS
	charge_delay = 0
	charge_past = 0
	charge_distance = 4
	charge_speed = 0.05 SECONDS
	charge_damage = 26
	destroy_objects = FALSE
	/// Weakref to our owner's Ordinary Rabbit martial art for upgrade scaling, guard lockout, and aftermath.
	var/datum/weakref/style_ref
	/// Weakref to the atom clicked when launching the lunge.
	var/datum/weakref/lunge_target
	/// Weakref to the active move loop so smashing tables/windows can refund their wasted step.
	var/datum/weakref/active_loop
	/// Turf the lunge launched from, so on_move skips duplicating a crimson decoy over the white launch decoy.
	var/turf/launch_turf
	/// Saved transform before applying the lunge stretch so landing/knockdown restores it cleanly.
	var/matrix/lunge_base_transform
	/// Whether we already landed a strike during this lunge.
	var/hit_someone = FALSE
	/// Caps how many times breaking obstacles can refund a tick to the move loop.
	var/smash_refunds = 0

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/New(Target, datum/martial_art/ordinary_rabbit/style)
	. = ..()
	if(style)
		style_ref = WEAKREF(style)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/Remove(mob/living/remove_from)
	if(remove_from in charging)
		GLOB.move_manager.stop_looping(remove_from)
	clear_lunge_visuals(remove_from, instant = TRUE)
	UnregisterSignal(remove_from, COMSIG_LIVING_SET_BODY_POSITION)
	return ..()

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/Activate(atom/target_atom)
	if(!iscarbon(owner))
		return FALSE
	var/mob/living/carbon/hunter = owner
	if(!isturf(hunter.loc) || hunter.body_position != STANDING_UP)
		return FALSE
	if(hunter.is_holding_droppable_items())
		hunter.balloon_alert(hunter, "free your hands!")
		return FALSE
	var/turf/target_turf = get_turf(target_atom)
	if(!target_turf || target_atom == hunter || target_turf == hunter.loc || target_turf.z != hunter.z)
		return FALSE

	if(hunter.throw_mode)
		hunter.throw_mode_off(THROW_MODE_TOGGLE)
	var/datum/martial_art/ordinary_rabbit/style = style_ref?.resolve()
	style?.start_guard_lockout(hunter)

	lunge_target = WEAKREF(target_atom)
	launch_turf = hunter.loc
	hit_someone = FALSE
	smash_refunds = 0
	return ..()

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/do_charge_indicator(atom/charger, atom/charge_target)
	var/turf/target_turf = get_turf(charge_target)
	if(!target_turf)
		return
	spawn_lunge_decoy(charger, COLOR_WHITE)

	lunge_base_transform = matrix(charger.transform)
	var/dx = target_turf.x - charger.x
	var/dy = target_turf.y - charger.y
	var/matrix/stretched = matrix(lunge_base_transform)
	if(abs(dx) >= abs(dy))
		stretched.Scale(1.25, 0.82)
	else
		stretched.Scale(0.82, 1.25)
	animate(charger, transform = stretched, time = 0.08 SECONDS, flags = ANIMATION_PARALLEL, tag = "rabbit_lunge")

	var/blur_x = clamp(dx, -1, 1) * 3
	var/blur_y = clamp(dy, -1, 1) * 3
	charger.add_filter("rabbit_lunge_blur", 2, motion_blur_filter(x = blur_x, y = blur_y))
	RegisterSignal(charger, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(on_lunge_body_position_changed), override = TRUE)

	playsound(charger, 'sound/items/weapons/fwoosh.ogg', vol = 70, vary = TRUE)
	playsound(
		charger,
		pick('sound/effects/hallucinations/growl1.ogg', 'sound/effects/hallucinations/growl2.ogg', 'sound/effects/hallucinations/growl3.ogg'),
		vol = 45,
		vary = TRUE,
	)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/pre_move(datum/move_loop/source)
	. = ..()
	active_loop = WEAKREF(source)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/on_move(atom/source, atom/new_loc)
	if(!actively_moving)
		return COMPONENT_MOVABLE_BLOCK_PRE_MOVE
	if(source.loc != launch_turf)
		spawn_lunge_decoy(source, "#c4143c")

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/on_moved(atom/source)
	if(hit_someone || !isturf(source.loc))
		return
	var/mob/living/victim = find_lying_victim(source)
	if(victim)
		try_hit_target(source, victim)
		GLOB.move_manager.stop_looping(source)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/on_bump(atom/movable/source, atom/bumped_atom)
	if(bumped_atom == owner)
		return
	if(istype(bumped_atom, /obj/structure/table))
		var/obj/structure/table/table = bumped_atom
		table.deconstruct(FALSE)
		refund_smash_step()
		return
	if(istype(bumped_atom, /obj/structure/window))
		var/obj/structure/window/window = bumped_atom
		if(window.reinf || (window.resistance_flags & INDESTRUCTIBLE))
			playsound(source, 'sound/effects/glass/glasshit.ogg', vol = 70, vary = TRUE)
			playsound(source, 'sound/items/weapons/slam.ogg', vol = 65, vary = TRUE)
			source.visible_message(
				span_danger("[source] slams straight into [window] and rebounds!"),
				span_warning("You slam straight into [window]!"),
				COMBAT_MESSAGE_RANGE,
			)
			GLOB.move_manager.stop_looping(source)
			return
		window.deconstruct(FALSE)
		refund_smash_step()
		return
	if(isliving(bumped_atom))
		if(!hit_someone)
			try_hit_target(source, bumped_atom)
	GLOB.move_manager.stop_looping(source)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/hit_target(atom/movable/source, mob/living/target, damage_dealt)
	if(hit_someone || !isliving(source))
		return
	hit_someone = TRUE
	var/mob/living/attacker = source
	var/datum/martial_art/ordinary_rabbit/style = style_ref?.resolve()

	var/damage = UPGRADED_VAL(damage_dealt, style?.upgrade_level || 0)
	if(target.check_block(attacker, damage, "[attacker]'s lunge", LEAP_ATTACK))
		return

	var/is_prey = is_monster_hunter_prey(target)
	if(is_prey && style)
		damage *= style.get_prey_damage_multiplier(target, BODY_ZONE_HEAD)

	var/armor_block = target.run_armor_check(BODY_ZONE_HEAD, MELEE, armour_penetration = is_prey ? 40 : 20)
	target.apply_damage(
		damage,
		BRUTE,
		BODY_ZONE_HEAD,
		blocked = armor_block,
		wound_bonus = 22,
		attack_direction = get_dir(attacker, target),
	)

	attacker.do_attack_animation(target, ATTACK_EFFECT_BITE)
	var/atom/movable/warp_effect/impact_warp = new(get_turf(target))
	impact_warp.transform = matrix().Scale(0.15)
	animate(impact_warp, transform = matrix().Scale(0.75), alpha = 0, time = 0.3 SECONDS, easing = CUBIC_EASING | EASE_OUT)
	QDEL_IN(impact_warp, 0.3 SECONDS)

	target.add_splatter_floor()
	target.create_splatter(get_dir(attacker, target))

	playsound(target, 'sound/items/weapons/bite.ogg', vol = 75, vary = TRUE, extrarange = 3)
	playsound(target, 'sound/effects/wounds/crackandbleed.ogg', vol = 75, vary = TRUE, extrarange = 3)

	if(is_prey)
		target.Knockdown(1.5 SECONDS)
		target.set_silence_if_lower(3 SECONDS)
		target.add_filter("rabbit_lunge_hit", 2, outline_filter(size = 3, color = "#c4143c"))
		target.transition_filter("rabbit_lunge_hit", outline_filter(size = 0, color = "#c4143c"), 0.5 SECONDS)
		addtimer(CALLBACK(target, TYPE_PROC_REF(/datum, remove_filter), "rabbit_lunge_hit"), 0.5 SECONDS, TIMER_UNIQUE)
		shake_camera(target, 3, 2)

	target.visible_message(
		span_danger("[attacker] lunges straight at [target]'s throat[is_prey ? ", bowling [target.p_them()] over" : ""]!"),
		span_userdanger("[attacker] lunges straight at your throat!"),
		span_hear("You hear a wet snap and a muffled choke!"),
		COMBAT_MESSAGE_RANGE,
		attacker,
	)
	to_chat(attacker, span_danger("You lunge straight into [target]'s throat!"), type = MESSAGE_TYPE_COMBAT)
	log_combat(attacker, target, "throat-lunged (The Ordinary Rabbit)")
	style?.trigger_aftermath(attacker, target)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/charge_end(datum/move_loop/source)
	var/atom/movable/charger = source.moving
	. = ..()
	UnregisterSignal(charger, COMSIG_LIVING_SET_BODY_POSITION)
	clear_lunge_visuals(charger)
	active_loop = null
	launch_turf = null

	if(!hit_someone && isliving(charger))
		var/atom/clicked_target = lunge_target?.resolve()
		if(isliving(clicked_target) && clicked_target != charger && charger.Adjacent(clicked_target))
			try_hit_target(charger, clicked_target)

	var/datum/martial_art/ordinary_rabbit/style = style_ref?.resolve()
	if(isliving(charger))
		style?.trigger_aftermath(charger)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/proc/on_lunge_body_position_changed(mob/living/source, new_value, old_value)
	SIGNAL_HANDLER
	if(new_value != STANDING_UP)
		clear_lunge_visuals(source, instant = TRUE)
		GLOB.move_manager.stop_looping(source)

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/proc/clear_lunge_visuals(atom/movable/charger, instant = FALSE)
	if(QDELETED(charger))
		lunge_base_transform = null
		return
	charger.remove_filter("rabbit_lunge_blur")
	if(lunge_base_transform)
		if(instant)
			animate(charger, transform = lunge_base_transform, time = 0, flags = ANIMATION_PARALLEL, tag = "rabbit_lunge")
		else
			animate(charger, transform = lunge_base_transform, time = 0.1 SECONDS, flags = ANIMATION_PARALLEL, tag = "rabbit_lunge")
		lunge_base_transform = null

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/proc/spawn_lunge_decoy(atom/movable/source, tint_color)
	var/turf/decoy_turf = get_turf(source)
	if(!decoy_turf)
		return
	var/obj/effect/temp_visual/decoy/lunge/afterimage = new(decoy_turf, source)
	afterimage.alpha = 180
	afterimage.color = tint_color
	var/matrix/grown = matrix(afterimage.transform)
	grown.Scale(1.15)
	animate(afterimage, alpha = 0, transform = grown, time = 0.35 SECONDS, easing = QUAD_EASING | EASE_OUT)

/obj/effect/temp_visual/decoy/lunge
	duration = 0.35 SECONDS

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/proc/find_lying_victim(atom/movable/source)
	var/atom/clicked_target = lunge_target?.resolve()
	if(isliving(clicked_target) && clicked_target != source && clicked_target.loc == source.loc)
		return clicked_target
	for(var/mob/living/candidate in source.loc)
		if(candidate != source)
			return candidate
	return null

/datum/action/cooldown/mob_cooldown/charge/throat_lunge/proc/refund_smash_step()
	if(smash_refunds >= 4)
		return
	var/datum/move_loop/loop = active_loop?.resolve()
	if(loop)
		loop.lifetime += loop.delay
		smash_refunds++
