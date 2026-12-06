/**
 * A Brujah exclusive version of Brawn. Same burst, but an empowered harm-intent punch also breaks structures.
 * Breaking one charges its own price and ends the burst.
**/

/datum/action/cooldown/vampire/brawn/brash
	name = "Brash"
	desc = "Flood your arms with blood. Your next few punches hit like a freight train, and walls are just suggestions."
	button_icon_state = "power_strength_brujah"
	power_explanation = "A Brujah's brutal evolution of Brawn.\n\
		Your strength is always with you: you carry bodies faster, and dragging someone lying down doesn't slow you.\n\
		Activate to empower your next 3 punches for 6 seconds. Each one deals extra damage and shoves the target away. Punching a cyborg overloads it, which ends the burst.\n\
		For 6 seconds, even after the punches run out, you take 20% less brute and 10% less burn damage, and being hurt doesn't slow you down. Landing any punch, even with Brash off, gives you this for 6 seconds.\n\
		While empowered, a harm-intent punch shatters tables, grilles, girders, and windoors. Breaking structures costs extra blood, ends the burst, and can lengthen your cooldown.\n\
		At level 2, you carry bodies even faster, people in your grip struggle to escape, and you can smash unbolted airlocks.\n\
		At level 3, activating breaks you free of restraints, grabs, and lockers. Empowered punches shove farther, bash open welded or locked lockers, smash bolted airlocks, and burn other Kindred instead of bruising them. Right-click an airlock with an empty hand to pry it open.\n\
		At level 4, you can tear through normal walls and windows, and break silver handcuffs.\n\
		At level 5, you can tear through reinforced walls and windows.\n\
		Brash still works in a frenzy, and costs nothing until you have fed back up to 250 vitae.\n\
		Higher levels increase the extra damage."
	damage_coefficient = 1.3
	/// Cooldown the structure we just broke asks for. The burst's own cooldown wins if it's longer.
	var/structure_cooldown = 0

/datum/action/cooldown/vampire/brawn/brash/two
	level_current = 2

/datum/action/cooldown/vampire/brawn/brash/three
	level_current = 3

/datum/action/cooldown/vampire/brawn/brash/four
	level_current = 4
	vampire_check_flags = parent_type::vampire_check_flags | BP_ALLOW_WHILE_SILVER_CUFFED

/datum/action/cooldown/vampire/brawn/brash/five
	level_current = 5
	vampire_check_flags = parent_type::vampire_check_flags | BP_ALLOW_WHILE_SILVER_CUFFED

/datum/action/cooldown/vampire/brawn/brash/activate_power()
	. = ..()
	if(!currently_active)
		return
	var/mob/living/living_owner = owner
	living_owner.apply_status_effect(/datum/status_effect/brash_fury)

/datum/action/cooldown/vampire/brawn/brash/deactivate_power()
	if(!currently_active)
		return
	. = ..()
	if(structure_cooldown > cooldown_time)
		StartCooldown(structure_cooldown)
	structure_cooldown = 0

/datum/action/cooldown/vampire/brawn/brash/on_punch(mob/living/carbon/human/source, mob/living/carbon/human/target, damage, attack_type, atk_effect, obj/item/bodypart/affecting, final_armor_block, limb_sharpness)
	source.apply_status_effect(/datum/status_effect/brash_fury)
	return ..()

/datum/action/cooldown/vampire/brawn/brash/on_unarmed_attack(mob/living/carbon/human/source, atom/target, proximity, list/params)
	if(proximity && (source.istate & ISTATE_HARM) && isliving(target) && !ishuman(target))
		source.apply_status_effect(/datum/status_effect/brash_fury)
	return ..()

/datum/action/cooldown/vampire/brawn/brash/bonus_damage_type(mob/living/target)
	if(level_current >= 3 && IS_VAMPIRE(target))
		return BURN
	return ..()

