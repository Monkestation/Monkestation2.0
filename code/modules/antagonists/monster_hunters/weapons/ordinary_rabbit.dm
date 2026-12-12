/// Unarmed Monster Hunter martial art claimed in place of a trick weapon.
/datum/martial_art/ordinary_rabbit
	name = "The Ordinary Rabbit"
	id = MARTIALART_ORDINARY_RABBIT
	help_verb = /mob/living/proc/ordinary_rabbit_help
	smashes_tables = TRUE
	locked_to_use = TRUE
	block_chance = 50
	var/ui_desc = "Forgo a trick weapon altogether and fight bare-handed. Unsubtle and unforgiving up close: cuts through monster defenses, turns touch spells back on their casters, and lets you lunge straight at your prey's throat."
	/// Forge upgrade tier (+0 to +3), matching trick weapons via UPGRADED_VAL.
	var/upgrade_level = 0
	/// Whether the braced crouch and rim glow are currently applied to the holder.
	var/guard_visual_active = FALSE
	/// Saved transform before applying the guard crouch so exit/knockdown restores it without clobbering size.
	var/matrix/guard_base_transform
	/// Timer handle to pop guard visuals on as soon as post-attack lockout expires.
	var/guard_visual_timer
	/// Mobs currently flying from Hind-Leg Kick that have our temporary impact listeners.
	var/list/mob/living/kicked_targets
	/// Breakable obstacle structures that combat-mode bare-handed strikes can smash directly.
	var/list/smashable_structures = list(
		/obj/structure/barricade,
		/obj/structure/girder,
		/obj/structure/grille,
		/obj/structure/rack,
		/obj/structure/table,
		/obj/structure/window,
		/obj/structure/window_sill,
	)
	COOLDOWN_DECLARE(kick_cooldown)
	COOLDOWN_DECLARE(guard_lockout)

/datum/martial_art/ordinary_rabbit/Destroy()
	if(guard_visual_timer)
		deltimer(guard_visual_timer)
		guard_visual_timer = null
	for(var/mob/living/kicked as anything in kicked_targets)
		cleanup_kick_target(kicked)
	kicked_targets = null
	guard_base_transform = null
	return ..()

/datum/martial_art/ordinary_rabbit/activate_style(mob/living/new_holder)
	. = ..()
	RegisterSignals(new_holder, list(COMSIG_ATOM_ITEM_INTERACTION, COMSIG_ATOM_ITEM_INTERACTION_SECONDARY), PROC_REF(on_touch_spell_received))
	RegisterSignals(
		new_holder,
		list(
			COMSIG_LIVING_THROW_MODE_TOGGLE,
			COMSIG_MOB_EQUIPPED_ITEM,
			COMSIG_MOB_UNEQUIPPED_ITEM,
			COMSIG_MOB_STATCHANGE,
		),
		PROC_REF(on_guard_state_changed),
	)
	RegisterSignal(new_holder, COMSIG_LIVING_SET_BODY_POSITION, PROC_REF(on_body_position_changed))
	RegisterSignal(new_holder, COMSIG_LIVING_POST_UPDATE_TRANSFORM, PROC_REF(on_post_update_transform))
	update_guard_visuals(new_holder)

/datum/martial_art/ordinary_rabbit/deactivate_style(mob/living/remove_from)
	if(guard_visual_timer)
		deltimer(guard_visual_timer)
		guard_visual_timer = null
	clear_guard_visuals(remove_from)
	UnregisterSignal(
		remove_from,
		list(
			COMSIG_ATOM_ITEM_INTERACTION,
			COMSIG_ATOM_ITEM_INTERACTION_SECONDARY,
			COMSIG_LIVING_THROW_MODE_TOGGLE,
			COMSIG_MOB_EQUIPPED_ITEM,
			COMSIG_MOB_UNEQUIPPED_ITEM,
			COMSIG_MOB_STATCHANGE,
			COMSIG_LIVING_SET_BODY_POSITION,
			COMSIG_LIVING_POST_UPDATE_TRANSFORM,
		),
	)
	return ..()

/// Negates brute reduction from physiology and bodyparts against Monster Hunter prey.
/datum/martial_art/ordinary_rabbit/proc/get_prey_damage_multiplier(mob/living/victim, def_zone)
	. = 1
	var/datum/physiology/physiology = astype(victim, /mob/living/carbon/human)?.physiology
	if(physiology && physiology.brute_mod < 1)
		. /= physiology.brute_mod

	var/obj/item/bodypart/affecting = victim.get_bodypart(check_zone(def_zone))
	if(affecting && affecting.brute_modifier < 1)
		. /= affecting.brute_modifier

