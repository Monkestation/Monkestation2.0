/datum/action/cooldown/vampire/exactitude
	name = "Exactitude"
	desc = "Channel supernatural reflexes into your bare hands for unerring unarmed strikes."
	button_icon_state = "power_exactitude"
	power_explanation = "Toggle to strike with supernatural precision. Requires bare hands; putting on gloves ends it.\n\
		In combat mode, your unarmed blows never miss, come twice as fast, and swinging at empty space automatically strikes an adjacent living target."
	vampire_power_flags = BP_AM_TOGGLE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	cooldown_time = 30 SECONDS
	vitaecost = 50
	constant_vitaecost = 5


/datum/action/cooldown/vampire/exactitude/can_use()
	. = ..()
	if(!.)
		return FALSE
	if(owner.get_item_by_slot(ITEM_SLOT_GLOVES))
		owner.balloon_alert(owner, "you're wearing gloves!")
		return FALSE

/datum/action/cooldown/vampire/exactitude/activate_power()
	. = ..()
	RegisterSignals(owner, list(COMSIG_HUMAN_EARLY_UNARMED_ATTACK, COMSIG_LIVING_EARLY_UNARMED_ATTACK), PROC_REF(on_unarmed_attack))
	ADD_TRAIT(owner, TRAIT_PERFECT_ATTACKER, REF(src))

/datum/action/cooldown/vampire/exactitude/deactivate_power()
	. = ..()
	UnregisterSignal(owner, list(COMSIG_HUMAN_EARLY_UNARMED_ATTACK, COMSIG_LIVING_EARLY_UNARMED_ATTACK))
	REMOVE_TRAIT(owner, TRAIT_PERFECT_ATTACKER, REF(src))

/datum/action/cooldown/vampire/exactitude/continue_active()
	. = ..()
	if(owner.get_item_by_slot(ITEM_SLOT_GLOVES))
		return FALSE

/datum/action/cooldown/vampire/exactitude/proc/on_unarmed_attack(mob/living/source, atom/target, proximity, modifiers)
	if(!(source.istate & ISTATE_HARM) || !currently_active)
		return NONE

	if(isliving(target) && target != source)
		var/mob/living/living_target = target
		if(living_target.stat != DEAD) // don't focus on dead targets
			source.changeNext_move(CLICK_CD_MELEE * 0.5)
			return NONE

	var/list/datum/mind/household = vampiredatum_power.household_minds()
	for(var/mob/living/to_attack in oview(1, source))
		if(to_attack.stat == DEAD || to_attack.invisibility > source.see_invisible)
			continue
		if((to_attack.mind in household) || vampiredatum_power.is_household_ally(to_attack))
			continue
		source.face_atom(to_attack)
		to_attack.attack_hand(source, modifiers)
		source.changeNext_move(CLICK_CD_MELEE * 0.5)
		return COMPONENT_CANCEL_ATTACK_CHAIN


