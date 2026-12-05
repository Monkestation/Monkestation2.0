/// Used by vassals
/datum/action/cooldown/vampire/recuperate
	name = "Sanguine Recuperation"
	desc = "Burn your master's blood and your own stamina to mend wounds over time."
	button_icon_state = "power_recup"
	power_explanation = "Toggle to slowly mend brute damage, toxins, and bleeding at the cost of stamina and your master's blood.\n\
		Species with blood also heal burn damage.\n\
		You jitter while it is active, and becoming incapacitated ends it."
	vampire_power_flags = BP_AM_TOGGLE
	vampire_check_flags = BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	special_flags = NONE
	constant_vitaecost = 1.5
	cooldown_time = 10 SECONDS

/datum/action/cooldown/vampire/recuperate/can_use()
	. = ..()
	if(!.)
		return FALSE

	if(owner.stat >= DEAD || owner.incapacitated(IGNORE_RESTRAINTS))
		owner.balloon_alert(owner, "incapacitated!")
		return FALSE

/datum/action/cooldown/vampire/recuperate/activate_power()
	. = ..()
	to_chat(owner, span_notice("Your muscles clench as your master's vitae courses through you, knitting your wounds."))
	owner.balloon_alert(owner, "recuperation active!")

/datum/action/cooldown/vampire/recuperate/use_power()
	. = ..()
	if(!. || !currently_active)
		return

	var/mob/living/carbon/carbon_owner = owner
	if(!istype(carbon_owner))
		return

	var/needs_update = FALSE
	carbon_owner.set_jitter_if_lower(10 SECONDS)
	carbon_owner.stamina?.adjust_to(-constant_vitaecost * 1.1, 5) // can't stamcrit you. barely.
	needs_update += carbon_owner.adjustBruteLoss(-2.5, updating_health = FALSE)
	needs_update += carbon_owner.adjustToxLoss(-2, updating_health = FALSE, forced = TRUE)
	if(!HAS_TRAIT(carbon_owner, TRAIT_NOBLOOD))
		needs_update += carbon_owner.adjustFireLoss(-1.5, updating_health = FALSE)

	// Stop Bleeding
	var/datum/wound/bloodiest_wound
	for(var/datum/wound/iter_wound as anything in carbon_owner.all_wounds)
		if(iter_wound.blood_flow && (!bloodiest_wound || (iter_wound.blood_flow > bloodiest_wound.blood_flow)))
			bloodiest_wound = iter_wound

	bloodiest_wound?.adjust_blood_flow(-0.25)

	for(var/obj/item/bodypart/bodypart as anything in carbon_owner.bodyparts)
		if(bodypart.generic_bleedstacks)
			bodypart.adjustBleedStacks(-1, 0)

	if(needs_update)
		carbon_owner.updatehealth()

/datum/action/cooldown/vampire/recuperate/continue_active()
	if(QDELETED(owner) || owner.stat == DEAD)
		return FALSE
	if(owner.incapacitated(IGNORE_RESTRAINTS))
		owner.balloon_alert(owner, "incapacitated!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/recuperate/deactivate_power()
	if(!QDELETED(owner))
		owner.balloon_alert(owner, "recuperation ended!")
	return ..()