/// Returns TRUE when throw-mode active guard is currently live.
/datum/martial_art/ordinary_rabbit/proc/can_guard(mob/living/user)
	if(!active || QDELETED(user))
		return FALSE
	if(!user.throw_mode || user.is_holding_droppable_items())
		return FALSE
	if(user.body_position != STANDING_UP || user.incapacitated(IGNORE_GRAB))
		return FALSE
	return COOLDOWN_FINISHED(src, guard_lockout)

/// Starts the post-attack guard lockout and schedules guard visuals to return if still guarding.
/datum/martial_art/ordinary_rabbit/proc/start_guard_lockout(mob/living/user)
	var/lockout = 2.5 SECONDS
	COOLDOWN_START(src, guard_lockout, lockout)
	clear_guard_visuals(user)
	if(guard_visual_timer)
		deltimer(guard_visual_timer)
	// COOLDOWN_FINISHED uses strict < world.time, so wait one extra tick before re-enabling guard visuals
	guard_visual_timer = addtimer(CALLBACK(src, PROC_REF(on_guard_lockout_expired), WEAKREF(user)), lockout + world.tick_lag, TIMER_STOPPABLE)

/datum/martial_art/ordinary_rabbit/proc/on_guard_lockout_expired(datum/weakref/user_ref)
	guard_visual_timer = null
	var/mob/living/user = user_ref?.resolve()
	if(user)
		update_guard_visuals(user)

/datum/martial_art/ordinary_rabbit/proc/on_guard_state_changed(mob/living/source)
	SIGNAL_HANDLER
	update_guard_visuals(source)

/datum/martial_art/ordinary_rabbit/proc/on_body_position_changed(mob/living/source, new_value, old_value)
	SIGNAL_HANDLER
	// fires right before on_lying_down() calls update_transform(), so snap out of the crouch before it rotates us
	if(new_value != STANDING_UP)
		clear_guard_visuals(source, instant = TRUE)
	else
		update_guard_visuals(source)

/datum/martial_art/ordinary_rabbit/proc/on_post_update_transform(mob/living/source, resize, lying_angle, is_opposite_angle)
	SIGNAL_HANDLER
	if(guard_visual_active && guard_base_transform && resize != RESIZE_DEFAULT_SIZE)
		guard_base_transform.Scale(resize)

/datum/martial_art/ordinary_rabbit/proc/update_guard_visuals(mob/living/user)
	if(can_guard(user))
		if(guard_visual_active)
			return
		guard_visual_active = TRUE
		guard_base_transform = matrix(user.transform)
		var/matrix/crouch = matrix(guard_base_transform)
		crouch.Scale(1.06, 0.94)
		user.add_filter("rabbit_guard", 2, drop_shadow_filter(x = 0, y = 0, size = 1, color = "#c4143c80"))
		animate(user, transform = crouch, time = 0.15 SECONDS, flags = ANIMATION_PARALLEL, tag = "rabbit_guard")
		return
	clear_guard_visuals(user)

/datum/martial_art/ordinary_rabbit/proc/clear_guard_visuals(mob/living/user, instant = FALSE)
	if(QDELETED(user))
		guard_visual_active = FALSE
		guard_base_transform = null
		return
	user.remove_filter("rabbit_guard")
	if(guard_visual_active && guard_base_transform)
		if(instant)
			animate(user, transform = guard_base_transform, time = 0, flags = ANIMATION_PARALLEL, tag = "rabbit_guard")
		else
			animate(user, transform = guard_base_transform, time = 0.15 SECONDS, flags = ANIMATION_PARALLEL, tag = "rabbit_guard")
	guard_visual_active = FALSE
	guard_base_transform = null

/// Applies or refreshes post-fight exposure, bloodied hands, and bloody footprints.
/datum/martial_art/ordinary_rabbit/proc/trigger_aftermath(mob/living/user, mob/living/victim)
	if(QDELETED(user))
		return
	var/list/blood_dna = get_combat_blood_dna(victim, user)
	user.apply_status_effect(/datum/status_effect/ordinary_rabbit_aftermath, blood_dna)
	if(ishuman(user))
		var/mob/living/carbon/human/human_user = user
		human_user.add_blood_DNA_to_items(blood_dna, ITEM_SLOT_GLOVES|ITEM_SLOT_HANDS)
		// forensics_helpers clamps blood_in_hands with min(), leaving bare hands at 0
		if(isnull(human_user.gloves))
			human_user.blood_in_hands = max(human_user.blood_in_hands, 3)
			human_user.update_worn_gloves()

