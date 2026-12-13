/**
 * Helper proc for adding a power
**/
/datum/antagonist/vampire/proc/grant_power(datum/action/cooldown/vampire/power)
	for(var/datum/action/cooldown/vampire/current_powers as anything in powers)
		if(current_powers.type == power.type)
			return FALSE
	powers += power

	power.Grant(owner.current)
	log_vampire_power("[key_name(owner.current)] has purchased: [power].")
	update_static_data_for_all_viewers()
	return TRUE

/**
 * Helper proc for removing a power
**/
/datum/antagonist/vampire/proc/remove_power(datum/action/cooldown/vampire/power)
	if(power.currently_active)
		power.deactivate_power()
	powers -= power
	power.Remove(owner.current)
	update_static_data_for_all_viewers()

/**
 * Offers the vampire the option to thicken their blood if they've reached their vitae goal.
 * Called when the vampire sleeps in a coffin.
**/
/datum/antagonist/vampire/proc/rank_up_if_goal()
	while(vitae_goal_progress >= current_vitae_goal)
		if(!rank_up(1))
			return

/**
 * Increase our unspent vampire levels by one and try to rank up if inside a coffin
 * Called when sleeping in a coffin, and admin abuse
**/
/datum/antagonist/vampire/proc/rank_up(levels, ignore_reqs = FALSE, increase_goal = TRUE)
	if(QDELETED(owner) || QDELETED(owner.current))
		return FALSE

	if(vitae_goal_progress < current_vitae_goal && !ignore_reqs)
		to_chat(owner.current, span_notice("You have not drunk enough blood to advance. Fulfill your vitae goal before resting in your coffin."))
		return FALSE

	vampire_level_unspent += levels
	for(var/limb_slot, current_limb in affected_limbs)
		var/obj/item/bodypart/limb = current_limb
		if(QDELETED(limb) || !(limb_slot in BODY_ZONES_LIMBS))
			continue
		// This affects the hitting power of regular unarmed attacks and Brawn.
		limb.unarmed_damage_low += extra_damage_per_rank
		limb.unarmed_damage_high += extra_damage_per_rank

	if(!my_clan)
		to_chat(owner.current, span_notice("Your blood thickens with an unspent Rank. Join a clan to unlock its disciplines."))
		return FALSE

	to_chat(owner, span_notice("<i>Your blood thickens! You have gained an unspent Rank to advance your disciplines.</i>"))

	if(!ignore_reqs)
		vitae_goal_progress = max(vitae_goal_progress - current_vitae_goal, 0)
	/* else
		vitae_goal_progress = 0 */
	if(increase_goal)
		current_vitae_goal += VITAE_GOAL_STANDARD

	return TRUE

/**
 * Decrease the unspent vampire levels by one. Only for admins
**/
/datum/antagonist/vampire/proc/rank_down()
	vampire_level_unspent--

/datum/antagonist/vampire/proc/remove_nondefault_powers(return_levels = FALSE)
	for(var/datum/action/cooldown/vampire/power as anything in powers)
		if(power.special_flags & VAMPIRE_DEFAULT_POWER)
			continue
		remove_power(power)
		if(return_levels)
			vampire_level_unspent++

/**
 * Disables all Torpor exclusive powers, if forced is TRUE, disable all powers
**/
/datum/antagonist/vampire/proc/disable_all_powers(forced = FALSE)
	for(var/datum/action/cooldown/vampire/power as anything in powers)
		if(forced || ((power.vampire_check_flags & BP_CANT_USE_IN_TORPOR) && HAS_TRAIT(owner.current, TRAIT_TORPOR)))
			if(power.currently_active)
				power.deactivate_power()

/**
 * Check if we have a stake in our heart
**/
/datum/antagonist/vampire/proc/check_if_staked()
	var/obj/item/bodypart/chosen_bodypart = owner.current?.get_bodypart(BODY_ZONE_CHEST)
	if(locate(/obj/item/stake) in chosen_bodypart?.embedded_objects)
		return TRUE
	return FALSE
/**
 * ##adjust_humanity(count, silent)
 *
 * Adds the specified amount of humanity to the vampire
 * Checks to make sure it doesn't exceed 10,
 * Checks to make sure it doesn't go under 0,
 * Adds the blush of life power at 9 or above
 */