/datum/action/cooldown/vampire/brawn/brash/empowered_unarmed_attack(atom/target)
	. = ..()
	if(. || !(owner.istate & ISTATE_HARM))
		return
	if(target.resistance_flags & INDESTRUCTIBLE)
		return
	if(istype(target, /obj/machinery/door/airlock))
		return try_smash_airlock(target)
	if(iswallturf(target))
		return try_tear_wall(target)
	if(istype(target, /obj/structure/window))
		return try_smash_window(target)
	if(istype(target, /obj/machinery/door/window))
		return smash(target, 'sound/effects/bang.ogg', 50, 35, 5 SECONDS)
	if(istype(target, /obj/structure/girder))
		return smash(target, 'sound/effects/bang.ogg', 60, 30, 5 SECONDS)
	if(istype(target, /obj/structure/grille))
		return smash(target, 'sound/effects/grillehit.ogg', 50, 10, 0.5 SECONDS)
	if(istype(target, /obj/structure/table))
		return smash(target, 'sound/effects/bang.ogg', 35, 25, 5 SECONDS)

/// Breaks an object in one punch.
/datum/action/cooldown/vampire/brawn/brash/proc/smash(obj/target_obj, sound, vol, cost, cooldown)
	if(!can_pay_cost(cost))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	owner.do_attack_animation(target_obj, ATTACK_EFFECT_SMASH)
	playsound(target_obj, sound, vol, TRUE)
	target_obj.deconstruct(FALSE)
	finish_smash(cost, cooldown)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/action/cooldown/vampire/brawn/brash/proc/finish_smash(cost, cooldown)
	pay_cost(cost)
	structure_cooldown = cooldown
	deactivate_power()

/datum/action/cooldown/vampire/brawn/brash/proc/try_smash_window(obj/structure/window/window)
	var/reinforced = istype(window, /obj/structure/window/reinforced)
	if(reinforced && level_current < 5)
		window.balloon_alert(owner, "level 5 required!")
		return COMPONENT_CANCEL_ATTACK_CHAIN
	if(level_current < 4)
		window.balloon_alert(owner, "level 4 required!")
		return COMPONENT_CANCEL_ATTACK_CHAIN
	if(reinforced || istype(window, /obj/structure/window/plasma))
		return smash(window, 'sound/effects/bang.ogg', 30, 75, 15 SECONDS)
	return smash(window, 'sound/effects/bang.ogg', 20, 50, 10 SECONDS)

/datum/action/cooldown/vampire/brawn/brash/proc/try_smash_airlock(obj/machinery/door/airlock/airlock)
	if(!airlock.density)
		return NONE
	if(level_current < 2)
		airlock.balloon_alert(owner, "level 2 required!")
		return COMPONENT_CANCEL_ATTACK_CHAIN
	if(airlock.locked && level_current < 3)
		airlock.balloon_alert(owner, "bolted, level 3 required!")
		return COMPONENT_CANCEL_ATTACK_CHAIN
	var/cost = airlock.locked ? 100 : 75
	if(!can_pay_cost(cost) || DOING_INTERACTION_WITH_TARGET(owner, airlock))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	INVOKE_ASYNC(src, PROC_REF(smash_airlock), airlock)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/action/cooldown/vampire/brawn/brash/proc/smash_airlock(obj/machinery/door/airlock/airlock)
	var/mob/living/living_owner = owner
	playsound(get_turf(living_owner), 'sound/machines/airlock/airlock_alien_prying.ogg', 40, TRUE, -1)
	living_owner.balloon_alert(living_owner, "tearing it open...")
	if(!do_after(living_owner, 2.5 SECONDS, airlock) || QDELETED(airlock))
		living_owner.balloon_alert(living_owner, "interrupted!")
		return
	if(!currently_active)
		living_owner.balloon_alert(living_owner, "your strength fades!")
		return
	// the bolts could've dropped while we were winding up
	var/bolted = airlock.locked
	if(bolted && level_current < 3)
		airlock.balloon_alert(living_owner, "bolted, level 3 required!")
		return
	var/cost = bolted ? 100 : 75
	if(!can_pay_cost(cost))
		return
	airlock.visible_message(span_danger("\The [airlock] bursts open as [living_owner] smashes through it!"))
	living_owner.Stun(1 SECONDS)
	living_owner.do_attack_animation(airlock, ATTACK_EFFECT_SMASH)
	playsound(get_turf(airlock), 'sound/effects/bang.ogg', 30, TRUE, -1)
	if(bolted)
		airlock.unbolt()
	airlock.open(BYPASS_DOOR_CHECKS)
	finish_smash(cost, bolted ? 10 SECONDS : 6 SECONDS)