/datum/martial_art/ordinary_rabbit/proc/get_combat_blood_dna(mob/living/victim, mob/living/fallback)
	if(iscarbon(victim))
		var/mob/living/carbon/carbon_victim = victim
		var/list/victim_dna = carbon_victim.get_blood_dna_list()
		if(length(victim_dna) && has_blood_flag(victim_dna, BLOOD_COVER_TURFS))
			return victim_dna
	if(iscarbon(fallback))
		var/mob/living/carbon/carbon_fallback = fallback
		var/list/fallback_dna = carbon_fallback.get_blood_dna_list()
		if(length(fallback_dna) && has_blood_flag(fallback_dna, BLOOD_COVER_TURFS))
			return fallback_dna
	return list("red blood" = get_blood_type(BLOOD_TYPE_MEAT))

/// Increments the style's upgrade tier at the Weapon Forge (up to +3).
/datum/martial_art/ordinary_rabbit/proc/upgrade_style()
	if(upgrade_level >= 3)
		return FALSE
	upgrade_level++
	return TRUE

/datum/martial_art/ordinary_rabbit/unarmed_strike(mob/living/source, atom/attack_target, proximity, modifiers)
	if(isliving(attack_target))
		return ..()
	if(!proximity || !is_type_in_list(attack_target, smashable_structures))
		return NONE
	if(!(source.istate & ISTATE_HARM) || (source.istate & (ISTATE_SECONDARY | ISTATE_CONTROL)))
		return NONE
	if(!can_use(source))
		return NONE
	if(istype(attack_target, /obj/structure/table) && isliving(source.pulling))
		return NONE
	var/obj/effect/bnnuy/rift = locate() in get_turf(attack_target)
	if(rift && rift.hunter_mind == source.mind)
		return NONE
	var/obj/structure/target_structure = attack_target
	if(!target_structure.uses_integrity || (target_structure.resistance_flags & INDESTRUCTIBLE))
		return NONE
	if(source.is_holding_droppable_items())
		source.balloon_alert(source, "free your other hand!")
		return NONE

	start_guard_lockout(source)
	var/damage = UPGRADED_VAL(21, upgrade_level)
	if(istype(target_structure, /obj/structure/table) || istype(target_structure, /obj/structure/flippedtable))
		damage *= 2

	source.do_attack_animation(target_structure, pick(ATTACK_EFFECT_CLAW, ATTACK_EFFECT_PUNCH))
	source.changeNext_move(CLICK_CD_MELEE)

	var/matrix/base_transform = matrix(source.transform)
	var/matrix/squashed = matrix(base_transform)
	squashed.Scale(1.15, 0.9)
	animate(source, transform = squashed, time = 0.08 SECONDS, flags = ANIMATION_PARALLEL, tag = "rabbit_strike")
	animate(transform = base_transform, time = 0.12 SECONDS)

	playsound(target_structure, SFX_PUNCH, vol = 55, vary = TRUE, extrarange = 2)
	target_structure.take_damage(damage, BRUTE, MELEE, sound_effect = TRUE, attack_dir = get_dir(source, target_structure))
	source.visible_message(
		span_danger("[source] ferally slams [target_structure]!"),
		span_danger("You ferally slam [target_structure]!"),
		COMBAT_MESSAGE_RANGE,
	)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/martial_art/ordinary_rabbit/harm_act(mob/living/attacker, mob/living/defender)
	if(attacker == defender)
		return MARTIAL_ATTACK_INVALID
	if(attacker.is_holding_droppable_items())
		attacker.balloon_alert(attacker, "free your other hand!")
		return MARTIAL_ATTACK_INVALID

	start_guard_lockout(attacker)

	var/damage = UPGRADED_VAL(21, upgrade_level)
	if(defender.check_block(attacker, damage, "[attacker]'s strike", UNARMED_ATTACK))
		return MARTIAL_ATTACK_FAIL

	var/def_zone = check_zone(attacker.zone_selected)
	var/is_prey = is_monster_hunter_prey(defender)
	if(is_prey)
		damage *= get_prey_damage_multiplier(defender, def_zone)

	var/armor_block = defender.run_armor_check(def_zone, MELEE, armour_penetration = is_prey ? 40 : 20)
	defender.apply_damage(
		damage,
		BRUTE,
		def_zone,
		blocked = armor_block,
		wound_bonus = 22,
		attack_direction = get_dir(attacker, defender),
	)

	attacker.do_attack_animation(defender, pick(ATTACK_EFFECT_CLAW, ATTACK_EFFECT_PUNCH))
	var/matrix/base_transform = matrix(attacker.transform)
	var/matrix/squashed = matrix(base_transform)
	squashed.Scale(1.15, 0.9)
	animate(attacker, transform = squashed, time = 0.08 SECONDS, flags = ANIMATION_PARALLEL, tag = "rabbit_strike")
	animate(transform = base_transform, time = 0.12 SECONDS)

	defender.add_filter("rabbit_hit_flare", 2, outline_filter(size = 2, color = "#c4143c"))
	defender.transition_filter("rabbit_hit_flare", outline_filter(size = 0, color = "#c4143c"), 0.25 SECONDS)
	addtimer(CALLBACK(defender, TYPE_PROC_REF(/datum, remove_filter), "rabbit_hit_flare"), 0.25 SECONDS, TIMER_UNIQUE)

	if(is_prey)
		var/atom/movable/warp_effect/ripple = new(get_turf(defender))
		ripple.transform = matrix().Scale(0.15)
		animate(ripple, transform = matrix().Scale(0.6), alpha = 0, time = 0.25 SECONDS, easing = CUBIC_EASING | EASE_OUT)
		QDEL_IN(ripple, 0.25 SECONDS)

	playsound(defender, SFX_PUNCH, vol = 60, vary = TRUE, extrarange = 2)
	playsound(defender, pick('sound/effects/wounds/crack1.ogg', 'sound/effects/wounds/crack2.ogg'), vol = 35, vary = TRUE, extrarange = 2)
	if(is_prey)
		playsound(defender, pick('sound/effects/wounds/crackandbleed.ogg', 'sound/items/weapons/bite.ogg'), vol = 50, vary = TRUE, extrarange = 2)

	var/hit_verb = pick("mauls", "rends", "batters", "savages")
	var/hit_verb_self = copytext(hit_verb, 1, -1)
	defender.visible_message(
		span_danger("[attacker] ferally [hit_verb] [defender]!"),
		span_userdanger("[attacker] ferally [hit_verb] you!"),
		span_hear("You hear a sickening crunch of flesh and bone!"),
		COMBAT_MESSAGE_RANGE,
		attacker,
	)
	to_chat(attacker, span_danger("You ferally [hit_verb_self] [defender]!"), type = MESSAGE_TYPE_COMBAT)
	log_combat(attacker, defender, "ferally struck (The Ordinary Rabbit)")
	trigger_aftermath(attacker, defender)
	return MARTIAL_ATTACK_SUCCESS