/datum/antagonist/vampire/proc/adjust_humanity(count, silent = FALSE)
	if(my_clan)
		count *= my_clan.humanity_change_mult

	// No-op if nothing to change
	if(count == 0)
		return FALSE

	// If trying to add but already at max, there's nothing to do
	if(count > 0 && humanity >= 10)
		return FALSE

	// Same for removing
	if(count < 0 && humanity <= 0)
		return FALSE

	var/temp_humanity = humanity + count

	var/power_given = FALSE
	var/power_removed = FALSE

	// Are we adding or removing?
	if(count > 0)
		// We are adding
		if(temp_humanity >= VAMPIRE_LOW_HUMANITY && !(locate(/datum/action/cooldown/vampire/blush_of_life) in powers))
			// Grant_power might fail, so we need to check if it actually got granted
			var/was_granted = grant_power(new /datum/action/cooldown/vampire/blush_of_life)
			if(was_granted)
				power_given = TRUE

		// Only run this code if there is an actual increase in humanity. Also don't run it if we wanna be silent.
		if(humanity < temp_humanity && !silent)
			owner.current.playsound_local(null, 'sound/effects/vampires/humanity_gain.ogg', 50, TRUE, pressure_affected = FALSE)
			if(power_given)
				to_chat(owner.current, span_notice("You cling closer to mortal life. You can once again feign it with Blush of Life!"))
			else
				to_chat(owner.current, span_notice("A flicker of warmth returns to you. Your humanity has risen."))
	else
		// We are removing
		if(temp_humanity < VAMPIRE_LOW_HUMANITY)
			for(var/datum/action/cooldown/vampire/blush_of_life/power in powers)
				remove_power(power)
				power_removed = TRUE

		// Only run this code if there is an actual decrease in humanity
		if(humanity > temp_humanity && !silent)
			owner.current.playsound_local(null, 'sound/effects/vampires/humanity_loss.ogg', 50, TRUE, pressure_affected = FALSE)
			if(power_removed)
				to_chat(owner.current, span_userdanger("The Beast pulls you further from mortal life. You have lost Blush of Life!"))
			else
				to_chat(owner.current, span_warning("Something mortal slips away from you. Your humanity has fallen."))

	// Clamp to valid range, we are so sane we might see the face of god
	if(temp_humanity > 10)
		temp_humanity = 10
	if(temp_humanity < 0)
		temp_humanity = 0

	humanity = temp_humanity
	return TRUE

/// Bacon wanted a signal
/datum/antagonist/vampire/proc/on_track_humanity_gain_signal(datum/source, type, subject)
	SIGNAL_HANDLER
	return track_humanity_gain_progress(type, subject)

/// Signal handler for when the vampire pets an animal
/datum/antagonist/vampire/proc/on_pet_animal(datum/source, mob/living/pet)
	SIGNAL_HANDLER
	return track_humanity_gain_progress(HUMANITY_PETTING_TYPE, pet)

/// Signal handler for when the vampire hugs a carbon
/datum/antagonist/vampire/proc/on_hug_carbon(datum/source, mob/living/carbon/hugged)
	SIGNAL_HANDLER
	if(!hugged.client) // Only count hugs with real players for humanity
		return
	return track_humanity_gain_progress(HUMANITY_HUGGING_TYPE, hugged)

/// Signal handler for when the vampire appraises art
/datum/antagonist/vampire/proc/on_appraise_art(datum/source, atom/art_piece)
	SIGNAL_HANDLER
	return track_humanity_gain_progress(HUMANITY_ART_TYPE, art_piece)

/**
 * ##track_humanity_gain_progress(type, subject)
 *
 * Adds the specified subject to the tracking lists and handles all the other stuff related to it.
 * When a defined threshold is met, hands out humanity as appropriate and stops tracking.
 * Ideally this can be expanded on easily by just defining a new threshold and tracking list in the datum and defines respectively.
 * We return TRUE if it successfully added to tracked, and FALSE if it was already tracked or failed for some other reason.
 */
/datum/antagonist/vampire/proc/track_humanity_gain_progress(type, subject)
	// placeholders to populate // I dunno why this works btw, i thought i made a mistake but it worked anyways.
	var/list/tracking_list = null
	var/goal = null

	if(humanity >= 10) // Don't add anything if we're already at max.
		return

	// map all the placeholders to the correct type, get the list for easier handling
	switch(type)
		if(HUMANITY_HUGGING_TYPE)
			tracking_list = humanity_trackgain_hugged
			goal = humanity_hugging_goal
		if(HUMANITY_PETTING_TYPE)
			tracking_list = humanity_trackgain_petted
			goal = humanity_petting_goal
		if(HUMANITY_ART_TYPE)
			tracking_list = humanity_trackgain_art
			goal = humanity_art_goal
		else
			return FALSE // Cheeky check for type built in? Tsunami you genius!

	if(isatom(subject))
		var/atom/atom_subject = subject
		if(atom_subject.flags_1 & HOLOGRAM_1) // doesn't count!!
			return FALSE

	// track the weakref, not the actual reference
	subject = WEAKREF(subject)

	// already tracked?
	if(subject in tracking_list)
		return FALSE

	// Update the corresponding list
	switch(type)
		if(HUMANITY_HUGGING_TYPE)
			humanity_trackgain_hugged += subject
		if(HUMANITY_PETTING_TYPE)
			humanity_trackgain_petted += subject
		if(HUMANITY_ART_TYPE)
			humanity_trackgain_art += subject

	if(length(tracking_list) >= goal)
		// set the corresponding gained flag and award humanity
		switch(type)
			if(HUMANITY_HUGGING_TYPE)
				humanity_hugging_goal *= 2
			if(HUMANITY_PETTING_TYPE)
				humanity_petting_goal *= 2
			if(HUMANITY_ART_TYPE)
				humanity_art_goal *= 2
		adjust_humanity(1)

	return TRUE

