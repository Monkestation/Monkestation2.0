/datum/action/cooldown/vampire/blush_of_life
	name = "Blush of Life"
	desc = "Feign the vital signs of a mortal, escaping casual and medical notice."
	button_icon_state = "power_human"
	power_explanation = "Mimics mortal biology so closely that health analyzers and casual inspection cannot tell you from the living.\n\
		While active, you gain a mortal genetic sequence, show full blood on scans, and hide your pale pallor, though deeper marks of low humanity still show.\n\
		Most vampiric traits and all passive healing are suspended while Blush of Life is active. For a Malkavian, that includes the random prophecies.\n\
		Deactivating it restores your undead nature and purges any diseases or mutations you caught while feigning life."
	vampire_power_flags = BP_AM_TOGGLE | BP_AM_STATIC_COOLDOWN | BP_AM_COSTLESS_UNCONSCIOUS
	vampire_check_flags = BP_CANT_USE_IN_FRENZY | BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_ALLOW_WHILE_SILVER_CUFFED
	vitaecost = 10
	cooldown_time = 5 SECONDS
	constant_vitaecost = 0.1

/datum/action/cooldown/vampire/blush_of_life/activate_power()
	. = ..()
	var/mob/living/carbon/carbon_owner = owner
	carbon_owner.balloon_alert(carbon_owner, "blush of life active!")
	carbon_owner.apply_status_effect(/datum/status_effect/blush_of_life)

/datum/action/cooldown/vampire/blush_of_life/deactivate_power()
	. = ..()
	var/mob/living/carbon/carbon_owner = owner
	carbon_owner.balloon_alert(carbon_owner, "blush of life ended!")
	carbon_owner.remove_status_effect(/datum/status_effect/blush_of_life)

/datum/status_effect/blush_of_life
	id = "blush_of_life"
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = /atom/movable/screen/alert/status_effect/blush_of_life

/atom/movable/screen/alert/status_effect/blush_of_life
	name = "Blush of Life"
	desc = "You are feigning mortal vital signs with Blush of Life. Vampiric healing is suspended."
	icon = 'icons/mob/actions/actions_vampire.dmi'
	icon_state = "masquerade_alert"
	alerttooltipstyle = "cult"

/datum/status_effect/blush_of_life/on_apply()
	var/mob/living/carbon/carbon_owner = owner
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(carbon_owner)
	if(!vampiredatum)
		return FALSE

	// Handle Traits
	carbon_owner.remove_traits(vampiredatum.vampire_traits - vampiredatum.always_traits, TRAIT_VAMPIRE)
	carbon_owner.add_traits(list(TRAIT_BLUSH_OF_LIFE, TRAIT_FAKEGENES), TRAIT_STATUS_EFFECT(id))

	// Handle organs
	var/obj/item/organ/internal/heart/vampheart = carbon_owner.get_organ_by_type(/obj/item/organ/internal/heart)
	vampheart?.Restart()

	to_chat(carbon_owner, span_notice("Your heart beats falsely within your lifeless chest. You may yet pass for a mortal."))
	to_chat(carbon_owner, span_warning("Your vampiric healing is halted while imitating life."))

	return TRUE

/datum/status_effect/blush_of_life/on_remove()
	var/mob/living/carbon/carbon_owner = owner
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(carbon_owner)
	if(!vampiredatum)
		return

	// Clear mutations and diseases
	carbon_owner.dna.remove_all_mutations()
	for(var/datum/disease/diseases in carbon_owner.diseases)
		diseases.cure(target = carbon_owner, safe = TRUE)

	// Handle Traits
	carbon_owner.add_traits(vampiredatum.vampire_traits, TRAIT_VAMPIRE)
	carbon_owner.remove_traits(list(TRAIT_BLUSH_OF_LIFE, TRAIT_FAKEGENES), TRAIT_STATUS_EFFECT(id))

	// Handle organs
	var/obj/item/organ/internal/heart/vampheart = carbon_owner.get_organ_slot(ORGAN_SLOT_HEART)
	vampheart?.Stop()

	to_chat(carbon_owner, span_notice("Your heart beats one final time as your skin cools and your icy pallor returns."))
