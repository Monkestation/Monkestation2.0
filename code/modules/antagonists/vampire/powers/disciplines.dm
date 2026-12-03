/datum/discipline
	///Name of this Discipline.
	var/name = "ERROR"
	///Text description of this Discipline.
	var/discipline_explanation = "ERROR"

	///Icon for this Discipline
	var/icon_state = "error"

	/// Powers granted at each level, keyed 1 to 5. A level missing from here can't be reached.
	var/alist/level_abilities

	/// The power a master can teach their vassal on the rack. Null means this one can't be taught.
	var/datum/action/cooldown/vampire/vassal_power = null
	/// What a favorite vassal learns instead of `vassal_power`, once we know this discipline at level 2.
	var/datum/action/cooldown/vampire/favorite_vassal_power = null

	// Backend shit
	///What level the user has in this Discipline. In case we want to add persistant effects to having a discipline.
	var/level = 1
	///The mob that owns and is using this Discipline.
	var/mob/living/carbon/human/owner
	/// The owner's vampire datum
	var/datum/antagonist/vampire/vampiredatum_discipline

/// The power the rack can teach `vassal` from this discipline, if any.
/datum/discipline/proc/vassal_power_for(datum/antagonist/vassal/vassal)
	if(vassal.favorite && favorite_vassal_power && level >= 3)
		return favorite_vassal_power
	return vassal_power

/datum/discipline/Destroy()
	vampiredatum_discipline = null
	owner = null
	return ..()

/**
 * Needs to be called after we have been created and assigned to a vampire.
 */
/datum/discipline/proc/assigned_to_owner(mob/living/carbon/carbon_owner)
	owner = carbon_owner
	vampiredatum_discipline = IS_VAMPIRE(carbon_owner)

// 0 is null, and false is also null, which is 0. So, we gotta use 1 as the starting point that doesn't have any abilities.
// Yes this means all levels everywhere else do not match up with this.
// You know, null kind of exists so we can tell if there is no data vs it being a 0. Just a thought, lummox.
// You can also give it a string "current" and it'll return the current set!
/datum/discipline/proc/get_abilities_with_level(what_level)
	if(what_level == "current")
		what_level = level

	if(what_level == "next")
		what_level = level + 1

	return level_abilities[what_level - 1]

/// Can't go over 5 even if you define more
/datum/discipline/proc/level_up(datum/antagonist/vampire/vampiredatum)
	if(level >= 6)	// it's six cuz 1 is null, yadda yadda
		level = 6
		return FALSE
	else
		level++
		return TRUE
