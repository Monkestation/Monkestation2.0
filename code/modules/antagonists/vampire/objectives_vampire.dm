/datum/objective/vampire
	martyr_compatible = TRUE

/datum/objective/vampire/New()
	update_explanation_text()
	return ..()

//////////////////////////////////////////////////////////////////////////////////////
//	//						   EGO OBJECTIVES 									//	//
//////////////////////////////////////////////////////////////////////////////////////
/datum/objective/vampire/ego
	name = "Dominion"
	explanation_text = "You crave power, the authority to rule:"

//////////////////////////////////////////////////       Haven
////////////////////////////////////////////////////////////////////

/datum/objective/vampire/ego/vassals
	name = "Vassalize Mortals"

/datum/objective/vampire/ego/vassals/New()
	target_amount = min(rand(1, 3), max_vampire_vassals())
	return ..()

/datum/objective/vampire/ego/vassals/update_explanation_text()
	. = ..()
	explanation_text = "[initial(explanation_text)] Vassalize [target_amount] mortal\s by sharing your blood with them, and ensure they survive the shift."

// WIN CONDITIONS?
/datum/objective/vampire/ego/vassals/check_completion()
	var/datum/antagonist/vampire/vampire_datum = owner.has_antag_datum(/datum/antagonist/vampire)
	return vampire_datum?.count_vassals(only_living = TRUE) >= target_amount


////////////////////////////////////////////////// Department Vassal
////////////////////////////////////////////////////////////////////

/datum/objective/vampire/ego/department_vassal
	name = "Bind a Department"

	///The selected department we have to vassalize.
	var/target_department
	///List of all departments that can be selected for the objective.
	var/static/list/possible_departments = list(
		"engineering" = DEPARTMENT_BITFLAG_ENGINEERING,
		"medical" = DEPARTMENT_BITFLAG_MEDICAL,
		"science" = DEPARTMENT_BITFLAG_SCIENCE,
		"cargo" = DEPARTMENT_BITFLAG_CARGO,
		"service" = DEPARTMENT_BITFLAG_SERVICE,
	)

/datum/objective/vampire/ego/department_vassal/New()
	target_amount = 1
	return ..()

/datum/objective/vampire/ego/department_vassal/update_explanation_text()
	explanation_text = "[initial(explanation_text)] Convert a crew member from the [target_department] department into your vassal."
	return ..()

/// Picks a department with at least 2 living crew we could actually vassalize. Returns FALSE if none qualify.
/datum/objective/vampire/ego/department_vassal/proc/pick_department()
	var/list/candidates_per_department = list()
	for(var/mob/living/carbon/crew in GLOB.alive_player_list)
		var/datum/job/crew_job = crew.mind?.assigned_role
		if(!crew_job || crew.mind == owner)
			continue
		if(HAS_TRAIT(crew, TRAIT_MINDSHIELD) || HAS_MIND_TRAIT(crew, TRAIT_UNCONVERTABLE))
			continue
		for(var/department, department_flag in possible_departments)
			if(crew_job.departments_bitflags & department_flag)
				candidates_per_department[department]++

	var/list/viable_departments = list()
	for(var/department, candidate_amt in candidates_per_department)
		if(candidate_amt >= 2)
			viable_departments += department
	if(!length(viable_departments))
		return FALSE

	target_department = pick(viable_departments)
	update_explanation_text()
	return TRUE

/datum/objective/vampire/ego/department_vassal/proc/get_vassal_occupations()
	var/datum/antagonist/vampire/vampire_datum = owner.has_antag_datum(/datum/antagonist/vampire)
	var/list/all_vassal_jobs = list()
	for(var/datum/antagonist/vassal/vassal_datum in vampire_datum?.vassals)
		var/datum/mind/vassal_mind = vassal_datum.owner
		if(vassal_mind)
			all_vassal_jobs += get_id_job(vassal_mind.current) || vassal_mind.assigned_role
	return all_vassal_jobs