/datum/martial_art/ordinary_rabbit/disarm_act(mob/living/attacker, mob/living/defender)
	if(attacker == defender)
		return MARTIAL_ATTACK_INVALID
	if(attacker.is_holding_droppable_items())
		attacker.balloon_alert(attacker, "free your other hand!")
		return MARTIAL_ATTACK_INVALID
	if(!COOLDOWN_FINISHED(src, kick_cooldown))
		attacker.balloon_alert(attacker, "kick recharging!")
		return MARTIAL_ATTACK_INVALID

	start_guard_lockout(attacker)

	if(defender.check_block(attacker, 0, "[attacker]'s kick", UNARMED_ATTACK))
		return MARTIAL_ATTACK_FAIL

	COOLDOWN_START(src, kick_cooldown, 3.5 SECONDS)
	attacker.do_attack_animation(defender, ATTACK_EFFECT_KICK)
	playsound(defender, 'sound/effects/hit_kick.ogg', vol = 65, vary = TRUE)
	playsound(defender, 'sound/items/weapons/thudswoosh.ogg', vol = 50, vary = TRUE)

	var/atom/movable/warp_effect/pop = new(get_turf(defender))
	pop.transform = matrix().Scale(0.1)
	animate(pop, transform = matrix().Scale(0.45), alpha = 0, time = 0.2 SECONDS, easing = CUBIC_EASING | EASE_OUT)
	QDEL_IN(pop, 0.2 SECONDS)

	var/kick_dir = get_dir(attacker, defender) || attacker.dir
	var/dx = (kick_dir & EAST) ? 1 : ((kick_dir & WEST) ? -1 : 0)
	var/dy = (kick_dir & NORTH) ? 1 : ((kick_dir & SOUTH) ? -1 : 0)
	defender.add_filter("rabbit_kick_blur", 2, motion_blur_filter(x = dx * 2, y = dy * 2))
	defender.transition_filter("rabbit_kick_blur", motion_blur_filter(x = 0, y = 0), 0.25 SECONDS)
	addtimer(CALLBACK(defender, TYPE_PROC_REF(/datum, remove_filter), "rabbit_kick_blur"), 0.25 SECONDS, TIMER_UNIQUE)

	LAZYSET(kicked_targets, defender, attacker)
	RegisterSignal(defender, COMSIG_MOVABLE_IMPACT, PROC_REF(on_kick_impact), override = TRUE)
	RegisterSignal(defender, COMSIG_MOVABLE_THROW_LANDED, PROC_REF(on_kick_landed), override = TRUE)
	RegisterSignal(defender, COMSIG_QDELETING, PROC_REF(on_kick_qdeleting), override = TRUE)

	var/atom/throw_target = get_edge_target_turf(defender, kick_dir)
	defender.throw_at(throw_target, 3, 2, attacker, spin = FALSE, gentle = TRUE)

	defender.visible_message(
		span_danger("[attacker] drives a vicious hind-leg kick into [defender], sending [defender.p_them()] skidding back!"),
		span_userdanger("[attacker] kicks you hard, sending you flying back!"),
		span_hear("You hear a heavy thud!"),
		COMBAT_MESSAGE_RANGE,
		attacker,
	)
	to_chat(attacker, span_danger("You kick [defender] back!"), type = MESSAGE_TYPE_COMBAT)
	log_combat(attacker, defender, "hind-leg kicked (The Ordinary Rabbit)")
	return MARTIAL_ATTACK_SUCCESS

