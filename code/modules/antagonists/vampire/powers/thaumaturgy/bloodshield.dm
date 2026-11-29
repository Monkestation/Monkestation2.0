/datum/action/cooldown/vampire/bloodshield
	name = "Thaumaturgy: Blood Shield"
	desc = "Coagulate a shield of living blood in your off-hand to turn away incoming blows."
	button_icon_state = "power_bloodshield"
	active_background_icon_state = "tremere_power_gold_on"
	base_background_icon_state = "tremere_power_gold_off"
	power_explanation = "Toggle to conjure a Blood Shield in your empty off-hand.\n\
		It blocks about half of incoming attacks, draining 15 blood each time it absorbs a damaging hit.\n\
		Less reliable against lasers and energy weapons, halved against hunter trick weapons, and useless against bloodsilver bullets."

	vampire_power_flags = BP_AM_TOGGLE | BP_AM_STATIC_COOLDOWN
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS

	vitaecost = 50
	cooldown_time = 10 SECONDS
	constant_vitaecost = 6

	/// Blood shield given while this Power is active.
	var/datum/weakref/blood_shield

/datum/action/cooldown/vampire/bloodshield/activate_power()
	. = ..()
	var/obj/item/shield/vampire/new_shield = new
	if(!owner.put_in_inactive_hand(new_shield))
		qdel(new_shield)
		owner.balloon_alert(owner, "off-hand is full!")
		deactivate_power()
		return FALSE
	blood_shield = WEAKREF(new_shield)
	owner.visible_message(
		span_warning("[owner]'s wrist splits open as thick crimson blood hardens into a shield!"),
		span_notice("Your blood pours out and hardens into a shield in your off-hand."),
		span_hear("You hear a wet, viscous hiss."),
	)

/datum/action/cooldown/vampire/bloodshield/deactivate_power()
	. = ..()
	if(blood_shield)
		QDEL_NULL(blood_shield)

/**
 *	# Blood Shield
 *	Copied mostly from '/obj/item/shield/changeling'
 */
/obj/item/shield/vampire
	name = "blood shield"
	desc = "A buckler of hardened, pulsing vitae. Every blow it turns away drinks from your veins."
	item_flags = ABSTRACT | DROPDEL
	icon = 'icons/obj/antags/vampire/vamp_obj.dmi'
	icon_state = "blood_shield"
	lefthand_file = 'icons/mob/inhands/antag/vampire_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/antag/vampire_righthand.dmi'
	block_chance = 50

/obj/item/shield/vampire/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, INNATE_TRAIT)

/obj/item/shield/vampire/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	if(attack_type == PROJECTILE_ATTACK)
		// energy and laser beams have less block chance
		if(istype(hitby, /obj/projectile/energy) || istype(hitby, /obj/projectile/beam/laser))
			final_block_chance -= 25
		// bloodsilver bullets cannot be blocked at all (and will immediately kill the shield due to their effect)
		else if(istype(hitby, /obj/projectile/bullet/bloodsilver))
			final_block_chance = 0
	// monster hunter trick weapons will halve the block chance
	else if(istype(hitby, /obj/item/melee/trick_weapon))
		final_block_chance -= 50
	. = ..()
	if(!.)
		return
	var/stamina_damage = 0
	if(isprojectile(hitby))
		var/obj/projectile/projectile = hitby
		stamina_damage = projectile.stamina
	else if(istype(hitby, /obj/item/melee/baton))
		var/obj/item/melee/baton/baton = hitby
		stamina_damage = baton.stamina_damage
	if(damage > 0 || stamina_damage > 0)
		var/datum/antagonist/vampire/vampire = IS_VAMPIRE(owner)
		vampire?.adjust_blood_volume(-15)
