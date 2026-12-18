/**
 *	SUMMON
 *	Target can no longer act and is forced to approach the vampire.
 *	Uses an AI controller to force movement towards the caster.
 */
/datum/action/cooldown/vampire/targeted/summon
	name = "Summon"
	desc = "Compel a mortal to approach you, or to leave you alone, against their will."
	button_icon_state = "power_summon"
	power_explanation = "Click a conscious mortal within 10 tiles to compel them to walk steadily toward you for up to 30 seconds.\n\
		Right-click instead to send them away: they walk away from you for 5 seconds. It works on a target in combat mode, so it can peel someone off you mid-fight.\n\
		Compelled victims are muted, pacified, and unable to steer their own steps. Targets in combat mode are on guard and resist being pulled.\n\
		A pull breaks if line of sight is lost, and briefly freezes them in place once they reach you."
	vampire_power_flags = NONE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 100
	cooldown_time = 60 SECONDS
	shared_cooldown = VAMPIRE_SHARED_COOLDOWN_MIND
	target_range = 10
	prefire_message = "Who will you summon to your presence?"
	ranged_mousepointer = 'icons/effects/mouse_pointers/vampire_summon.dmi'

	/// Maximum duration of the summon effect
	var/summon_duration = 30 SECONDS
	/// Set by the last click: right-click pushes the target away instead of pulling them in.
	var/send_away = FALSE

/datum/action/cooldown/vampire/targeted/summon/InterceptClickOn(mob/living/user, params, atom/target)
	send_away = !!LAZYACCESS(params2list(params), RIGHT_CLICK)
	return ..()

/datum/action/cooldown/vampire/targeted/summon/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE

	if(!iscarbon(target_atom))
		return FALSE
	var/mob/living/carbon/carbon_target = target_atom

	if(!carbon_target.mind)
		owner.balloon_alert(owner, "[carbon_target] is mindless!")
		return FALSE

	if(HAS_MIND_TRAIT(carbon_target, TRAIT_VAMPIRE_ALIGNED) || IS_CURATOR(carbon_target) || HAS_MIND_TRAIT(carbon_target, TRAIT_UNCONVERTABLE))
		owner.balloon_alert(owner, "immune to your presence!")
		return FALSE

	if(HAS_SILICON_ACCESS(carbon_target))
		owner.balloon_alert(owner, "[carbon_target] is immune!")
		return FALSE

	if(carbon_target.stat != CONSCIOUS)
		owner.balloon_alert(owner, "[carbon_target] is not [(carbon_target.stat == DEAD || HAS_TRAIT(carbon_target, TRAIT_FAKEDEATH)) ? "alive" : "conscious"]!")
		return FALSE

	if(carbon_target.is_blind())
		owner.balloon_alert(owner, "[carbon_target] is blind!")
		return FALSE

	if(carbon_target.has_status_effect(/datum/status_effect/summoned))
		owner.balloon_alert(owner, "already being summoned!")
		return FALSE

	// TODO: use some different criteria here that's less easy to cheese.
	if(!send_away && (carbon_target.istate & ISTATE_HARM))
		owner.balloon_alert(owner, "[carbon_target] is on guard!")
		return FALSE

	return TRUE

/datum/action/cooldown/vampire/targeted/summon/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/carbon/carbon_target = target_atom

	if(send_away)
		carbon_target.apply_status_effect(/datum/status_effect/summoned, 5 SECONDS, owner, TRUE)
		owner.balloon_alert(owner, "sending [carbon_target] away...")
		to_chat(carbon_target, span_awe("An irresistible compulsion drives you away from [owner]..."), type = MESSAGE_TYPE_WARNING)
		to_chat(owner, span_notice("You dismiss [carbon_target] from your presence."), type = MESSAGE_TYPE_INFO)
	else
		carbon_target.apply_status_effect(/datum/status_effect/summoned, summon_duration, owner)
		owner.balloon_alert(owner, "summoning [carbon_target]...")
		to_chat(carbon_target, span_awe("An irresistible compulsion draws you towards [owner]..."), type = MESSAGE_TYPE_WARNING)
		to_chat(owner, span_notice("You beckon [carbon_target] towards you."), type = MESSAGE_TYPE_INFO)

	carbon_target.playsound_local(null, 'sound/effects/vampires/mesmerize.ogg', 70, FALSE, pressure_affected = FALSE)

