/datum/discipline/fortitude
	name = "Fortitude"
	discipline_explanation = "Fortitude is a Discipline that grants Kindred unearthly toughness."
	icon_state = "fortitude"

	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/fortitude),
		2 = list(/datum/action/cooldown/vampire/fortitude/two),
		3 = list(/datum/action/cooldown/vampire/fortitude/three),
		4 = list(/datum/action/cooldown/vampire/fortitude/four),
	)
	vassal_power = /datum/action/cooldown/vampire/fortitude
	favorite_vassal_power = /datum/action/cooldown/vampire/fortitude/two

/**
 *	FORTITUDE
 *	All levels: Incrementally increasing brute and stamina resistance.
 *	Level 1: Pierce resistance
 * 	Level 2: Push immunity
 * 	Level 3: Dismember resistance
 * 	Level 4: Complete stun immunity
 */

/datum/action/cooldown/vampire/fortitude
	name = "Fortitude"
	desc = "Harden your flesh against grievous wounds, shrugging off blows that would shatter a mortal."
	button_icon_state = "power_fortitude"
	power_explanation = "Toggle to gain heavy brute resistance, moderate stamina resistance, and slight burn resistance, all scaling with level.\n\
		At level 1: immunity to piercing and stakes.\n\
		At level 2: immunity to shoves.\n\
		At level 3: immunity to dismemberment.\n\
		At level 4: complete stun immunity."
	vampire_power_flags = BP_AM_TOGGLE | BP_AM_COSTLESS_UNCONSCIOUS
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED
	vitaecost = 50
	cooldown_time = 5 SECONDS
	constant_vitaecost = 1

	var/resistance = 0.8

	// Flags for what immunities to turn on at which level
	var/pierce = TRUE
	var/push = FALSE
	var/dismember = FALSE
	var/stun = FALSE

	var/calculated_burn_resist // do not touch
	var/calculated_stamina_resist // do not touch

/datum/action/cooldown/vampire/fortitude/two
	vitaecost = 40
	constant_vitaecost = 2
	resistance = 0.6
	pierce = TRUE
	push = TRUE

/datum/action/cooldown/vampire/fortitude/three
	vitaecost = 30
	constant_vitaecost = 3
	resistance = 0.6
	pierce = TRUE
	push = TRUE
	dismember = TRUE

/datum/action/cooldown/vampire/fortitude/four
	vitaecost = 20
	constant_vitaecost = 4
	resistance = 0.6
	pierce = TRUE
	push = TRUE
	dismember = TRUE
	stun = TRUE

/datum/action/cooldown/vampire/fortitude/activate_power()
	. = ..()
	owner.balloon_alert(owner, "fortitude active!")
	to_chat(owner, span_notice("Your flesh hardens like cold iron!"))
	owner.playsound_local(null, 'sound/effects/vampires/fortitude_on.ogg', 100, FALSE, pressure_affected = FALSE)

	calculated_burn_resist = (2 + resistance) / 3
	calculated_stamina_resist = (1 + resistance) / 2

	// Traits & Effects
	if(pierce)
		ADD_TRAIT(owner, TRAIT_PIERCEIMMUNE, REF(src))
	if(dismember)
		ADD_TRAIT(owner, TRAIT_NODISMEMBER, REF(src))
	if(push)
		ADD_TRAIT(owner, TRAIT_PUSHIMMUNE, REF(src))
	if(stun)
		ADD_TRAIT(owner, TRAIT_STUNIMMUNE, REF(src)) // They'll get stun resistance + this, who cares.

	var/mob/living/carbon/human/user = owner
	user.physiology.brute_mod *= resistance
	user.physiology.stamina_mod *= calculated_stamina_resist // Stamina resistance is half as effective because they have it inherently.
	user.physiology.burn_mod *= calculated_burn_resist // they get burn resistance, but way less

/datum/action/cooldown/vampire/fortitude/deactivate_power()
	if(!ishuman(owner))
		return

	var/mob/living/carbon/human/vampire_user = owner
	vampire_user.physiology.brute_mod /= resistance
	vampire_user.physiology.burn_mod /= calculated_burn_resist
	vampire_user.physiology.stamina_mod /= calculated_stamina_resist

	// Remove Traits & Effects
	REMOVE_TRAITS_IN(owner, REF(src))

	owner.balloon_alert(owner, "fortitude ended!")
	to_chat(owner, span_notice("Your hardened flesh softens once more."))
	owner.playsound_local(null, 'sound/effects/vampires/fortitude_off.ogg', 100, FALSE, pressure_affected = FALSE)

	return ..()
