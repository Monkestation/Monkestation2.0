/datum/action/cooldown/vampire/telepathy
	name = "Telepathy"
	desc = "Speak directly into the mind of someone you can see."
	button_icon = 'icons/mob/actions/actions_revenant.dmi'
	button_icon_state = "r_transmit"
	power_explanation = "Pick someone in sight and send them a message straight into their head. They don't learn who sent it.\n\
		Protection against mind magic blocks it.\n\
		Toreador can reach their own vassals anywhere."
	vampire_power_flags = BP_AM_STATIC_COOLDOWN
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED
	vitaecost = 15
	cooldown_time = 10 SECONDS
	/// Who the message goes to, only set while Activate pays and sends it.
	var/mob/living/pending_recipient
	/// What we're sending them.
	var/pending_message

/datum/action/cooldown/vampire/telepathy/Destroy()
	pending_recipient = null
	return ..()

/datum/action/cooldown/vampire/telepathy/Activate(atom/target)
	if(!can_pay_cost() || !can_use())
		return FALSE
	var/list/reachable = get_reachable()
	if(!length(reachable))
		owner.balloon_alert(owner, "no minds to reach!")
		return FALSE
	var/mob/living/recipient = tgui_input_list(owner, "Whose mind will you speak into?", name, reachable)
	if(!recipient || QDELETED(src) || QDELETED(owner))
		return FALSE
	var/message = tgui_input_text(owner, "What do you say to [recipient]?", name, max_length = MAX_MESSAGE_LEN)
	if(!message || QDELETED(src) || QDELETED(owner) || QDELETED(recipient))
		return FALSE
	if(!(recipient in get_reachable()))
		owner.balloon_alert(owner, "out of reach!")
		return FALSE
	if(owner.client?.prefs?.read_preference(/datum/preference/toggle/autopunctuation))
		message = autopunct_bare(capitalize(message))
	pending_recipient = recipient
	pending_message = message
	. = ..()
	pending_recipient = null
	pending_message = null

/datum/action/cooldown/vampire/telepathy/activate_power()
	. = ..()
	send_message(pending_recipient, pending_message)
	deactivate_power()

/datum/action/cooldown/vampire/telepathy/proc/get_reachable()
	. = list()
	for(var/mob/living/seen in oview(world.view, owner))
		if(seen.mind && seen.stat != DEAD)
			. |= seen
	if(!istype(vampiredatum_power?.my_clan, /datum/vampire_clan/toreador))
		return
	for(var/datum/antagonist/vassal/vassal as anything in vampiredatum_power.vassals)
		var/mob/living/vassal_body = vassal.owner?.current
		if(vassal_body && vassal_body.stat != DEAD)
			. |= vassal_body

/datum/action/cooldown/vampire/telepathy/proc/send_message(mob/living/recipient, message)
	var/formatted_message = span_notice(message)
	var/blocked_note = ""
	to_chat(owner, "[span_boldnotice("You whisper into [recipient]'s mind:")] [formatted_message]")
	if(!recipient.can_block_magic(MAGIC_RESISTANCE_MIND, charge_cost = 0))
		log_directed_talk(owner, recipient, message, LOG_SAY, "vampire telepathy")
		recipient.balloon_alert(recipient, "a voice in your head...")
		to_chat(recipient, "[span_boldnotice("You hear a voice in your head...")] [formatted_message]")
	else
		log_directed_talk(owner, recipient, message, LOG_SAY, "blocked vampire telepathy")
		owner.balloon_alert(owner, "mind shielded!")
		to_chat(owner, span_warning("Your voice bounces off a ward around [recipient]'s mind!"))
		blocked_note = span_boldnotice(" (blocked by antimagic)")

	for(var/mob/dead/ghost as anything in GLOB.dead_mob_list)
		if(!isobserver(ghost))
			continue
		to_chat(ghost, "[FOLLOW_LINK(ghost, owner)] [span_boldnotice("[owner] (Telepathy) to")] [FOLLOW_LINK(ghost, recipient)] [span_name("[recipient]")][blocked_note][span_boldnotice(":")] [formatted_message]")
