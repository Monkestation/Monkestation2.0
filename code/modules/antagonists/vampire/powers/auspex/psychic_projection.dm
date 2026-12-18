/datum/action/cooldown/vampire/psychic_projection
	name = "Psychic Projection"
	desc = "Send your sight and hearing wandering as an unseen spirit, leaving your shell behind."
	button_icon = 'icons/mob/actions/actions_revenant.dmi'
	button_icon_state = "r_nightvision"
	power_explanation = "While active, your sight and hearing leave your body as an invisible spirit. Move it with your movement keys.\n\
		The spirit drifts through walls and between floors, but salt, blessed ground, and warded areas stop it. It can't touch anything.\n\
		Your body stands still and helpless the whole time, and anyone who looks at it can tell your mind is elsewhere.\n\
		Getting hurt snaps you back. So does running out of blood."
	vampire_power_flags = BP_AM_TOGGLE | BP_AM_STATIC_COOLDOWN
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 100
	constant_vitaecost = 5
	cooldown_time = 60 SECONDS
	/// The spirit we're looking through right now.
	var/mob/eye/psychic_projection/projection

/datum/action/cooldown/vampire/psychic_projection/Destroy()
	QDEL_NULL(projection)
	return ..()

/datum/action/cooldown/vampire/psychic_projection/activate_power()
	. = ..()
	projection = new(get_turf(owner), owner)
	owner.reset_perspective(projection)
	owner.add_traits(list(TRAIT_IMMOBILIZED, TRAIT_INCAPACITATED), REF(src))
	RegisterSignal(owner, COMSIG_MOB_CLIENT_PRE_LIVING_MOVE, PROC_REF(on_move_key))
	RegisterSignal(owner, COMSIG_KB_MOVEMENT_ZLEVEL_MOVEUP_DOWN, PROC_REF(on_up_key))
	RegisterSignal(owner, COMSIG_KB_MOVEMENT_ZLEVEL_MOVEDOWN_DOWN, PROC_REF(on_down_key))
	RegisterSignal(owner, COMSIG_MOB_APPLY_DAMAGE, PROC_REF(on_body_hurt))
	RegisterSignals(owner, list(COMSIG_MOB_LOGOUT, COMSIG_MOB_RESET_PERSPECTIVE), PROC_REF(on_lost_focus))
	RegisterSignal(owner, COMSIG_ATOM_EXAMINE, PROC_REF(on_body_examined))
	owner.playsound_local(null, 'sound/effects/vampires/auspex.ogg', 50, TRUE, pressure_affected = FALSE)

/datum/action/cooldown/vampire/psychic_projection/deactivate_power()
	if(!currently_active)
		return
	UnregisterSignal(owner, list(COMSIG_MOB_CLIENT_PRE_LIVING_MOVE, COMSIG_KB_MOVEMENT_ZLEVEL_MOVEUP_DOWN, COMSIG_KB_MOVEMENT_ZLEVEL_MOVEDOWN_DOWN, COMSIG_MOB_APPLY_DAMAGE, COMSIG_MOB_LOGOUT, COMSIG_MOB_RESET_PERSPECTIVE, COMSIG_ATOM_EXAMINE))
	owner.remove_traits(list(TRAIT_IMMOBILIZED, TRAIT_INCAPACITATED), REF(src))
	owner.reset_perspective()
	QDEL_NULL(projection)
	return ..()

/datum/action/cooldown/vampire/psychic_projection/proc/on_move_key(mob/source, new_loc, direction)
	SIGNAL_HANDLER
	projection.drift(direction)
	return COMSIG_MOB_CLIENT_BLOCK_PRE_LIVING_MOVE

/datum/action/cooldown/vampire/psychic_projection/proc/on_up_key()
	SIGNAL_HANDLER
	projection.drift(UP)
	return COMSIG_KB_ACTIVATED

/datum/action/cooldown/vampire/psychic_projection/proc/on_down_key()
	SIGNAL_HANDLER
	projection.drift(DOWN)
	return COMSIG_KB_ACTIVATED