/datum/antagonist/vampire/proc/get_rank_string()
	switch(vampire_level)
		if(0 to 3)
			return "Fledgling"
		if(4 to 7)
			return "Neonate"
		if(8 to 11)
			return "Ancilla"
		if(12 to 24)
			return "Elder"
		if(25 to INFINITY)
			return "Methuselah"

/datum/antagonist/vampire/proc/get_clan_description(datum/vampire_clan/clan_type)
	var/static/list/clan_previews = init_subtypes_w_path_keys(/datum/vampire_clan)
	var/datum/vampire_clan/clan = clan_previews[clan_type]
	var/list/discipline_names = list()
	for(var/datum/discipline/discipline_type as anything in clan.discipline_types)
		discipline_names += span_tooltip(discipline_type::discipline_explanation, discipline_type::name)
	var/disciplines = span_tooltip("Disciplines are the supernatural gifts of the vampiric curse. Spend Ranks to advance them and unlock new powers.", "Disciplines")
	return "[clan.join_description]\n<b>[disciplines]:</b> [jointext(discipline_names, ", ")]"

/// Checks to see if an entity counts as a mortal who would notice a vampire doing something supernatural
/datum/antagonist/vampire/proc/is_mortal_witness(mob/living/watcher, recursion = 1)
	/// List of "weirdo" antags who don't count as mortals due to also being supernaturals or supernatural-adjacent.
	var/static/list/weirdo_antags = list(
		/datum/antagonist/changeling,
		/datum/antagonist/darkspawn,
		/datum/antagonist/heretic,
		/datum/antagonist/heretic_monster,
		/datum/antagonist/nightmare,
		/datum/antagonist/thrall_darkspawn,
		/datum/antagonist/wizard,
		/datum/antagonist/wizard_minion,
	)

	if(!isliving(watcher) || QDELING(watcher))
		return FALSE
	if(!watcher.mind || !watcher.client || watcher.client.is_afk())
		return FALSE
	if(HAS_MIND_TRAIT(watcher, TRAIT_VAMPIRE_ALIGNED))
		return FALSE
	if((FACTION_VAMPIRE in watcher.faction) || (REF(owner.current) in watcher.faction))
		return FALSE
	if(watcher.mind.has_antag_datum_in_list(weirdo_antags))
		return FALSE
	if(isanimal_or_basicmob(watcher) || HAS_TRAIT(watcher, TRAIT_GHOST_CRITTER))
		return FALSE
	if(watcher.stat != CONSCIOUS || HAS_TRAIT(watcher, TRAIT_RESTRAINED))
		return FALSE
	if(is_jaunting(watcher) || HAS_TRAIT(watcher, TRAIT_MOVE_VENTCRAWLING))
		return FALSE
	if(watcher.is_blind() || watcher.is_nearsighted_currently())
		return FALSE
	if(HAS_SILICON_ACCESS(watcher))
		return FALSE
	if(watcher in owner.current?.get_all_linked_holoparasites())
		return FALSE
	if(recursion > 0)
		var/mob/living/master = watcher.mind.enslaved_to?.resolve()
		if(master)
			return .(master, recursion - 1)
	return TRUE

/**
 * Called when a Vampire reaches Final Death
 * Releases all Vassals.
 */
/datum/antagonist/vampire/proc/free_all_vassals()
	for(var/datum/antagonist/vassal/all_vassals in vassals)
		all_vassals.owner.remove_antag_datum(/datum/antagonist/vassal)
	free_thralls()

/datum/antagonist/vampire/proc/free_thralls()
	for(var/datum/antagonist/vampire_thrall/thrall in thralls)
		thrall.owner.remove_antag_datum(/datum/antagonist/vampire_thrall)

/datum/status_effect/silver_cuffed
	id = "silver cuffed"
	alert_type = null
	processing_speed = STATUS_EFFECT_NORMAL_PROCESS
	remove_on_fullheal = TRUE

/datum/status_effect/silver_cuffed/on_apply()
	if(!iscarbon(owner))
		return FALSE
	return TRUE

/datum/status_effect/silver_cuffed/tick(seconds_between_ticks)
	var/mob/living/carbon/carbon_owner = owner
	if(!istype(carbon_owner.handcuffed, /obj/item/restraints/handcuffs/silver))
		qdel(src)

/// Cached max vassal cap, to prevent it from ever going down
GLOBAL_VAR_INIT(highest_vassal_cap, 1)

/proc/max_vampire_vassals()
	var/total_players = SSgamemode.get_correct_popcount()
	switch(total_players)
		if(1 to 20)
			. = 1
		if(21 to 30)
			. = 3
		else
			. = 4

	GLOB.highest_vassal_cap = max(GLOB.highest_vassal_cap, .)
	return GLOB.highest_vassal_cap
