// NOTE: All Targeted spells are Toggles! We just don't bother checking here.
/datum/action/cooldown/vampire/targeted
	vampire_power_flags = BP_AM_TOGGLE

	///If set, how far the target has to be for the power to work.
	var/target_range
	///Message sent to chat when clicking on the power, before you use it.
	var/prefire_message
	///Most powers happen the moment you click. Some, like Mesmerize, require time and shouldn't cost you if they fail.
	var/power_activates_immediately = TRUE
	///Is this power LOCKED due to being used?
	var/power_in_use = FALSE

/// Modify description to add notice that this is aimed.
/datum/action/cooldown/vampire/targeted/update_desc()
	. = ..()
	desc += "<br><br><i>Targeted Power.</i>"

/datum/action/cooldown/vampire/targeted/Activate(atom/target)
	if(currently_active)
		deactivate_power()
		return FALSE
	if(!can_pay_cost() || !can_use())
		return FALSE
	var/datum/action/cooldown/armed_ability = owner.click_intercept
	if(istype(armed_ability, /datum/action/cooldown/vampire/targeted))
		var/datum/action/cooldown/vampire/targeted/armed_power = armed_ability
		armed_power.deactivate_power()
	else if(istype(armed_ability))
		armed_ability.unset_click_ability(owner, refund_cooldown = TRUE)
	else if(owner.click_intercept)
		owner.balloon_alert(owner, "already using a targeted power!")
		return FALSE

	if(prefire_message)
		to_chat(owner, span_notice(prefire_message))

	activate_power()

	if(currently_active)
		set_click_ability(owner)

/datum/action/cooldown/vampire/targeted/Remove(mob/removed_from)
	if(removed_from?.click_intercept == src)
		unset_click_ability(removed_from, refund_cooldown = FALSE)
	return ..()

/datum/action/cooldown/vampire/targeted/activate_power()
	currently_active = TRUE

	owner.log_message("used [src][vitaecost != 0 ? " at the cost of [vitaecost]" : ""].", LOG_ATTACK, color="red")
	build_all_button_icons(UPDATE_BUTTON_NAME | UPDATE_BUTTON_BACKGROUND)

/datum/action/cooldown/vampire/targeted/deactivate_power(successful = FALSE)
	if(vampire_power_flags & BP_AM_TOGGLE)
		UnregisterSignal(owner, COMSIG_LIVING_LIFE)

	if((vampire_power_flags & BP_AM_SINGLEUSE) && successful)
		remove_after_use()
		return

	currently_active = FALSE
	build_all_button_icons(UPDATE_BUTTON_NAME | UPDATE_BUTTON_BACKGROUND)
	unset_click_ability(owner)



/// Check if target is VALID (wall, turf, or character?)
/datum/action/cooldown/vampire/targeted/proc/check_valid_target(atom/target_atom)
	// No targeting yourself
	if(target_atom == owner)
		return FALSE
	var/datum/antagonist/vampire_thrall/thrall = IS_VAMPIRE_THRALL(owner)
	if(thrall?.holds_back_from(target_atom))
		owner.balloon_alert(owner, "you can't bring yourself to!")
		return FALSE
	// Check if in range
	if(target_range && !(target_atom in view(target_range, owner)))
		if(target_range > 1)
			owner.balloon_alert(owner, "out of range!")
		return FALSE

	return TRUE

/datum/action/cooldown/vampire/targeted/InterceptClickOn(mob/living/user, params, atom/target)
	INVOKE_ASYNC(src, PROC_REF(click_with_power), target)
	return TRUE

/// Click Target
/datum/action/cooldown/vampire/targeted/proc/click_with_power(atom/target_atom)
	// Already using?
	if(power_in_use)
		return
	// Can use?
	if(!can_use())
		return
	// Valid target?
	if(!check_valid_target(target_atom))
		return
	// Enough blood?
	if(!can_pay_cost())
		return

	power_in_use = TRUE
	fire_targeted_power(target_atom)
	// powers with a do_after already finished and deactivated by now, registering here would leave Life hooked forever
	if((vampire_power_flags & BP_AM_TOGGLE) && currently_active)
		RegisterSignal(owner, COMSIG_LIVING_LIFE, PROC_REF(use_power))
	// Skip this part so we can return TRUE right away.
	if(power_activates_immediately)
		power_activated_sucessfully() // Mesmerize pays only after success.
	power_in_use = FALSE

/datum/action/cooldown/vampire/targeted/proc/fire_targeted_power(atom/target_atom)
	unset_click_ability(owner)
	log_combat(owner, target_atom, "used [name] on")

/// The power went off! We now pay the cost of the power.
/datum/action/cooldown/vampire/targeted/proc/power_activated_sucessfully()
	pay_cost()
	StartCooldown()
	deactivate_power(TRUE)
