#define BRAWN_OUTLINE "brawn_outline"
#define BRAWN_BURST_PUNCHES 3

/datum/action/cooldown/vampire/brawn
	name = "Brawn"
	desc = "Flood your arms with blood. Your next few punches hit like a freight train."
	button_icon_state = "power_strength"
	power_explanation = "Your strength is always with you: you carry bodies faster, and dragging someone lying down doesn't slow you.\n\
		Activate to empower your next 3 punches for 6 seconds. Each one deals extra damage and shoves the target away.\n\
		Punching a cyborg overloads it, which ends the burst.\n\
		At level 2, you carry bodies even faster, and people in your grip have a harder time escaping it.\n\
		At level 3, activating while restrained, grabbed, or stuck in a locker breaks you free instead. Empowered punches bash open welded or locked lockers (ending the burst), and pushes go farther. You can also pry airlocks open with your bare hands (right-click with an empty hand).\n\
		At level 4, you can break even silver handcuffs.\n\
		Higher levels increase the extra damage."
	vampire_power_flags = BP_AM_TOGGLE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 40
	cooldown_time = 12 SECONDS
	level_current = 1
	/// Multiplies the extra damage of each empowered punch.
	var/damage_coefficient = 1
	/// Empowered punches left in the current burst.
	var/punches_left = 0
	/// Ends the burst if it goes unused.
	var/burst_timer

/datum/action/cooldown/vampire/brawn/two
	level_current = 2

/datum/action/cooldown/vampire/brawn/three
	level_current = 3

/datum/action/cooldown/vampire/brawn/four
	level_current = 4
	vampire_check_flags = parent_type::vampire_check_flags | BP_ALLOW_WHILE_SILVER_CUFFED

/datum/action/cooldown/vampire/brawn/five
	level_current = 5
	vampire_check_flags = parent_type::vampire_check_flags | BP_ALLOW_WHILE_SILVER_CUFFED

/datum/action/cooldown/vampire/brawn/Grant(mob/user)
	. = ..()
	var/mob/living/living_owner = owner
	ADD_TRAIT(living_owner, TRAIT_QUICK_CARRY, REF(src))
	if(level_current >= 2)
		living_owner.add_traits(list(TRAIT_QUICKER_CARRY, TRAIT_VAMPIRE_GRIP), REF(src))
	living_owner.slowed_by_drag = FALSE
	living_owner.update_pull_movespeed()
	RegisterSignal(living_owner, COMSIG_HUMAN_MELEE_UNARMED_ATTACK, PROC_REF(on_unarmed_attack))
	RegisterSignal(living_owner, COMSIG_HUMAN_PUNCHED, PROC_REF(on_punch))

/datum/action/cooldown/vampire/brawn/Remove(mob/removed_from)
	var/mob/living/old_body = removed_from
	if(old_body)
		old_body.remove_traits(list(TRAIT_QUICK_CARRY, TRAIT_QUICKER_CARRY, TRAIT_VAMPIRE_GRIP), REF(src))
		old_body.slowed_by_drag = initial(old_body.slowed_by_drag)
		old_body.update_pull_movespeed()
		UnregisterSignal(old_body, list(COMSIG_HUMAN_MELEE_UNARMED_ATTACK, COMSIG_HUMAN_PUNCHED))
	return ..()