/datum/martial_art/ordinary_rabbit/proc/on_kick_impact(mob/living/defender, atom/hit_atom, datum/thrownthing/throwingdatum)
	SIGNAL_HANDLER
	var/mob/living/attacker = LAZYACCESS(kicked_targets, defender)
	cleanup_kick_target(defender)
	if(!hit_atom?.density || hit_atom == defender || hit_atom == attacker)
		return
	var/armor_block = defender.run_armor_check(BODY_ZONE_CHEST, MELEE)
	defender.apply_damage(9, BRUTE, BODY_ZONE_CHEST, blocked = armor_block, wound_bonus = CANT_WOUND)
	playsound(defender, pick('sound/items/weapons/slam.ogg', 'sound/effects/gravhit.ogg'), vol = 55, vary = TRUE)
	shake_camera(defender, 1, 2)
	var/matrix/base_transform = matrix(defender.transform)
	var/matrix/squashed = matrix(base_transform)
	squashed.Scale(0.85, 1.15)
	animate(defender, transform = squashed, time = 0.08 SECONDS, flags = ANIMATION_PARALLEL, tag = "rabbit_kick_impact")
	animate(transform = base_transform, time = 0.12 SECONDS)
	defender.visible_message(
		span_danger("[defender] slams hard into [hit_atom]!"),
		span_userdanger("You slam hard into [hit_atom]!"),
		COMBAT_MESSAGE_RANGE,
	)
	if(attacker)
		log_combat(attacker, defender, "kicked into [hit_atom] (The Ordinary Rabbit)")

/datum/martial_art/ordinary_rabbit/proc/on_kick_landed(mob/living/defender)
	SIGNAL_HANDLER
	cleanup_kick_target(defender)

/datum/martial_art/ordinary_rabbit/proc/on_kick_qdeleting(mob/living/defender)
	SIGNAL_HANDLER
	cleanup_kick_target(defender)

/datum/martial_art/ordinary_rabbit/proc/cleanup_kick_target(mob/living/defender)
	if(QDELETED(defender))
		LAZYREMOVE(kicked_targets, defender)
		return
	UnregisterSignal(defender, list(COMSIG_MOVABLE_IMPACT, COMSIG_MOVABLE_THROW_LANDED, COMSIG_QDELETING))
	LAZYREMOVE(kicked_targets, defender)

