/datum/action/cooldown/vampire
	name = "Vampiric Gift"
	desc = "A vampiric gift."
	background_icon = 'icons/mob/actions/actions_vampire.dmi'
	background_icon_state = "vamp_power_off"
	button_icon = 'icons/mob/actions/actions_vampire.dmi'
	button_icon_state = "power_feed"
	buttontooltipstyle = "cult"
	transparent_when_unavailable = TRUE

	/// Cooldown you'll have to wait between each use, decreases depending on level.
	cooldown_time = 2 SECONDS

	active_background_icon_state = "vamp_power_on"
	base_background_icon_state = "vamp_power_off"

	/// A sort of tutorial text found in the Antagonist tab.
	var/power_explanation = "Use this power to do... something."
	/// The owner's vampire datum
	var/datum/antagonist/vampire/vampiredatum_power
	/// The owner's vassal datum, when a vassal has this power instead
	var/datum/antagonist/vassal/vassaldatum_power
	/// How long the other powers in our shared_cooldown group get locked out when this one goes on cooldown.
	var/shared_cooldown_time = 10 SECONDS

	/// The effects on this Power (Toggled/Single Use/Static Cooldown)
	var/vampire_power_flags = BP_AM_TOGGLE | BP_AM_SINGLEUSE | BP_AM_STATIC_COOLDOWN | BP_AM_COSTLESS_UNCONSCIOUS
	/// Vampire-specific requirement flags for checks
	var/vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS

	// Special flags you can give to powers. Mainly used for any powers we want them to have by default, so, feed.
	var/special_flags = NONE
	/// If the Power is currently active, differs from action cooldown because of how powers are handled.
	var/currently_active = FALSE
	///Can increase to yield new abilities
	var/level_current = 1
	///The cost to ACTIVATE this Power
	var/vitaecost = 0
	///The cost to MAINTAIN this Power Only used for constant powers
	var/constant_vitaecost = 0
	/// If TRUE, both costs double while the user stands on a brightly lit tile.
	var/costs_double_in_light = FALSE

	///The upgraded version of this Power. 'null' means it's the max level.
	var/upgraded_power = null

// Modify description to add cost.
/datum/action/cooldown/vampire/New(Target, original = TRUE)
	. = ..()
	update_desc()

/datum/action/cooldown/vampire/Destroy()
	vampiredatum_power = null
	vassaldatum_power = null
	return ..()

/datum/action/cooldown/vampire/Grant(mob/user)
	. = ..()
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(owner)
	if(vampiredatum)
		vampiredatum_power = vampiredatum
	var/datum/antagonist/vassal/vassaldatum = IS_VASSAL(owner)
	if(vassaldatum)
		vassaldatum_power = vassaldatum

	if(vampire_check_flags & BP_CANT_USE_IN_TORPOR)
		RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_TORPOR), SIGNAL_REMOVETRAIT(TRAIT_TORPOR)), PROC_REF(update_status_on_signal))
	if(vampire_check_flags & BP_CANT_USE_IN_FRENZY)
		RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_FRENZY), SIGNAL_REMOVETRAIT(TRAIT_FRENZY)), PROC_REF(update_status_on_signal))
	if(vampire_check_flags & BP_CANT_USE_WHILE_INCAPACITATED)
		RegisterSignals(owner, list(SIGNAL_ADDTRAIT(TRAIT_INCAPACITATED), SIGNAL_REMOVETRAIT(TRAIT_INCAPACITATED)), PROC_REF(update_status_on_signal))
	if(vampire_check_flags & BP_CANT_USE_WHILE_UNCONSCIOUS)
		RegisterSignal(owner, COMSIG_MOB_STATCHANGE, PROC_REF(update_status_on_signal))

/datum/action/cooldown/vampire/Remove(mob/removed_from)
	// body swaps and deleted bodies land here without going through remove_power. single use powers remove themselves from deactivate_power, so they'd loop
	if(currently_active && !(vampire_power_flags & BP_AM_SINGLEUSE))
		deactivate_power()
	if(owner)
		UnregisterSignal(owner, list(
			COMSIG_MOB_STATCHANGE,
			SIGNAL_ADDTRAIT(TRAIT_TORPOR),
			SIGNAL_ADDTRAIT(TRAIT_FRENZY),
			SIGNAL_ADDTRAIT(TRAIT_INCAPACITATED),
			SIGNAL_REMOVETRAIT(TRAIT_TORPOR),
			SIGNAL_REMOVETRAIT(TRAIT_FRENZY),
			SIGNAL_REMOVETRAIT(TRAIT_INCAPACITATED),
		))
	return ..()

