/**
 * Given to Vampires at the start and taken away as soon as they select a clan.
 */
/datum/action/cooldown/vampire/clanselect
	name = "Select Clan"
	desc = "Take your first step among the Kindred and claim your lineage."
	button_icon_state = "clanselect"
	power_explanation = "Activate to choose your vampire clan."
	vampire_power_flags = BP_AM_SINGLEUSE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 0
	cooldown_time = 5 SECONDS

/datum/action/cooldown/vampire/clanselect/activate_power()
	. = ..()
	vampiredatum_power.assign_clan_and_bane()
	deactivate_power()

/**
 * Given to Vampires every levelup. Opens the radial.
 */
/datum/action/cooldown/vampire/levelup
	name = "Level Up"
	desc = "Spend an unspent Rank to deepen your mastery of a discipline."
	button_icon_state = "power_levelup"
	power_explanation = "Activate to advance one of your clan's disciplines."
	vampire_power_flags = BP_AM_SINGLEUSE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 0
	cooldown_time = 5 SECONDS

/datum/action/cooldown/vampire/levelup/activate_power()
	. = ..()
	vampiredatum_power.my_clan.spend_rank()
	deactivate_power()