/datum/martial_art/ordinary_rabbit/check_block(mob/living/user, atom/movable/hitby, damage, attack_text, attack_type, ...)
	if(!can_guard(user))
		return NONE
	if(attack_type == PROJECTILE_ATTACK || attack_type == THROWN_PROJECTILE_ATTACK)
		return NONE
	if(!prob(block_chance))
		return NONE

	playsound(user, 'sound/items/weapons/fwoosh.ogg', vol = 55, vary = TRUE)
	playsound(user, 'sound/items/weapons/slap.ogg', vol = 55, vary = TRUE)

	user.add_filter("rabbit_block", 2, outline_filter(size = 2, color = COLOR_WHITE))
	user.transition_filter("rabbit_block", outline_filter(size = 0, color = "#c4143c"), 0.2 SECONDS)
	addtimer(CALLBACK(user, TYPE_PROC_REF(/datum, remove_filter), "rabbit_block"), 0.2 SECONDS, TIMER_UNIQUE)

	var/mob/living/attacker = GET_ASSAILANT(hitby)
	var/recoil_dir = attacker ? get_dir(attacker, user) : turn(user.dir, 180)
	var/rx = (recoil_dir & EAST) ? 3 : ((recoil_dir & WEST) ? -3 : 0)
	var/ry = (recoil_dir & NORTH) ? 3 : ((recoil_dir & SOUTH) ? -3 : 0)
	animate(user, pixel_x = rx, pixel_y = ry, time = 0.06 SECONDS, flags = ANIMATION_PARALLEL | ANIMATION_RELATIVE, tag = "rabbit_recoil")
	animate(pixel_x = -rx, pixel_y = -ry, time = 0.14 SECONDS, flags = ANIMATION_RELATIVE)

	user.visible_message(
		span_danger("[user] slips aside and turns [attack_text] away bare-handed!"),
		span_userdanger("You deflect [attack_text] bare-handed!"),
		COMBAT_MESSAGE_RANGE,
	)
	return SUCCESSFUL_BLOCK