/datum/action/cooldown/vampire/is_action_active(atom/movable/screen/movable/action_button/current_button)
	if(currently_active)
		return TRUE
	return ..()

//This is when we CLICK on the ability Icon, not USING.
/datum/action/cooldown/vampire/Activate(atom/target)
	if(currently_active)
		deactivate_power()
		return FALSE
	if(!can_pay_cost() || !can_use())
		return FALSE
	pay_cost()
	activate_power()
	if(!(vampire_power_flags & BP_AM_TOGGLE) || !currently_active)
		StartCooldown()

	return TRUE

/datum/action/cooldown/vampire/proc/update_desc()
	desc = initial(desc)
	if(vitaecost > 0)
		desc += "<br><br><b>COST:</b> <i>[vitaecost] Blood.</i>"
	if(constant_vitaecost > 0)
		desc += "<br><br><b>CONSTANT COST:</b> <i>[constant_vitaecost] Blood.</i>"
	if(vampire_power_flags & BP_AM_SINGLEUSE)
		desc += "<br><br><b>SINGLE USE:</b> <i>Consumed on use.</i>"
	if(costs_double_in_light)
		desc += "<br><br><b>LIGHT:</b> <i>Costs double while you stand in bright light.</i>"
	if(shared_cooldown & VAMPIRE_SHARED_COOLDOWN_MIND)
		desc += "<br><br><b>SHARED COOLDOWN:</b> <i>Using this locks your other disabling powers for [DisplayTimeText(shared_cooldown_time)].</i>"

/// Same idea as the core version, but the lockout length is ours, a longer cooldown never gets shortened, and a power that is armed or mid-use gets cancelled.
/datum/action/cooldown/vampire/StartCooldownOthers(override_cooldown_time)
	if(!length(owner?.actions))
		return
	if((shared_cooldown & VAMPIRE_SHARED_COOLDOWN_MIND) && vampiredatum_power)
		vampiredatum_power.mind_lockout_end = world.time + shared_cooldown_time
	for(var/datum/action/cooldown/vampire/shared_power in owner.actions - src)
		if(!(shared_cooldown & shared_power.shared_cooldown))
			continue
		if(shared_power.currently_active)
			shared_power.deactivate_power()
		if(shared_power.next_use_time - world.time >= shared_cooldown_time)
			continue
		shared_power.StartCooldownSelf(shared_cooldown_time)

/// Vitae we can spend: the vampire's own, or the master's blood in a vassal.
/datum/action/cooldown/vampire/proc/get_vitae()
	if(vampiredatum_power)
		return vampiredatum_power.current_vitae
	return vassaldatum_power?.vitae

/// Applies the bright light tax to a cost, if this power has it.
/datum/action/cooldown/vampire/proc/get_vitaecost(base_cost)
	if(!costs_double_in_light)
		return base_cost
	var/turf/owner_turf = get_turf(owner)
	if(owner_turf?.get_lumcount() > SHADOW_SPECIES_BRIGHT_LIGHT)
		return base_cost * 2
	return base_cost

/// Frenzy waives costs, except for a clan's frenzy powers once the vampire has fed back up to 250 vitae.
/datum/action/cooldown/vampire/proc/free_in_frenzy()
	if(!HAS_TRAIT(owner, TRAIT_FRENZY))
		return FALSE
	if(vampiredatum_power?.my_clan?.usable_in_frenzy(src))
		return vampiredatum_power.current_vitae < 250
	return TRUE

/// Can we afford `cost` (before the light tax)? Defaults to the power's own activation cost.
/datum/action/cooldown/vampire/proc/can_pay_cost(cost = vitaecost)
	if(QDELETED(owner))
		return FALSE

	// Have enough blood? Vampires in a Frenzy don't need to pay them
	if(free_in_frenzy())
		return TRUE
	if(get_vitae() < get_vitaecost(cost))
		owner.balloon_alert(owner, "not enough blood!")
		return FALSE

	return TRUE

