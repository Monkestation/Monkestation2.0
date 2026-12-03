/datum/vampire_clan/ventrue
	name = CLAN_VENTRUE
	description = "The Ventrue have long been one of the proudest lines of vampires. Their members work hard to maintain a reputation for honor, genteel behavior, and leadership.\n\n\
		A sense of noblesse oblige has long pervaded the clan, accompanied by the genuine belief that the Ventrue know what is best for everyone.\n\n\
		They not only consider themselves the oldest clan, but see themselves as the enforcers of tradition and the rightful leaders of Kindred society."
	join_icon_state = "ventrue"
	blood_drink_type = VAMPIRE_DRINK_SNOBBY
	default_humanity = 9
	joinable_clan = TRUE
	join_description = "The de facto sovereigns of the Camarilla. Styling themselves as kings and patrons, they expect obedience and refuse to feed from lesser creatures. Only the blood of one department's crew will deepen their power."
	discipline_types = list(
		/datum/discipline/presence,
		/datum/discipline/dominate,
		/datum/discipline/fortitude,
	)
	/// The department whose blood counts toward rank, picked when the clan is joined.
	var/prey_department
	var/static/list/possible_departments = list(
		"engineering" = DEPARTMENT_BITFLAG_ENGINEERING,
		"medical" = DEPARTMENT_BITFLAG_MEDICAL,
		"science" = DEPARTMENT_BITFLAG_SCIENCE,
		"cargo" = DEPARTMENT_BITFLAG_CARGO,
		"service" = DEPARTMENT_BITFLAG_SERVICE,
	)

/datum/vampire_clan/ventrue/New(datum/antagonist/vampire/owner_datum)
	// picked before the parent runs, since it pushes the description to the UI
	var/list/staffed_departments = list()
	for(var/mob/living/carbon/human/crew in GLOB.alive_mob_list)
		var/datum/mind/crew_mind = crew.mind
		if(!crew_mind?.assigned_role || crew_mind.assigned_role.faction != FACTION_STATION || HAS_MIND_TRAIT(crew, TRAIT_VAMPIRE_ALIGNED))
			continue
		for(var/department, department_flag in possible_departments)
			if(crew_mind.assigned_role.departments_bitflags & department_flag)
				staffed_departments |= department
	prey_department = pick(length(staffed_departments) ? staffed_departments : possible_departments)
	description += "\n\nOnly the blood of [prey_department] crew will deepen your power."
	rank_blood_warning = "This blood will sustain you, but only the blood of [prey_department] crew will help you grow."
	. = ..()
	to_chat(vampiredatum.owner.current, span_notice("Only the blood of [prey_department] crew will deepen your power."))

/datum/vampire_clan/ventrue/apply_favorite_effects(mob/living/body)
	ADD_TRAIT(body, TRAIT_VAMPIRE_OBEDIENT, REF(src))

/datum/vampire_clan/ventrue/remove_favorite_effects(mob/living/body)
	REMOVE_TRAIT(body, TRAIT_VAMPIRE_OBEDIENT, REF(src))

/datum/vampire_clan/ventrue/blood_counts_toward_rank(mob/living/target)
	return target.mind?.assigned_role?.departments_bitflags & possible_departments[prey_department]
