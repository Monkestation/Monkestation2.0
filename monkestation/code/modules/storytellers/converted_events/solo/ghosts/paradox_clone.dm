/datum/round_event_control/antagonist/from_ghosts/paradox_clone
	name = "Paradox Clone"
	tags = list(TAG_OUTSIDER_ANTAG, TAG_SPOOKY, TAG_TARGETED)
	typepath = /datum/round_event/antagonist/ghost/paradox_clone
	antag_flag = ROLE_PARADOX_CLONE
	track = EVENT_TRACK_MAJOR
	antag_datum = /datum/antagonist/paradox_clone
	enemy_roles = list(
		JOB_CAPTAIN,
		JOB_DETECTIVE,
		JOB_HEAD_OF_SECURITY,
		JOB_SECURITY_OFFICER,
		JOB_SECURITY_ASSISTANT,
		JOB_BRIG_PHYSICIAN,
	)
	maximum_antags = 1
	required_enemies = 2
	weight = 6
	max_occurrences = 2
	prompted_picking = TRUE

/datum/round_event/antagonist/ghost/paradox_clone
	var/mob/living/carbon/human/clone_victim
	var/mob/living/carbon/human/new_human

/datum/round_event/antagonist/ghost/paradox_clone/setup()
	var/turf/warp_turf = find_maintenance_spawn(TRUE, FALSE)
	if(!warp_turf)
		return
	var/datum/round_event_control/antagonist/cast_control = control
	antag_count = cast_control.get_antag_amount()
	antag_flag = cast_control.antag_flag
	antag_datum = cast_control.antag_datum
	restricted_roles = cast_control.restricted_roles
	prompted_picking = cast_control.prompted_picking
	var/list/candidates = cast_control.get_candidates()

	var/mob/living/carbon/human/prompt_victim = find_original() // Only really shows up on localhosts
	if(!prompt_victim)
		message_admins("Paradox Clone aborted: no living crew member with a client to copy.")
		return

	if(prompted_picking)
		candidates = SSpolling.poll_ghost_candidates(
			"Would you like to be a paradox clone of [prompt_victim.real_name], the [prompt_victim.dna.species.name] [prompt_victim.mind.assigned_role.title]?",
			check_jobban = ROLE_PARADOX_CLONE,
			poll_time = 20 SECONDS,
			alert_pic = /datum/antagonist/paradox_clone,
			role_name_text = "paradox clone",
			chat_text_border_icon = /datum/antagonist/paradox_clone,
		)

	for(var/mob/candidate as anything in pick_ghost_antags(candidates, antag_count))
		if(!candidate.mind)
			candidate.mind = new /datum/mind(candidate.key)

		clone_victim = is_valid_original(prompt_victim) ? prompt_victim : find_original()
		prompt_victim = null
		if(!clone_victim)
			continue
		new_human = duplicate_object(clone_victim, warp_turf)
		if(new_human.loc != warp_turf)
			new_human.forceMove(warp_turf)
		new_human.PossessByPlayer(candidate.ckey)
		new_human.mind.special_role = antag_flag
		new_human.mind.restricted_roles = restricted_roles
		setup_minds += new_human.mind
	setup = TRUE


/datum/round_event/antagonist/ghost/paradox_clone/add_datum_to_mind(datum/mind/antag_mind)
	var/datum/antagonist/paradox_clone/new_datum = antag_mind.add_antag_datum(/datum/antagonist/paradox_clone)
	new_datum.original_ref = WEAKREF(clone_victim.mind)
	new_datum.setup_clone()
	playsound(new_human, 'sound/items/weapons/zapbang.ogg', 30, TRUE)
	new /obj/item/storage/toolbox/mechanical(new_human.loc) //so they dont get stuck in maints

	message_admins("[ADMIN_LOOKUPFLW(new_human)] has been made into a Paradox Clone by the midround ruleset.")
	new_human.log_message("was spawned as a Paradox Clone of [key_name(new_human)] by the midround ruleset.", LOG_GAME)


/**
 * Trims through GLOB.player_list and finds a target
 * Returns a single human victim, if none is possible then returns null.
 */
/datum/round_event/antagonist/ghost/paradox_clone/proc/find_original()
	var/list/possible_targets = list()

	for(var/mob/living/carbon/human/player in GLOB.player_list)
		if(!is_valid_original(player))
			continue
		possible_targets += player

	if(possible_targets.len)
		return pick(possible_targets)
	return FALSE

/datum/round_event/antagonist/ghost/paradox_clone/proc/is_valid_original(mob/living/carbon/human/player)
	if(QDELETED(player) || !player.client || !player.mind || player.stat)
		return FALSE
	return !!(player.mind.assigned_role.job_flags & JOB_CREW_MEMBER)
