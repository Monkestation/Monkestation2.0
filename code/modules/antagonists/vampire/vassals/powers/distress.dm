/datum/action/cooldown/vampire/distress
	name = "Distress"
	desc = "Spill your own blood to send a desperate call for help to your master."
	button_icon_state = "power_distress"
	power_explanation = "Inflicts a small wound on yourself to alert your master immediately to your location."
	vampire_power_flags = NONE
	vampire_check_flags = NONE
	special_flags = NONE
	cooldown_time = 10 SECONDS

/datum/action/cooldown/vampire/distress/activate_power()
	. = ..()
	var/datum/antagonist/vassal/vassaldatum = IS_VASSAL(owner)

	owner.balloon_alert(owner, "you call out for your master!")
	to_chat(vassaldatum.master.owner, span_userdanger("[owner.real_name], your loyal vassal, is desperately calling for aid at [get_area(owner)]!"))

	var/mob/living/living_owner = owner
	living_owner.adjustBruteLoss(10)
	deactivate_power()