/// Status effect for being summoned towards the vampire
/datum/status_effect/summoned
	id = "summoned"
	status_type = STATUS_EFFECT_UNIQUE
	duration = 30 SECONDS
	tick_interval = 0.5 SECONDS
	processing_speed = STATUS_EFFECT_PRIORITY
	alert_type = /atom/movable/screen/alert/status_effect/summoned
	/// The vampire who is summoning us
	var/mob/living/source_vampire
	/// The move loop handling our movement
	var/datum/move_loop/move_loop
	/// How long between each step (slow, staggering movement)
	var/step_delay = 0.75 SECONDS
	var/ended_custom = FALSE
	/// Walks the owner away from the vampire instead of toward them.
	var/send_away = FALSE

/datum/status_effect/summoned/on_creation(mob/living/new_owner, set_duration, mob/living/vampire, send_away = FALSE)
	if(IS_SAFE_NUM(set_duration))
		duration = set_duration
	source_vampire = vampire
	src.send_away = send_away
	return ..()

/datum/status_effect/summoned/Destroy()
	source_vampire = null
	QDEL_NULL(move_loop)
	return ..()

/datum/status_effect/summoned/on_apply()
	if(!iscarbon(owner))
		return FALSE
	owner.add_traits(list(TRAIT_MUTE, TRAIT_PACIFISM), TRAIT_STATUS_EFFECT(id))
	RegisterSignal(owner, COMSIG_MOB_CLIENT_PRE_MOVE, PROC_REF(block_player_move))
	owner.add_client_colour(/datum/client_colour/glass_colour/pink)
	start_movement()
	return TRUE

/datum/status_effect/summoned/on_remove()
	owner.remove_traits(list(TRAIT_MUTE, TRAIT_PACIFISM), TRAIT_STATUS_EFFECT(id))
	UnregisterSignal(owner, COMSIG_MOB_CLIENT_PRE_MOVE)

	owner.remove_client_colour(/datum/client_colour/glass_colour/pink)

	if(move_loop)
		UnregisterSignal(move_loop, COMSIG_QDELETING)
		qdel(move_loop)
		move_loop = null

	// Stop any residual movement
	GLOB.move_manager.stop_looping(owner)

	if(!ended_custom)
		to_chat(owner, span_awe("The compulsion fades and you regain control of yourself."))

/datum/status_effect/summoned/tick(seconds_between_ticks)
	// Check if vampire is still valid
	if(QDELETED(source_vampire) || source_vampire.stat == DEAD)
		qdel(src)
		return

	if(!send_away)
		// Check if we've reached the vampire (adjacent)
		if(owner.Adjacent(source_vampire))
			ended_custom = TRUE
			to_chat(owner, span_awe("You have arrived before [source_vampire]..."))
			to_chat(source_vampire, span_notice("[owner] has arrived before you."))
			// Brief stun when arriving so we don't look weird with the movespeed
			owner.Immobilize(2 SECONDS)
			qdel(src)
			return

		// Check line of sight - if broken, end the effect
		if(!CAN_SEE_RANGED(source_vampire, owner, 10))
			ended_custom = TRUE
			to_chat(owner, span_awe("You lose sight of your summoner and the compulsion breaks."))
			qdel(src)
			return

		// Make sure we're facing the vampire
		owner.face_atom(source_vampire)

	// Restart movement if it stopped for some reason (blocked by obstacle, etc)
	if(!move_loop)
		start_movement()

/datum/status_effect/summoned/get_examine_text()
	return span_warning("[owner.p_They()] [owner.p_are()] walking with a blank expression, as if compelled.")

/datum/status_effect/summoned/nextmove_modifier()
	return 2

/// Blocks the player from moving themselves while summoned
/datum/status_effect/summoned/proc/block_player_move(mob/source, atom/new_loc)
	SIGNAL_HANDLER
	return COMSIG_MOB_CLIENT_BLOCK_PRE_MOVE

/// Starts or restarts the movement loop towards the vampire
/datum/status_effect/summoned/proc/start_movement()
	if(move_loop)
		qdel(move_loop)
	if(QDELETED(source_vampire) || QDELETED(owner))
		return
	if(send_away)
		move_loop = GLOB.move_manager.move_away(owner, source_vampire, 10, step_delay, timeout = INFINITY)
	else
		move_loop = GLOB.move_manager.home_onto(owner, source_vampire, step_delay, timeout = INFINITY)
	if(move_loop)
		RegisterSignal(move_loop, COMSIG_QDELETING, PROC_REF(on_move_loop_deleted))

/// Called when the move loop is deleted externally
/datum/status_effect/summoned/proc/on_move_loop_deleted(datum/source)
	SIGNAL_HANDLER
	move_loop = null

/// Alert for summoned status
/atom/movable/screen/alert/status_effect/summoned
	name = "Summoned"
	desc = "You are being compelled to approach someone. You cannot resist."
	icon_state = "vampire_summon"

