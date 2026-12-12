/datum/action/cooldown/vampire/targeted/spirits_touch
	name = "Spirit's Touch"
	desc = "Read the psychic impressions left on an object or corpse by the hands that touched it."
	button_icon = 'icons/mob/actions/actions_revenant.dmi'
	button_icon_state = "r_nightvision"
	power_explanation = "Click an object you're holding or standing next to, or a corpse, and focus on it for 4 seconds.\n\
		You learn the names of the last 3 people who handled it, newest first. Gloves don't hide anything from you.\n\
		Taking damage breaks your focus. You only pay if the reading works."
	vampire_power_flags = NONE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 20
	cooldown_time = 15 SECONDS
	power_activates_immediately = FALSE
	prefire_message = "What will you read?"
	/// Set when we get hurt mid-reading, which breaks it.
	var/focus_broken = FALSE

/datum/action/cooldown/vampire/targeted/spirits_touch/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	if(!isitem(target_atom) && !(isliving(target_atom) && astype(target_atom, /mob/living)?.stat == DEAD))
		return FALSE
	if(!owner.CanReach(target_atom))
		owner.balloon_alert(owner, "too far away!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/spirits_touch/fire_targeted_power(atom/target_atom)
	. = ..()
	focus_broken = FALSE
	RegisterSignal(owner, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_hurt))
	owner.balloon_alert(owner, "reading...")
	var/success = do_after(owner, 4 SECONDS, target_atom, extra_checks = CALLBACK(src, PROC_REF(still_focused)))
	UnregisterSignal(owner, COMSIG_MOB_APPLY_DAMAGE)
	if(!success || QDELETED(target_atom))
		owner.balloon_alert(owner, "focus broken!")
		deactivate_power()
		return
	to_chat(owner, span_purple(read_impressions(target_atom)))
	power_activated_sucessfully()

/datum/action/cooldown/vampire/targeted/spirits_touch/proc/on_hurt(datum/source, damage)
	SIGNAL_HANDLER
	if(damage > 0)
		focus_broken = TRUE

/datum/action/cooldown/vampire/targeted/spirits_touch/proc/still_focused()
	return !focus_broken

/// Hidden prints, not fingerprints: they ignore gloves, and picking the thing up doesn't wipe the last toucher.
/datum/action/cooldown/vampire/targeted/spirits_touch/proc/read_impressions(atom/target_atom)
	var/list/touches = list()
	var/list/hiddenprints = GET_ATOM_HIDDENPRINTS(target_atom)
	for(var/print_key in hiddenprints)
		if(print_key == owner.key)
			continue
		var/entry = hiddenprints[print_key]
		var/last_line_pos = findtext_char(entry, "\nLast: ")
		if(last_line_pos)
			entry = copytext_char(entry, last_line_pos)
		var/stamp_start = findtext_char(entry, "\[")
		var/name_start = findtext_char(entry, "\"")
		var/name_end = findtext_char(entry, "\"", name_start + 1)
		if(!stamp_start || !name_start || !name_end)
			continue
		var/stamp = copytext_char(entry, stamp_start + 1, findtext(entry, "\]", stamp_start))
		var/toucher = copytext_char(entry, name_start + 1, name_end)
		if(!touches[toucher] || sorttext(stamp, touches[toucher]) < 0)
			touches[toucher] = stamp
	if(!length(touches))
		return "No hands but yours have left anything on [target_atom]."
	touches = sortTim(touches, GLOBAL_PROC_REF(cmp_text_dsc), associative = TRUE)
	if(length(touches) > 3)
		touches.Cut(4)
	return "You feel the hands that touched [target_atom], newest first: [jointext(touches, ", ")]."