/datum/action/cooldown/vampire/brawn/can_use()
	. = ..()
	if(!.)
		return FALSE
	if(vampiredatum_power && level_current >= 3)
		return TRUE
	// you'd pay for a burst you can't throw a single punch with
	if(HAS_TRAIT(owner, TRAIT_RESTRAINED) || istype(owner.loc, /obj/structure/closet))
		owner.balloon_alert(owner, istype(owner.loc, /obj/structure/closet) ? "trapped inside!" : "restrained!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/brawn/activate_power()
	. = ..()
	// vassals never break free, or a free Brawn would make them uncuffable
	if(vampiredatum_power && level_current >= 3 && (break_restraints() || escape_puller()))
		deactivate_power()
		return
	punches_left = BRAWN_BURST_PUNCHES
	owner.add_filter(BRAWN_OUTLINE, 2, outline_filter(size = 1, color = "#9c0000"))
	owner.visible_message(
		span_warning("The veins in [owner]'s arms bulge, dark with blood."),
		span_notice("Blood floods your arms. Hit something."),
	)
	burst_timer = addtimer(CALLBACK(src, PROC_REF(deactivate_power)), 6 SECONDS, TIMER_STOPPABLE)

/datum/action/cooldown/vampire/brawn/deactivate_power()
	if(!currently_active)
		return
	punches_left = 0
	owner.remove_filter(BRAWN_OUTLINE)
	if(burst_timer)
		deltimer(burst_timer)
		burst_timer = null
	return ..()

// Look at 'biodegrade.dm' for reference
/datum/action/cooldown/vampire/brawn/proc/break_restraints()
	if(!ishuman(owner))
		return FALSE

	var/mob/living/carbon/human/human_owner = owner

	var/used = FALSE

	// Lockers
	if(istype(human_owner.loc, /obj/structure/closet))
		var/obj/structure/closet/closet = human_owner.loc
		addtimer(CALLBACK(closet, TYPE_PROC_REF(/obj/structure/closet, bust_open)), 0.1 SECONDS)
		closet.visible_message(span_warning("\The [closet] tears apart as [human_owner] bashes it open from within!"), ignored_mobs = human_owner)
		to_chat(human_owner, span_warning("You bash \the [closet] wide open!"))
		used = TRUE

	// Cuffs
	if(human_owner.handcuffed || human_owner.legcuffed)
		if(human_owner.buckled)
			human_owner.buckled.unbuckle_mob(human_owner)
		human_owner.uncuff()
		human_owner.visible_message(
			span_warning("[human_owner] snaps [human_owner.p_their()] restraints like twine!"),
			span_warning("You snap through your restraints!"),
		)
		used = TRUE

	// Straightjackets
	if(human_owner.wear_suit?.breakouttime)
		var/obj/item/clothing/suit/straightjacket = human_owner.get_item_by_slot(ITEM_SLOT_OCLOTHING)
		var/jacket_name = straightjacket ? straightjacket.name : "restraints"
		if(straightjacket && human_owner.wear_suit == straightjacket)
			qdel(straightjacket)
		human_owner.visible_message(
			span_warning("[human_owner] rips straight through [human_owner.p_their()] [jacket_name]!"),
			span_warning("You tear right through your [jacket_name]!"),
		)
		used = TRUE

	if(used)
		playsound(get_turf(human_owner), 'sound/effects/grillehit.ogg', 80, TRUE, -1)

	return used

/datum/action/cooldown/vampire/brawn/proc/escape_puller()
	if(!owner.pulledby)
		return FALSE

	var/mob/pulled_mob = owner.pulledby
	playsound(get_turf(pulled_mob), 'sound/effects/woodhit.ogg', 75, TRUE, -1)

	var/send_dir = get_dir(owner, pulled_mob)
	owner.newtonian_move(send_dir) // Bounce back in 0 G
	owner.pulledby.stop_pulling()
	pulled_mob.safe_throw_at(get_edge_target_turf(pulled_mob, send_dir), 2, 1, owner, gentle = TRUE)

	log_combat(owner, pulled_mob, "used [src.name] power")
	owner.visible_message(
		span_warning("[owner] tears free of [pulled_mob]'s grasp!"),
		span_warning("You shrug off [pulled_mob]'s grasp!")
	)

	return TRUE

/// Who's actually feeding this burst: our own level, or for a vassal, whatever the master's clan lends.
/datum/action/cooldown/vampire/brawn/proc/burst_level()
	if(vampiredatum_power)
		return level_current
	return vassaldatum_power?.master?.my_clan?.vassal_brawn_level() || 1

/datum/action/cooldown/vampire/brawn/proc/bonus_damage_type(mob/living/target)
	return BRUTE

/datum/action/cooldown/vampire/brawn/proc/on_punch(mob/living/carbon/human/source, mob/living/carbon/human/target, damage, attack_type, atk_effect, obj/item/bodypart/affecting, final_armor_block, limb_sharpness)
	SIGNAL_HANDLER
	if(!currently_active)
		return
	empowered_hit(target, affecting, final_armor_block)

/// Extra damage and a shove on top of a punch that landed.
/datum/action/cooldown/vampire/brawn/proc/empowered_hit(mob/living/target, obj/item/bodypart/affecting, armor_block)
	target.apply_damage((2 + 2 * burst_level()) * damage_coefficient, bonus_damage_type(target), affecting, armor_block)
	playsound(target, 'sound/items/weapons/punch4.ogg', 60, TRUE, -1)
	// gentle, or a shove into a wall paralyzes for 2 seconds
	var/push_dir = get_dir(owner, target)
	target.safe_throw_at(get_edge_target_turf(target, push_dir), level_current >= 3 ? 2 : 1, 1, owner, gentle = TRUE)
	log_combat(owner, target, "landed an empowered punch on", addition = "([name])")
	punches_left--
	if(iscyborg(target))
		target.emp_act(EMP_HEAVY)
		punches_left = 0
	if(punches_left <= 0)
		deactivate_power()

/datum/action/cooldown/vampire/brawn/proc/on_unarmed_attack(mob/living/carbon/human/source, atom/target, proximity, list/params)
	SIGNAL_HANDLER
	if(!proximity)
		return NONE
	if(istype(target, /obj/machinery/door/airlock) && (source.istate & ISTATE_SECONDARY))
		return try_pry(target)
	if(!currently_active)
		return NONE
	return empowered_unarmed_attack(target)

/// What an empowered fist does to things that aren't humans. Humans go through on_punch instead, since that one knows if the punch missed.
/datum/action/cooldown/vampire/brawn/proc/empowered_unarmed_attack(atom/target)
	if(istype(target, /obj/structure/closet))
		return try_bash_closet(target)
	if(!isliving(target) || ishuman(target) || !(owner.istate & ISTATE_HARM))
		return NONE
	var/mob/living/living_target = target
	empowered_hit(living_target, null, living_target.run_armor_check(attack_flag = MELEE, silent = TRUE))
	return NONE

/datum/action/cooldown/vampire/brawn/proc/try_pry(obj/machinery/door/airlock/airlock)
	if(!vampiredatum_power || level_current < 3 || !airlock.density)
		return NONE
	if(DOING_INTERACTION_WITH_TARGET(owner, airlock))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	INVOKE_ASYNC(airlock, TYPE_PROC_REF(/obj/machinery/door/airlock, try_to_crowbar), null, owner, TRUE)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/action/cooldown/vampire/brawn/proc/try_bash_closet(obj/structure/closet/closet)
	if(!vampiredatum_power || level_current < 3 || !(closet.welded || closet.locked))
		return NONE
	if(DOING_INTERACTION_WITH_TARGET(owner, closet))
		return COMPONENT_CANCEL_ATTACK_CHAIN
	INVOKE_ASYNC(src, PROC_REF(bash_closet), closet)
	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/action/cooldown/vampire/brawn/proc/bash_closet(obj/structure/closet/closet)
	playsound(get_turf(owner), 'sound/machines/airlock/airlock_alien_prying.ogg', 40, TRUE, -1)
	owner.balloon_alert(owner, "bashing it open...")
	if(!do_after(owner, 2.5 SECONDS, closet) || QDELETED(closet))
		owner.balloon_alert(owner, "interrupted!")
		return
	if(!currently_active)
		owner.balloon_alert(owner, "your strength fades!")
		return
	closet.visible_message(span_danger("\The [closet] bursts open as [owner] bashes it!"))
	closet.bust_open()
	playsound(get_turf(owner), 'sound/effects/grillehit.ogg', 80, TRUE, -1)
	deactivate_power()

#undef BRAWN_OUTLINE
#undef BRAWN_BURST_PUNCHES
