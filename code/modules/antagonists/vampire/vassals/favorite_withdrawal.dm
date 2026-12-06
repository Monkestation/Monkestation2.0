/datum/status_effect/vitae_withdrawal
	id = "vitae_withdrawal"
	alert_type = /atom/movable/screen/alert/status_effect/vitae_withdrawal

/atom/movable/screen/alert/status_effect/vitae_withdrawal
	name = "Withdrawal"
	desc = "Your master's blood has run dry, and your body is begging for more. Only your master can fill you again."
	icon = 'icons/mob/actions/actions_vampire.dmi'
	icon_state = "masquerade_alert"
	alerttooltipstyle = "cult"

/datum/status_effect/vitae_withdrawal/on_apply()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/vitae_withdrawal)
	owner.add_mood_event(id, /datum/mood_event/vitae_withdrawal)
	to_chat(owner, span_userdanger("The last of your master's blood leaves you. Everything aches."))
	return TRUE

/datum/status_effect/vitae_withdrawal/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/vitae_withdrawal)
	owner.clear_mood_event(id)

/datum/status_effect/vitae_withdrawal/tick(seconds_between_ticks)
	owner.set_jitter_if_lower(5 SECONDS)
	var/stamina_floor = owner.stamina.maximum * 0.5
	if(owner.stamina.current > stamina_floor)
		owner.stamina.adjust_to(-1 * seconds_between_ticks, stamina_floor)

/datum/movespeed_modifier/vitae_withdrawal
	multiplicative_slowdown = 0.4

/datum/mood_event/vitae_withdrawal
	description = span_boldwarning("I need my master's blood. I need it so badly.")
	mood_change = -8