/// The job on the vassal's own ID card. A job change at the HoP only touches the card, the mind keeps the job they joined as.
/datum/objective/vampire/ego/department_vassal/proc/get_id_job(mob/living/vassal)
	if(!isliving(vassal))
		return null
	var/obj/item/card/id/id_card = vassal.get_idcard(hand_first = FALSE)
	if(id_card?.registered_name != vassal.real_name)
		return null
	return astype(id_card.trim, /datum/id_trim/job)?.job

/datum/objective/vampire/ego/department_vassal/check_completion()
	var/list/vassal_jobs = get_vassal_occupations()
	var/converted_count = 0
	for(var/datum/job/checked_job in vassal_jobs)
		if(checked_job.departments_bitflags & possible_departments[target_department])
			converted_count++
	if(converted_count >= target_amount)
		return TRUE
	return FALSE


//////////////////////////////////////////////////    Big Places
////////////////////////////////////////////////////////////////////

/datum/objective/vampire/ego/bigplaces
	name = "Ascend the Ranks"

/datum/objective/vampire/ego/bigplaces/update_explanation_text()
	. = ..()
	explanation_text = "[initial(explanation_text)] Feed and grow your strength until you reach at least Rank 8 by the end of the shift."

// WIN CONDITIONS?
/datum/objective/vampire/ego/bigplaces/check_completion()
	var/datum/antagonist/vampire/vampire_datum = owner.has_antag_datum(/datum/antagonist/vampire)
	if(!vampire_datum)
		return FALSE

	if(vampire_datum.vampire_level + vampire_datum.vampire_level_unspent >= 8)
		return TRUE

	return FALSE


//////////////////////////////////////////////////////////////////////////////////////
//	//						 HEDONISM OBJECTIVES 								//	//
//////////////////////////////////////////////////////////////////////////////////////

/datum/objective/vampire/hedonism
	name = "Hunger"
	explanation_text = "You crave depravity, to indulge your thirst on the mortals:"


//////////////////////////////////////////////////     Gourmand
////////////////////////////////////////////////////////////////////

/datum/objective/vampire/hedonism/gourmand
	name = "Gorge"

/datum/objective/vampire/hedonism/gourmand/New()
	target_amount = rand(500, 1000) // This is blood, not vitae.
	return ..()

/datum/objective/vampire/hedonism/gourmand/update_explanation_text()
	. = ..()
	explanation_text = "[initial(explanation_text)] Consume at least [target_amount] units of blood."

/datum/objective/vampire/hedonism/gourmand/check_completion()
	var/datum/antagonist/vampire/vampiredatum = owner.has_antag_datum(/datum/antagonist/vampire)
	if(!vampiredatum)
		return FALSE
	var/stolen_blood = vampiredatum.total_blood_drank
	if(stolen_blood >= target_amount)
		return TRUE
	return FALSE

//////////////////////////////////////////////////     Thirster
////////////////////////////////////////////////////////////////////

/datum/objective/vampire/hedonism/thirster
	name = "Complete Drain"
	// no check_completion, we just manually set `completed` in feed.

/datum/objective/vampire/hedonism/thirster/update_explanation_text()
	. = ..()
	explanation_text = "[initial(explanation_text)] Drain a mortal completely, letting their lifeblood become your sustenance and their body fall cold and spent."

//////////////////////////////////////////////////////////////////////////////////////
//////////////////////////////       MISC       //////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////////

/datum/objective/survive/vampire
	name = "Endure"
	explanation_text = "Avoid Final Death at all costs."

/**
 * Vassal
 */
/datum/objective/vampire/vassal
	name = "Serve Master"
	explanation_text = "You crave the blood of your master! Obey and protect them at all costs!"

/datum/objective/vampire/vassal/check_completion()
	var/datum/antagonist/vassal/vassal_datum = owner.has_antag_datum(/datum/antagonist/vassal)
	return vassal_datum.master?.owner?.current?.stat != DEAD

/datum/objective/vampire/thrall
	name = "Serve Regnant"
	explanation_text = "Your regnant holds your blood. Obey and protect them, until the bond is broken."

/datum/objective/vampire/thrall/check_completion()
	var/datum/antagonist/vampire_thrall/thrall_datum = owner.has_antag_datum(/datum/antagonist/vampire_thrall)
	return thrall_datum?.regnant?.owner?.current?.stat != DEAD
