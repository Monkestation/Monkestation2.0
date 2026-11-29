/datum/discipline/potence
	name = "Potence"
	discipline_explanation = "Potence is the Discipline that endows vampires with physical vigor and preternatural strength.\n\
		Vampires with the Potence Discipline possess physical prowess beyond mortal bounds."
	icon_state = "potence"

	// Lists of abilities granted per level
	level_1 = list(/datum/action/cooldown/vampire/brawn, /datum/action/cooldown/vampire/targeted/lunge)
	level_2 = list(/datum/action/cooldown/vampire/brawn/two, /datum/action/cooldown/vampire/targeted/lunge/two)
	level_3 = list(/datum/action/cooldown/vampire/brawn/three, /datum/action/cooldown/vampire/targeted/lunge/three)
	level_4 = list(/datum/action/cooldown/vampire/brawn/four, /datum/action/cooldown/vampire/targeted/lunge/four)
	level_5 = list(/datum/action/cooldown/vampire/brawn/five, /datum/action/cooldown/vampire/targeted/lunge/four, /datum/action/cooldown/vampire/targeted/earthshock)

/datum/discipline/potence/brujah
	level_1 = list(/datum/action/cooldown/vampire/brawn/brash, /datum/action/cooldown/vampire/targeted/lunge)
	level_2 = list(/datum/action/cooldown/vampire/brawn/brash/two, /datum/action/cooldown/vampire/targeted/lunge/two, /datum/action/cooldown/vampire/targeted/leaps_and_bounds)
	level_3 = list(/datum/action/cooldown/vampire/brawn/brash/three, /datum/action/cooldown/vampire/targeted/lunge/three, /datum/action/cooldown/vampire/targeted/leaps_and_bounds)
	level_4 = list(/datum/action/cooldown/vampire/brawn/brash/four, /datum/action/cooldown/vampire/targeted/lunge/four, /datum/action/cooldown/vampire/targeted/leaps_and_bounds)
	level_5 = list(/datum/action/cooldown/vampire/brawn/brash/five, /datum/action/cooldown/vampire/targeted/lunge/four, /datum/action/cooldown/vampire/targeted/leaps_and_bounds)

/datum/discipline/potence/level_up(datum/antagonist/vampire/vampiredatum)
	. = ..()
	// level 2 is the first real dot. picking the clan alone shouldn't make your fists hurt more
	if(!. || level != 2)
		return
	var/mob/living/carbon/body = vampiredatum.owner.current
	vampiredatum.cleanup_limbs(body)
	vampiredatum.extra_damage_per_rank = VAMPIRE_UNARMED_DMG_INCREASE_ON_RANKUP * 2
	vampiredatum.setup_limbs(body)