///Checks if the Power is available to use.
/datum/action/cooldown/vampire/proc/can_use()
	if(!iscarbon(owner))
		return FALSE
	var/mob/living/carbon/carbon_owner = owner

	if(next_use_time > world.time)
		carbon_owner.balloon_alert(carbon_owner, "not ready yet!")
		return FALSE

	// no casting from inside tenebrous form or any other jaunt
	if(HAS_TRAIT(carbon_owner, TRAIT_MAGICALLY_PHASED))
		carbon_owner.balloon_alert(carbon_owner, "not while phased!")
		return FALSE
	// Torpor?
	if((vampire_check_flags & BP_CANT_USE_IN_TORPOR) && HAS_TRAIT(carbon_owner, TRAIT_TORPOR))
		to_chat(carbon_owner, span_warning("Not while you're in Torpor."))
		return FALSE
	// Frenzy?
	if((vampire_check_flags & BP_CANT_USE_IN_FRENZY) && HAS_TRAIT(carbon_owner, TRAIT_FRENZY) && !vampiredatum_power?.my_clan?.usable_in_frenzy(src))
		to_chat(carbon_owner, span_warning("You cannot use powers while in a Frenzy!"))
		return FALSE
	// Stake?
	if((vampire_check_flags & BP_CANT_USE_WHILE_STAKED) && vampiredatum_power?.check_if_staked())
		to_chat(carbon_owner, span_warning("You have a stake in your chest! Your powers are useless."))
		return FALSE
	// Conscious? -- We use our own (AB_CHECK_CONSCIOUS) here so we can control it more, like the error message.
	if((vampire_check_flags & BP_CANT_USE_WHILE_UNCONSCIOUS) && carbon_owner.stat != CONSCIOUS)
		to_chat(carbon_owner, span_warning("You can't do this while unconscious!"))
		return FALSE
	// Incapacitated?
	if((vampire_check_flags & BP_CANT_USE_WHILE_INCAPACITATED) && carbon_owner.incapacitated(IGNORE_RESTRAINTS | IGNORE_GRAB))
		to_chat(carbon_owner, span_warning("Not while you're incapacitated!"))
		return FALSE
	// Constant Cost (out of blood)
	if(constant_vitaecost > 0 && get_vitae() <= 0)
		to_chat(carbon_owner, span_warning("You don't have the blood to upkeep [src]."))
		return FALSE
	// Silver cuffed?
	if(!(vampire_check_flags & BP_ALLOW_WHILE_SILVER_CUFFED) && owner.has_status_effect(/datum/status_effect/silver_cuffed))
		owner.balloon_alert(owner, "blocked by silver cuffs!")
		return FALSE
	return TRUE

/// Spends `cost` (before the light tax). Defaults to the power's own activation cost.
/datum/action/cooldown/vampire/proc/pay_cost(cost = vitaecost)
	// Vassals get powers too!
	if(!vampiredatum_power)
		vassaldatum_power?.adjust_vitae(-get_vitaecost(cost))
		return

	// Vampires in a Frenzy don't have enough Blood to pay it, so just don't.
	if(!free_in_frenzy())
		vampiredatum_power.current_vitae -= get_vitaecost(cost)
		vampiredatum_power.update_hud()

/datum/action/cooldown/vampire/proc/activate_power()
	currently_active = TRUE
	if(vampire_power_flags & BP_AM_TOGGLE)
		RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(use_power))

	owner.log_message("used [src][vitaecost != 0 ? " at the cost of [vitaecost]" : ""].", LOG_ATTACK, color="red")
	build_all_button_icons(UPDATE_BUTTON_NAME | UPDATE_BUTTON_BACKGROUND)

/datum/action/cooldown/vampire/proc/deactivate_power()
	if(!currently_active) //Already inactive? Return
		return

	if(vampire_power_flags & BP_AM_TOGGLE)
		UnregisterSignal(owner, COMSIG_LIVING_LIFE)
	if(vampire_power_flags & BP_AM_SINGLEUSE)
		remove_after_use()
		return

	currently_active = FALSE
	StartCooldown()
	build_all_button_icons(UPDATE_BUTTON_NAME | UPDATE_BUTTON_BACKGROUND)

/// Used by powers that are continuously active (That have BP_AM_TOGGLE flag)
/datum/action/cooldown/vampire/proc/use_power()
	if(!continue_active()) // We can't afford the Power? Deactivate it.
		deactivate_power()
		return FALSE

	// IF USER IS UNCONSCIOUS
	if((vampire_power_flags & BP_AM_COSTLESS_UNCONSCIOUS) && owner.stat != CONSCIOUS)
		return TRUE
	else if(vampiredatum_power)
		vampiredatum_power.adjust_blood_volume(-get_vitaecost(constant_vitaecost))
	else
		vassaldatum_power?.adjust_vitae(-get_vitaecost(constant_vitaecost))
	return TRUE

/// Checks to make sure this power can stay active
/datum/action/cooldown/vampire/proc/continue_active()
	if(QDELETED(owner))
		return FALSE
	if (!(vampire_check_flags & BP_ALLOW_WHILE_SILVER_CUFFED) && owner.has_status_effect(/datum/status_effect/silver_cuffed))
		return FALSE
	if(get_vitae() < get_vitaecost(constant_vitaecost))
		return FALSE

	return TRUE

/// Used to unlearn Single-Use Powers
/datum/action/cooldown/vampire/proc/remove_after_use()
	vampiredatum_power?.powers -= src
	Remove(owner)
