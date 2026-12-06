/obj/item/stake
	name = "wooden stake"
	desc = "A simple wooden stake carved to a sharp point."
	icon = 'icons/obj/antags/vampire/stakes.dmi'
	icon_state = "wood"
	icon_angle = -45
	inhand_icon_state = "wood"
	lefthand_file = 'icons/mob/inhands/antag/vampire_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/antag/vampire_righthand.dmi'
	slot_flags = ITEM_SLOT_POCKETS
	hitsound = 'sound/items/weapons/bladeslice.ogg'
	attack_verb_continuous = list("stakes", "stabs", "tears into")
	attack_verb_simple = list("stake", "stab", "tear into")
	sharpness = SHARP_POINTY
	force = 6
	throwforce = 10
	max_integrity = 30
	embed_type = /datum/embedding/stake

	///Time it takes to embed the stake into someone's chest.
	var/staketime = 4 SECONDS

/datum/embedding/stake
	embed_chance = 100
	fall_chance = 0
	rip_time = 2.5 SECONDS // this is actually 5 seconds because it gets multiplied by the w_class

/obj/item/stake/attack(mob/living/target, mob/living/user, params)
	. = ..()
	if(.)
		return

	if(DOING_INTERACTION_WITH_TARGET(user, target))
		return
	// Cannot target yourself, must be in combat mode and targeting the chest
	if(target == user)
		return
	if(!(user.istate & ISTATE_HARM))
		return
	if(check_zone(user.zone_selected) != BODY_ZONE_CHEST)
		return

	if(HAS_TRAIT(target, TRAIT_BEINGSTAKED))
		to_chat(user, span_notice("[target] is already having a stake driven into [target.p_their()] chest!"))
		return

	// lol, cry about it
	if(HAS_TRAIT(target, TRAIT_PIERCEIMMUNE))
		to_chat(user, span_warning("[target]'s chest is too tough! \The [src] won't go in!"))
		return

	// Cannot have something in your chest
	var/obj/item/bodypart/chest = target.get_bodypart(BODY_ZONE_CHEST)
	if(!chest)
		return
	for(var/obj/item/embedded_object in chest.embedded_objects)
		to_chat(user, span_warning("[target]'s chest already has \a [embedded_object] embedded in it!"))
		return

	playsound(target, 'sound/effects/magic/demon_consume.ogg', vol = 50, vary = TRUE)
	to_chat(target, span_userdanger("[user] is driving a stake into your chest!"))
	to_chat(user, span_notice("You put your weight behind \the [src], driving it toward [target]'s chest..."))

	ADD_TRAIT(target, TRAIT_BEINGSTAKED, TRAIT_VAMPIRE)
	if(!do_after(user, staketime, target))
		REMOVE_TRAIT(target, TRAIT_BEINGSTAKED, TRAIT_VAMPIRE)
		return

	REMOVE_TRAIT(target, TRAIT_BEINGSTAKED, TRAIT_VAMPIRE)

	// Actually embed the stake and apply damage
	if(!force_embed(target, target.get_bodypart(BODY_ZONE_CHEST)))
		return

	target.apply_damage(force * 2, BRUTE, BODY_ZONE_CHEST)

	playsound(target, 'sound/effects/splat.ogg', vol = 40, vary = TRUE)
	user.visible_message(
		span_danger("[user] drives \the [src] into [target]'s chest!"),
		span_danger("You drive \the [src] into [target]'s chest!"),
	)

	var/datum/antagonist/vampire/vampire_datum = IS_VAMPIRE(target)
	if(vampire_datum)
		if(HAS_TRAIT(target, TRAIT_TORPOR) || target.stat >= UNCONSCIOUS)
			vampire_datum.final_death()
		else
			to_chat(target, span_userdanger("You have been staked! Your powers are useless while it's in your chest!"))
			target.balloon_alert(target, "you have been staked!")

/obj/item/stake/examine(mob/user)
	. = ..()
	. += span_notice("Target the chest in combat mode and strike to drive \the [src] home.")
	. += span_notice("An embedded stake locks a vampire out of their powers and brings Final Death if driven into an unconscious, dead, or torpored one. A conscious victim can still wrench it free unless restrained.")

///Can this target be staked? If someone stands up before this is complete, it fails. Best used on someone stationary.
/obj/item/stake/proc/can_be_staked(mob/living/carbon/target)
	if(!istype(target))
		return FALSE
	if(!(target.mobility_flags & MOBILITY_MOVE))
		return TRUE
	return FALSE

/// Created by welding and acid-treating a simple stake.
/obj/item/stake/hardened
	name = "hardened stake"
	desc = "A wooden stake carved to a sharp point and hardened by fire."
	icon_state = "hardened"
	force = 8
	throwforce = 12
	armour_penetration = 10
	staketime = 3 SECONDS

/obj/item/stake/hardened/silver
	name = "silver stake"
	desc = "A gleaming stake of solid silver, honed to a wicked point. For when someone insists on trying to ice-skate uphill."
	icon_state = "silver"
	inhand_icon_state = "silver"
	siemens_coefficient = 1
	force = 9
	armour_penetration = 25
	staketime = 2 SECONDS

/obj/item/stack/sheet/mineral/wood/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!tool.get_sharpness())
		return NONE
	user.visible_message(
		span_notice("[user] begins whittling \the [src] into a sharp point."),
		span_notice("You begin whittling \the [src] into a sharp point."),
		span_hear("You hear wood carving."),
	)
	// 5 Second Timer
	if(!do_after(user, 5 SECONDS, src))
		return ITEM_INTERACT_BLOCKING
	// Make Stake
	var/obj/item/stake/new_item = new(user.drop_location())
	user.visible_message(
		span_notice("[user] finishes carving a stake out of \the [src]."),
		span_notice("You finish carving a stake out of \the [src]."),
	)
	// Prepare to Put in Hands (if holding wood)
	var/obj/item/stack/sheet/mineral/wood/wood_stack = src
	var/replace = (user.get_inactive_held_item() == wood_stack)
	// Use Wood
	wood_stack.use(1)
	// If stack depleted, put item in that hand (if it had one)
	if(!wood_stack && replace)
		user.put_in_hands(new_item)
	return ITEM_INTERACT_SUCCESS