/datum/action/cooldown/vampire/psychic_projection/proc/on_body_hurt(datum/source, damage)
	SIGNAL_HANDLER
	if(damage <= 0)
		return
	to_chat(owner, span_userdanger("Pain drags your mind back into your body!"))
	deactivate_power()

/datum/action/cooldown/vampire/psychic_projection/proc/on_lost_focus()
	SIGNAL_HANDLER
	if(owner.client?.eye == projection)
		return
	deactivate_power()

/datum/action/cooldown/vampire/psychic_projection/proc/on_body_examined(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_warning("[owner.p_They()] stare[owner.p_s()] at nothing, eyes distant and unfocused.")

/// The invisible spirit a vampire looks through during Psychic Projection. It never holds the player, the body keeps the client.
/mob/eye/psychic_projection
	name = "psychic projection"
	/// The body we came out of, and relay what we hear to.
	var/mob/living/body

/mob/eye/psychic_projection/Initialize(mapload, mob/living/body)
	. = ..()
	src.body = body
	become_hearing_sensitive(INNATE_TRAIT)
	add_traits(list(TRAIT_RELAYS_MESSAGES, TRAIT_HEAR_THROUGH_DARKNESS), INNATE_TRAIT)

/mob/eye/psychic_projection/Destroy()
	lose_hearing_sensitivity(INNATE_TRAIT)
	body = null
	return ..()

/// Moves one tile through anything, floors and ceilings included, except what a jaunt can't cross either.
/mob/eye/psychic_projection/proc/drift(direction)
	var/turf/step_turf = (direction & (UP|DOWN)) ? get_step_multiz(src, direction) : get_step(src, direction)
	if(!step_turf)
		if(direction & (UP|DOWN))
			body.balloon_alert(body, "nothing [direction == UP ? "above" : "below"]!")
		return
	if(locate(/obj/effect/decal/cleanable/food/salt) in step_turf)
		body.balloon_alert(body, "salt bars your way!")
		return
	if((SSticker.current_state < GAME_STATE_FINISHED) && (step_turf.turf_flags & NOJAUNT))
		body.balloon_alert(body, "a strange aura blocks you!")
		return
	if(locate(/obj/effect/blessing) in step_turf)
		body.balloon_alert(body, "holy energies block you!")
		return
	forceMove(step_turf)
	if(!(direction & (UP|DOWN)))
		setDir(direction)

/mob/eye/psychic_projection/show_message(msg, type, alt_msg, alt_type, avoid_highlighting = FALSE)
	if(!body || !msg)
		return
	// close enough that the body is prolly getting this one itself
	var/turf/body_turf = get_turf(body)
	if(body_turf.z == z && get_dist(body_turf, src) <= DEFAULT_MESSAGE_RANGE)
		return
	var/prefix = span_italics("Through your projection:")
	body.show_message("[prefix] [msg]", type, alt_msg && "[prefix] [alt_msg]", alt_type, avoid_highlighting)

/mob/eye/psychic_projection/Hear(message, atom/movable/speaker, message_language, raw_message, radio_freq, list/spans, list/message_mods = list(), message_range)
	. = ..()
	if(radio_freq || !body || speaker == body)
		return
	// the body hears this one itself
	var/turf/body_turf = get_turf(body)
	var/turf/speaker_turf = get_turf(speaker)
	if(body_turf.z == speaker_turf.z && get_dist(body_turf, speaker_turf) <= message_range)
		return
	if(message_mods[WHISPER_MODE] && get_dist(src, speaker) > 1)
		return
	var/translated = body.translate_language(speaker, message_language, raw_message, spans, message_mods)
	var/heard = body.compose_message(speaker, message_language, translated, null, LAZYCOPY(spans), LAZYCOPY(message_mods))
	body.show_message("[span_italics("Your projection hears:")] [heard]", MSG_AUDIBLE)