/// Reverses hostile touch spells back onto their caster before the spell's own item signal fires.
/datum/martial_art/ordinary_rabbit/proc/on_touch_spell_received(mob/living/source, mob/living/attacker, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER
	if(!istype(tool, /obj/item/melee/touch_attack))
		return NONE
	var/obj/item/melee/touch_attack/touch_weapon = tool
	if(!touch_weapon.dangerous || attacker == source)
		return NONE
	var/datum/action/cooldown/spell/touch/touch_spell = touch_weapon.spell_which_made_us?.resolve()
	if(!touch_spell)
		return NONE
	if(istype(touch_weapon, /obj/item/melee/touch_attack/lay_on_hands))
		var/datum/action/cooldown/spell/touch/lay_on_hands/loh_spell = touch_spell
		if(!istype(loh_spell) || !loh_spell.determine_if_this_hurts_instead(attacker, source))
			return NONE
	if(!bite_the_hand(source, attacker, touch_weapon))
		return NONE

	INVOKE_ASYNC(touch_spell, TYPE_PROC_REF(/datum/action/cooldown/spell/touch, do_hand_hit), touch_weapon, attacker, attacker)
	return ITEM_INTERACT_SUCCESS

/// Runs Bite the Hand's guards, visuals, audio, and messaging; returns TRUE if the counter fired.
/datum/martial_art/ordinary_rabbit/proc/bite_the_hand(mob/living/source, mob/living/attacker, obj/item/touch_weapon)
	if(!can_use(source) || source.is_holding_droppable_items() || source.incapacitated(IGNORE_GRAB) || !(source.mobility_flags & MOBILITY_USE))
		return FALSE

	source.do_attack_animation(attacker, ATTACK_EFFECT_BITE)
	var/atom/movable/warp_effect/burst = new(get_turf(attacker))
	burst.transform = matrix().Scale(0.1)
	animate(burst, transform = matrix().Scale(0.85), alpha = 0, time = 0.35 SECONDS, easing = CUBIC_EASING | EASE_OUT)
	QDEL_IN(burst, 0.35 SECONDS)

	attacker.add_filter("rabbit_counter_outline", 2, outline_filter(size = 3, color = "#c4143c"))
	attacker.transition_filter("rabbit_counter_outline", outline_filter(size = 0, color = "#c4143c"), 0.4 SECONDS)
	addtimer(CALLBACK(attacker, TYPE_PROC_REF(/datum, remove_filter), "rabbit_counter_outline"), 0.4 SECONDS, TIMER_UNIQUE)

	attacker.add_filter("rabbit_counter_blur", 2, radial_blur_filter(size = 0.04))
	attacker.transition_filter("rabbit_counter_blur", radial_blur_filter(size = 0), 0.25 SECONDS)
	addtimer(CALLBACK(attacker, TYPE_PROC_REF(/datum, remove_filter), "rabbit_counter_blur"), 0.25 SECONDS, TIMER_UNIQUE)
	shake_camera(attacker, 2, 2)

	playsound(source, 'sound/effects/snap.ogg', vol = 65, vary = TRUE)
	playsound(source, 'sound/items/weapons/bite.ogg', vol = 65, vary = TRUE)
	playsound(source, 'sound/effects/magic/paradoxskip.ogg', vol = 35, vary = TRUE)

	source.visible_message(
		span_danger("[source] snaps at [attacker]'s reaching hand and wrenches [attacker.p_their()] [touch_weapon] straight back into [attacker.p_them()]!"),
		span_userdanger("You bite down on [attacker]'s reach and cram [attacker.p_their()] own [touch_weapon] back into [attacker.p_them()]!"),
		ignored_mobs = list(attacker),
	)
	to_chat(attacker, span_userdanger("[source] snaps at your hand and forces your own [touch_weapon] straight back into you!"), type = MESSAGE_TYPE_COMBAT)

	attacker.changeNext_move(CLICK_CD_MELEE)
	log_combat(source, attacker, "reversed [touch_weapon] back onto (The Ordinary Rabbit)")
	trigger_aftermath(source, attacker)
	return TRUE

/// Lingering post-fight feral tell: crimson outline, dripping flecks, examine warning, and bloody footprints.
/datum/status_effect/ordinary_rabbit_aftermath
	id = "ordinary_rabbit_aftermath"
	duration = 50 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	processing_speed = STATUS_EFFECT_NORMAL_PROCESS
	tick_interval = 1 SECONDS
	alert_type = null
	/// Blood DNA used to stain the hunter's soles during the footprint window.
	var/list/trail_blood_dna
	/// Whether the steady crimson outline has started fading out over the final seconds.
	var/fading_out = FALSE
	/// How long we topping up bloodysoles for bloody footprints.
	COOLDOWN_DECLARE(bloody_trail_cooldown)

/datum/status_effect/ordinary_rabbit_aftermath/on_creation(mob/living/new_owner, list/blood_dna)
	if(length(blood_dna))
		trail_blood_dna = blood_dna
	else
		trail_blood_dna = list("red blood" = get_blood_type(BLOOD_TYPE_MEAT))
	return ..()

/datum/status_effect/ordinary_rabbit_aftermath/on_apply()
	playsound(owner, 'sound/effects/wounds/blood1.ogg', vol = 25, vary = TRUE)
	owner.add_filter("rabbit_aftermath", 2, outline_filter(size = 1, color = "#c4143ca0"))
	COOLDOWN_START(src, bloody_trail_cooldown, 15 SECONDS)
	bloody_soles()
	return TRUE

/datum/status_effect/ordinary_rabbit_aftermath/update_particles()
	particle_effect = new /obj/effect/abstract/particle_holder(owner, /particles/ordinary_rabbit_aftermath)

/datum/status_effect/ordinary_rabbit_aftermath/refresh(effect, list/blood_dna)
	. = ..()
	if(length(blood_dna))
		trail_blood_dna = blood_dna
	COOLDOWN_START(src, bloody_trail_cooldown, 15 SECONDS)
	if(fading_out)
		fading_out = FALSE
		owner.add_filter("rabbit_aftermath", 2, outline_filter(size = 1, color = "#c4143ca0"))
	bloody_soles()

/datum/status_effect/ordinary_rabbit_aftermath/tick(seconds_between_ticks)
	if(!COOLDOWN_FINISHED(src, bloody_trail_cooldown))
		bloody_soles()
	if(!fading_out && (duration - world.time) <= 5 SECONDS)
		fading_out = TRUE
		owner.transition_filter("rabbit_aftermath", outline_filter(size = 1, color = "#c4143c00"), 5 SECONDS)

/datum/status_effect/ordinary_rabbit_aftermath/on_remove()
	owner.remove_filter("rabbit_aftermath")

/datum/status_effect/ordinary_rabbit_aftermath/get_examine_text()
	return span_warning("[owner.p_Their()] hands are slick with blood and twitching violently, posture coiled like a cornered beast.")

/// Stains whichever footwear or bare feet currently drive /datum/component/bloodysoles.
/datum/status_effect/ordinary_rabbit_aftermath/proc/bloody_soles()
	if(!ishuman(owner))
		return
	var/mob/living/carbon/human/human_owner = owner
	var/obj/item/clothing/exposed_footwear
	if(human_owner.wear_suit && (human_owner.wear_suit.flags_inv & HIDESHOES) && human_owner.wear_suit.GetComponent(/datum/component/bloodysoles))
		exposed_footwear = human_owner.wear_suit
	else if(human_owner.shoes?.GetComponent(/datum/component/bloodysoles))
		exposed_footwear = human_owner.shoes
	else if(!human_owner.shoes && human_owner.w_uniform?.GetComponent(/datum/component/bloodysoles))
		exposed_footwear = human_owner.w_uniform

	if(exposed_footwear)
		exposed_footwear.add_blood_DNA(trail_blood_dna)
		var/datum/component/bloodysoles/soles = exposed_footwear.GetComponent(/datum/component/bloodysoles)
		soles?.change_blood_amount(BLOOD_ITEM_MAX)
		return

	var/datum/component/bloodysoles/feet/feet_soles = human_owner.AddComponent(/datum/component/bloodysoles/feet, trail_blood_dna)
	feet_soles?.change_blood_amount(BLOOD_ITEM_MAX)

/// Returns TRUE if this mob is holding anything that doesn't have nodrop (anti-drop implants don't count tho)
/mob/proc/is_holding_droppable_items()
	. = FALSE
	for(var/obj/item/thing as anything in get_held_items())
		if(!HAS_TRAIT_NOT_FROM(thing, TRAIT_NODROP, IMPLANT_TRAIT))
			return TRUE

/// Slow crimson flecks dripping off a hunter during post-fight aftermath.
/particles/ordinary_rabbit_aftermath
	icon = 'icons/effects/particle.dmi'
	icon_state = list("drop" = 2, "dot" = 1)
	width = 32
	height = 32
	count = 15
	spawning = 0.6
	lifespan = 0.8 SECONDS
	fade = 0.3 SECONDS
	color = "#c4143c"
	gravity = list(0, -0.35)
	position = generator(GEN_BOX, list(-8, -4, 0), list(8, 10, 0))
	scale = generator(GEN_NUM, 0.35, 0.65)

GAME_VERB_PROC_DESC(/mob/living, ordinary_rabbit_help, "Recall Techniques", "Review the moves and rules of The Ordinary Rabbit.", "The Ordinary Rabbit")
	var/datum/martial_art/ordinary_rabbit/style = locate() in martial_arts
	var/upgrade_text = style?.upgrade_level ? " (+[style.upgrade_level])" : ""
	to_chat(src, "<b><i>The Ordinary Rabbit[upgrade_text]</i></b>\n\
		[span_notice("Feral Strikes (Left-Click, Combat Mode)")]: Heavy blunt unarmed blows that smash tables, pierce armor (doubled against monsters), and ignore monster brute-resistance modifiers.\n\
		[span_notice("Hind-Leg Kick (Right-Click)")]: Short-cooldown 3-tile knockback kick. Slams targets into walls for extra damage without stunlocking.\n\
		[span_notice("Active Guard (Throw Mode)")]: While empty-handed and not attacking, blocks 50% of incoming melee attacks (no projectiles, no attacker stun). Attacking puts guard on a brief lockout.\n\
		[span_notice("Bite the Hand (Passive)")]: Automatically turns hostile touch spells (such as Mansus Grasp) straight back onto their caster while both hands are empty.\n\
		[span_notice("Throat Lunge (Action)")]: 4-tile click-to-aim lunge that smashes tables and normal windows (stopping at reinforced glass) for a heavy head strike; briefly knocks down and silences monsters.\n\
		[span_warning("Rules")]: All moves require both hands to be completely empty. Throwing hands leaves a lingering crimson aftermath, bloodied hands, and bloody footprints. Offer a rabbit eye directly to an empty Weapon Forge in Wonderland to upgrade up.")
