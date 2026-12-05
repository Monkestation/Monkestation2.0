/// A vampire bound by another vampire's blood. It keeps its clan and its powers, but it can't raise a hand against its regnant.
/datum/antagonist/vampire_thrall
	name = "\improper Vampire Thrall"
	roundend_category = "Vampire Thralls"
	antagpanel_category = "Vampire"
	job_rank = ROLE_VAMPIRE
	show_in_roundend = FALSE
	count_against_dynamic_roll_chance = FALSE
	replace_banned = FALSE
	antag_count_points = 0

	/// The vampire whose blood binds us.
	var/datum/antagonist/vampire/regnant
	/// How long we've been out of our regnant's sight.
	var/time_away_from_regnant = 0
	var/last_life_tick = 0
	/// Running while we're fighting the bond.
	COOLDOWN_DECLARE(defy_timer)
	/// When we last fought the bond, for the admin panel.
	var/last_defied
	var/datum/action/cooldown/fight_the_bond/defy_action

/datum/antagonist/vampire_thrall/Destroy()
	QDEL_NULL(defy_action)
	regnant = null
	return ..()

/datum/antagonist/vampire_thrall/antag_panel_data()
	return "Regnant: [regnant.owner.name], last fought the bond: [last_defied ? "[DisplayTimeText(world.time - last_defied)] ago" : "never"]"

/datum/antagonist/vampire_thrall/proc/is_defying()
	return !COOLDOWN_FINISHED(src, defy_timer)

/// Whether we can't bring ourselves to hurt or feed on `target`.
/datum/antagonist/vampire_thrall/proc/holds_back_from(atom/target)
	return target == regnant.owner.current && !is_defying()

/datum/antagonist/vampire_thrall/proc/get_bond(mob/living/body)
	for(var/datum/status_effect/blood_bond/bond in body.status_effects)
		if(bond.vampire == regnant)
			return bond

/datum/antagonist/vampire_thrall/on_gain()
	if(!regnant)
		owner.remove_antag_datum(src)
		CRASH("[owner.current] was thralled without a regnant!")
	last_life_tick = world.time
	. = ..()
	regnant.thralls |= src
	for(var/datum/status_effect/blood_bond/other_bond in owner.current.status_effects)
		if(other_bond.vampire != regnant)
			qdel(other_bond)
	forge_objectives()
	var/datum/antagonist/vampire/own_vampire = owner.has_antag_datum(/datum/antagonist/vampire)
	if(own_vampire)
		RegisterSignal(own_vampire, COMSIG_VAMPIRE_FINAL_DEATH, PROC_REF(on_own_final_death))
	owner.current.log_message("has been thralled by [regnant.owner.name]!", LOG_ATTACK, color = "#960000")

/datum/antagonist/vampire_thrall/on_removal()
	var/datum/antagonist/vampire/own_vampire = owner.has_antag_datum(/datum/antagonist/vampire)
	if(own_vampire)
		UnregisterSignal(own_vampire, COMSIG_VAMPIRE_FINAL_DEATH)
	regnant?.thralls -= src
	return ..()