/datum/action/cooldown/vampire/brawn/brash/proc/try_tear_wall(turf/closed/wall/wall)
	if(isindestructiblewall(wall))
		wall.balloon_alert(owner, "this wall is indestructible!")
		return COMPONENT_CANCEL_ATTACK_CHAIN
	var/reinforced = istype(wall, /turf/closed/wall/r_wall)
	if(reinforced && level_current < 5)
		wall.balloon_alert(owner, "level 5 required!")
		return COMPONENT_CANCEL_ATTACK_CHAIN
	if(level_current < 4)
		wall.balloon_alert(owner, "level 4 required!")
		return COMPONENT_CANCEL_ATTACK_CHAIN
	if(!can_pay_cost(reinforced ? 100 : 85) || DOING_INTERACTION(owner, "vampire interaction"))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	INVOKE_ASYNC(src, PROC_REF(rip_and_tear), wall, reinforced)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/// Copied over from '/datum/element/wall_tearer/proc/rip_and_tear' with appropriate adjustment.
/datum/action/cooldown/vampire/brawn/brash/proc/rip_and_tear(turf/closed/wall/wall, reinforced)
	owner.visible_message(span_warning("[owner] viciously tears into \the [wall]!"))
	playsound(owner, 'sound/machines/airlock/airlock_alien_prying.ogg', vol = 50, vary = TRUE, frequency = 2)
	wall.balloon_alert(owner, "tearing...")
	if(!do_after(owner, reinforced ? 3.75 SECONDS : 0.75 SECONDS, target = wall, interaction_key = "vampire interaction") || !iswallturf(wall))
		owner.balloon_alert(owner, "interrupted!")
		return
	if(!currently_active)
		owner.balloon_alert(owner, "your strength fades!")
		return
	var/cost = reinforced ? 100 : 85
	if(!can_pay_cost(cost))
		return
	playsound(owner, 'sound/effects/meteorimpact.ogg', 100, TRUE)
	owner.do_attack_animation(wall)
	wall.dismantle_wall(1)
	finish_smash(cost, reinforced ? 20 SECONDS : 15 SECONDS)

/// The tanky half of Brash. Runs its full length even after the punches are spent.
/datum/status_effect/brash_fury
	id = "brash_fury"
	status_type = STATUS_EFFECT_REFRESH
	duration = 6 SECONDS
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = null

/datum/status_effect/brash_fury/on_apply()
	RegisterSignal(owner, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS, PROC_REF(on_damage_modifiers))
	owner.add_movespeed_mod_immunities(id, /datum/movespeed_modifier/damage_slowdown)
	return TRUE

/datum/status_effect/brash_fury/on_remove()
	UnregisterSignal(owner, COMSIG_MOB_APPLY_DAMAGE_MODIFIERS)
	owner.remove_movespeed_mod_immunities(id, /datum/movespeed_modifier/damage_slowdown)

/datum/status_effect/brash_fury/proc/on_damage_modifiers(mob/living/source, list/damage_mods, damage_amount, damagetype, def_zone, sharpness, attack_direction, obj/item/attacking_item)
	SIGNAL_HANDLER
	switch(damagetype)
		if(BRUTE)
			damage_mods += 0.8
		if(BURN)
			damage_mods += 0.9

/datum/status_effect/brash_fury/get_examine_text()
	return span_warning("[owner.p_Their()] veins are black and swollen with blood, and [owner.p_they()] [owner.p_are()] shrugging off blows.")
