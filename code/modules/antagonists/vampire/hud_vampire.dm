/// Marks a vampire for every vampire and vassal, and for anyone allied with its household.
/datum/atom_hud/alternate_appearance/basic/vampire
	/// The vampire whose household this mark belongs to.
	var/datum/antagonist/vampire/master

/datum/atom_hud/alternate_appearance/basic/vampire/New(key, image/I, datum/antagonist/vampire/master)
	src.master = master
	return ..(key, I, NONE)

/datum/atom_hud/alternate_appearance/basic/vampire/Destroy()
	. = ..()
	master = null

/datum/atom_hud/alternate_appearance/basic/vampire/mobShouldSee(mob/target)
	return HAS_MIND_TRAIT(target, TRAIT_VAMPIRE_ALIGNED) || master.is_household_ally(target)

/// Marks a vassal, either for its own household and allies, or for every other vampire and vassal.
/datum/atom_hud/alternate_appearance/basic/vampire/vassal
	/// TRUE for the mark the vassal's household and allies see, FALSE for the one every other vampire and vassal sees.
	var/household

/datum/atom_hud/alternate_appearance/basic/vampire/vassal/New(key, image/I, datum/antagonist/vampire/master, household)
	src.household = household
	return ..(key, I, master)

/datum/atom_hud/alternate_appearance/basic/vampire/vassal/mobShouldSee(mob/target)
	if((target.mind in master.household_minds()) || master.is_household_ally(target))
		return household
	return !household && HAS_MIND_TRAIT(target, TRAIT_VAMPIRE_ALIGNED)