/datum/antagonist/vampire_thrall/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current_mob = mob_override || owner.current
	RegisterSignal(current_mob, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	RegisterSignal(current_mob, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	var/datum/status_effect/blood_bond/bond = get_bond(current_mob) || current_mob.apply_status_effect(/datum/status_effect/blood_bond, regnant)
	bond.make_permanent()
	defy_action ||= new(src)
	defy_action.Grant(current_mob)
	regnant.point_arrow(src, current_mob)

/datum/antagonist/vampire_thrall/remove_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current_mob = mob_override || owner.current
	UnregisterSignal(current_mob, list(COMSIG_LIVING_LIFE, COMSIG_MOVABLE_MOVED))
	regnant?.clear_arrow(src, current_mob)
	if(regnant)
		qdel(get_bond(current_mob))
	defy_action?.Remove(current_mob)

/datum/antagonist/vampire_thrall/proc/on_moved(mob/living/source)
	SIGNAL_HANDLER
	regnant.point_arrow(src, source)

/datum/antagonist/vampire_thrall/greet()
	var/mob/living/living_thrall = owner.current
	var/mob/living/living_regnant = regnant.owner.current
	var/list/msg = list()
	msg += span_cultlarge("You are now the thrall of [regnant.owner.name], a fellow vampire!")
	msg += span_cult("You keep your clan and your powers, but you can't bring yourself to hurt [living_regnant.p_them()], and [living_regnant.p_their()] word comes first.")
	msg += span_cult("Stay out of [living_regnant.p_their()] sight long enough and you will be able to fight the bond. If [living_regnant.p_they()] meet[living_regnant.p_s()] Final Death, you are free.")
	var/boxed = boxed_message(msg.Join("\n"))
	to_chat(living_thrall, boxed)
	if(!living_thrall.client)
		to_chat(owner.get_ghost(even_if_they_cant_reenter = TRUE, ghosts_with_clients = TRUE), boxed)
	play_stinger()
	antag_memory += "You are the thrall of <b>[regnant.owner.name]</b>, a vampire!<br>"
	to_chat(living_regnant, span_cultbold("[living_thrall] has succumbed to your blood. [living_thrall.p_They()] [living_thrall.p_are()] now your thrall."))
	living_regnant.playsound_local(null, 'sound/effects/magic/mutate.ogg', 100, FALSE, pressure_affected = FALSE)

/datum/antagonist/vampire_thrall/farewell()
	if(silent)
		return
	owner.current.visible_message(
		span_deconversion_message("[owner.current]'s eyes clear as the bond to [regnant.owner.name] lets go of [owner.current.p_them()]."),
		span_deconversion_message("The craving snaps. You are no longer bound to [regnant.owner.name]!"),
	)
	if(regnant.owner.current)
		to_chat(regnant.owner.current, span_cultbold("You feel the bond with your thrall [owner.name] has been broken!"))

/datum/antagonist/vampire_thrall/admin_add(datum/mind/new_owner, mob/admin)
	var/list/datum/mind/possible_vampires = list()
	for(var/datum/antagonist/vampire/vampire in GLOB.antagonists)
		var/datum/mind/vampire_mind = vampire.owner
		if(vampire_mind == new_owner || QDELETED(vampire_mind?.current) || vampire_mind.current.stat == DEAD)
			continue
		possible_vampires += vampire_mind
	if(!length(possible_vampires))
		return

	var/datum/mind/choice = tgui_input_list(admin, "Which vampire should this thrall belong to?", "Vampire", possible_vampires)
	if(!choice)
		return

	log_admin("[key_name_admin(usr)] turned [key_name_admin(new_owner)] into a thrall of [key_name_admin(choice)]!")
	regnant = IS_VAMPIRE(choice.current)
	new_owner.add_antag_datum(src)

/datum/antagonist/vampire_thrall/forge_objectives()
	var/datum/objective/vampire/thrall/thrall_objective = new
	thrall_objective.owner = owner
	objectives += thrall_objective

/datum/antagonist/vampire_thrall/proc/on_own_final_death()
	SIGNAL_HANDLER
	silent = TRUE
	owner.remove_antag_datum(/datum/antagonist/vampire_thrall)

/datum/antagonist/vampire_thrall/proc/on_life(datum/source, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	var/elapsed = world.time - last_life_tick
	last_life_tick = world.time
	var/mob/living/current = owner.current
	regnant.point_arrow(src, current)
	if(QDELETED(current) || current.stat != CONSCIOUS)
		return
	var/mob/living/regnant_body = regnant.owner.current
	if(!QDELETED(regnant_body) && CAN_THEY_SEE(regnant_body, current))
		time_away_from_regnant = 0
		return
	time_away_from_regnant += elapsed

/// Lets a thrall that has been away from its regnant long enough lift the bond's hold for a minute.
/datum/action/cooldown/fight_the_bond
	name = "Fight the Bond"
	desc = "After a long time out of your regnant's sight, shake off the bond for a minute. Your regnant will know."
	background_icon = 'icons/mob/actions/actions_vampire.dmi'
	background_icon_state = "vamp_power_off"
	button_icon = 'icons/mob/actions/actions_vampire.dmi'
	button_icon_state = "power_torpor"
	buttontooltipstyle = "cult"
	check_flags = AB_CHECK_CONSCIOUS
	cooldown_time = 5 MINUTES

/datum/action/cooldown/fight_the_bond/Activate(atom/target)
	var/datum/antagonist/vampire_thrall/thrall = src.target
	if(thrall.time_away_from_regnant < 10 MINUTES)
		owner.balloon_alert(owner, "the bond is too strong here!")
		return FALSE
	StartCooldown()
	COOLDOWN_START(thrall, defy_timer, 1 MINUTES)
	thrall.last_defied = world.time
	to_chat(owner, span_cultlarge("You wrench free of the bond. It will close around you again soon."))
	to_chat(thrall.regnant.owner.current, span_userdanger("[owner] has torn free of your bond!"))
	message_admins("[ADMIN_LOOKUPFLW(owner)] is fighting the bond of their regnant [ADMIN_LOOKUPFLW(thrall.regnant.owner.current)].")
	log_admin("[key_name(owner)] is fighting the bond of their regnant [key_name(thrall.regnant.owner.current)].")
	owner.log_message("is fighting the vampire thrall bond to [key_name(thrall.regnant.owner.current)]", LOG_ATTACK)
	addtimer(CALLBACK(src, PROC_REF(on_bond_closed)), 1 MINUTES)
	return TRUE

/datum/action/cooldown/fight_the_bond/proc/on_bond_closed()
	if(!QDELETED(owner))
		to_chat(owner, span_cult("The bond closes around you again."))
