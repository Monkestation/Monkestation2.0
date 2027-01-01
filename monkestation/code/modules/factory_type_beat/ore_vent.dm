#define ARTIFACT_ROLL_CHANCE 7
#define MINERAL_TYPE_OPTIONS_RANDOM 4
#define MINERALS_PER_BOULDER 3
#define MAX_MINERAL_PICK_ATTEMPTS 10
#define ORE_VENT_MOB_LEASH_RANGE 7
/// Time shaved off an active ore vent's defense countdown for each defending mob killed.
#define ORE_VENT_KILL_TIME_BONUS (3 SECONDS)
/// Breather before the next spawn when players clear all active defenders early.
#define ORE_VENT_CLEAR_SPAWN_DELAY (3 SECONDS)

/obj/structure/ore_vent
	name = "ore vent"
	desc = "An ore vent, brimming with underground ore. Scan with an advanced mining scanner to start extracting ore from it."
	icon = 'monkestation/code/modules/factory_type_beat/icons/terrain.dmi'
	icon_state = "ore_vent"
	base_icon_state = "ore_vent"
	move_resist = MOVE_FORCE_EXTREMELY_STRONG
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF //This thing will take a beating.
	anchored = TRUE
	density = TRUE
	can_buckle = TRUE

	/// Has this vent been tapped to produce boulders? Cannot be untapped.
	var/tapped = FALSE
	/// Has this vent been scanned by a mining scanner? Cannot be scanned again. Adds ores to the vent's description.
	var/discovered = FALSE
	/// Is this type of vent exempt from the map's vent budget/limit? Think the free iron/glass vent or boss vents. This also causes it to not roll for random mineral breakdown.
	var/unique_vent = FALSE
	/// Does this vent spawn a node drone when tapped? Currently unique to boss vents so try not to VV it.
	var/spawn_drone_on_tap = TRUE
	/// A weighted list of what minerals are contained in this vent, with weight determining how likely each mineral is to be picked in produced boulders.
	var/list/mineral_breakdown = list()
	/// What size boulders does this vent produce?
	var/boulder_size = BOULDER_SIZE_SMALL
	/// Reference to this ore vent's NODE drone, to track wave success.
	var/mob/living/basic/node_drone/node = null //this path is a placeholder.
	/// String containing the formatted list of ores that this vent can produce, and who first discovered this vent.
	var/ore_string = ""
	/// Associated list of vent size weights to pick from.
	var/list/ore_vent_options = list(
		LARGE_VENT_TYPE = 3,
		MEDIUM_VENT_TYPE = 5,
		SMALL_VENT_TYPE = 7,
	)
	/// How long the node drone must stay latched on to finish tapping this vent.
	var/wave_timer = WAVE_DURATION_SMALL
	/// Visual indicator for wave defense progress.
	var/obj/effect/world_progressbar/progress_bar
	/// Active timer id while counting down, or "tl=<deciseconds>" while paused.
	var/vent_timer = null

	/// What string do we use to warn the player about the excavation event?
	var/excavation_warning = "Are you ready to excavate this ore vent?"
		/// A list of mobs that can be spawned by this vent during a wave defense event.
	var/list/defending_mobs = list(
		/mob/living/basic/mining/goliath,
		/mob/living/basic/mining/legion/spawner_made,
		/mob/living/basic/mining/watcher,
		/mob/living/basic/mining/lobstrosity/lava,
		/mob/living/basic/mining/brimdemon,
		/mob/living/basic/mining/bileworm,
	)
	///What items can be used to scan a vent?
	var/static/list/scanning_equipment = list(
		/obj/item/t_scanner/adv_mining_scanner,
		/obj/item/mining_scanner,
	)

	/// Turf above us that we're currently tracking, stored in case of movement jank
	var/turf/tracked_turf = null
	/// Visual overlay for our vent tap
	var/obj/effect/abstract/vent_visual = null
	/// Underlay visual for when we turn transparent
	var/obj/effect/abstract/top_bit = null
	/// Are we currently hiding our top half because someone is above us?
	var/trimmed = FALSE
	/// Power flags we provide for our network
	var/network_power_flags = CANDELA_NETWORK_POWERED
	/// Is this vent being boosted by a Candela network?
	var/boosted = FALSE

	/// What base icon_state do we use for this vent's boulders?
	var/boulder_icon_state = "boulder"
	/// Percent chance that this vent will produce an artifact boulder.
	var/artifact_chance = ARTIFACT_ROLL_CHANCE
	/// We use a cooldown to prevent the wave defense from being started multiple times.
	COOLDOWN_DECLARE(wave_cooldown)
	/// We use a cooldown to prevent players from tapping boulders rapidly from vents.
	COOLDOWN_DECLARE(manual_vent_cooldown)

/obj/structure/ore_vent/Initialize(mapload)
	if(mapload)
		generate_description()
	register_context()
	if(!unique_vent)
		SSore_generation.possible_vents += src
	boulder_icon_state = pick(
		"boulder",
		"rock",
		"stone",
	)
	if(tapped)
		SSore_generation.processed_vents += src
		become_tapped()

	RegisterSignal(src, COMSIG_SPAWNER_SPAWNED_DEFAULT, PROC_REF(anti_cheese))
	RegisterSignal(src, COMSIG_SPAWNER_SPAWNED, PROC_REF(log_mob_spawned))
	AddElement(/datum/element/give_turf_traits, string_list(list(TRAIT_NO_TERRAFORM)))
	set_turf_tracking()
	return ..()

/obj/structure/ore_vent/Destroy()
	QDEL_NULL(progress_bar)
	if(!isnull(vent_timer))
		if(!istext(vent_timer))
			deltimer(vent_timer)
		vent_timer = null
	QDEL_NULL(vent_visual)
	QDEL_NULL(top_bit)
	if(tracked_turf)
		UnregisterSignal(tracked_turf, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_EXITED))
		tracked_turf = null
	SSore_generation.possible_vents -= src
	node = null
	if(tapped)
		SSore_generation.processed_vents -= src
	return ..()

/obj/structure/ore_vent/proc/update_progress_bar()
	var/time_remaining = wave_time_remaining()
	if(tapped || isnull(time_remaining) || isnull(wave_timer) || wave_timer == 0)
		QDEL_NULL(progress_bar)
		return
	if(QDELETED(progress_bar))
		progress_bar = new(null, src, 1, src, "border", null, "prog_bar", FALSE, "#6699FF", "#FFEE8C", "#FF0033", null, TRUE, -1)
	progress_bar.update(1 - (time_remaining / wave_timer))

/obj/structure/ore_vent/attackby(obj/item/attacking_item, mob/user, list/modifiers, list/attack_modifiers)
	. = ..()
	if(.)
		return TRUE
	if(!is_type_in_list(attacking_item, scanning_equipment))
		return TRUE
	if(tapped)
		balloon_alert_to_viewers("vent tapped!")
		return TRUE
	scan_and_confirm(user)
	return TRUE

/obj/structure/ore_vent/attack_robot(mob/living/user)
	. = ..()
	if(.)
		return TRUE
	if(!Adjacent(user))
		return TRUE
	if(tapped)
		balloon_alert_to_viewers("vent tapped!")
		return TRUE
	scan_and_confirm(user)
	return TRUE

/obj/structure/ore_vent/attack_hand(mob/living/user, list/modifiers)
	. = ..()
	if(.)
		return
	if(!HAS_TRAIT(user, TRAIT_BOULDER_BREAKER))
		return
	if(!discovered)
		to_chat(user, span_notice("You can't quite find the weakpoint of [src]... Perhaps it needs to be scanned first?"))
		return
	to_chat(user, span_notice("You start striking [src] with your golem's fist, attempting to dredge up a boulder..."))
	for(var/i in 1 to 3)
		if(!do_after(user, boulder_size * 1 SECONDS, src))
			return
		user.apply_damage(10, STAMINA)
		playsound(src, 'sound/items/weapons/genhit.ogg', 50, TRUE)
	produce_boulder(TRUE)
	visible_message(span_notice("You've successfully produced a boulder! Boy are your arms tired."))

/obj/structure/ore_vent/attack_basic_mob(mob/user, list/modifiers)
	. = ..()
	if(HAS_TRAIT(user, TRAIT_BOULDER_BREAKER))
		produce_boulder(TRUE)
		return TRUE

/obj/structure/ore_vent/is_buckle_possible(mob/living/target, force, check_loc)
	. = ..()
	if(tapped)
		return FALSE
	if(istype(target, /mob/living/basic/node_drone))
		return TRUE

/obj/structure/ore_vent/examine(mob/user)
	. = ..()
	if(discovered)
		switch(boulder_size)
			if(BOULDER_SIZE_SMALL)
				. += span_notice("This vent produces [span_bold("small")] boulders containing [ore_string]")
			if(BOULDER_SIZE_MEDIUM)
				. += span_notice("This vent produces [span_bold("medium")] boulders containing [ore_string]")
			if(BOULDER_SIZE_LARGE)
				. += span_notice("This vent produces [span_bold("large")] boulders containing [ore_string]")
	else
		. += span_notice("This vent can be scanned with a [span_bold("Mining Scanner")].")
	if(artifact_chance)
		. += span_notice("This vent has a low chance to produce an [span_bold("artifact boulder.")] These may contain rare minerals or strange artifacts.")

/obj/structure/ore_vent/add_context(atom/source, list/context, obj/item/held_item, mob/living/user)
	if(is_type_in_list(held_item, scanning_equipment))
		context[SCREENTIP_CONTEXT_LMB] = "Scan vent"
		return CONTEXTUAL_SCREENTIP_SET

/**
 * This proc is called when the ore vent is initialized, in order to determine what minerals boulders it spawns can contain.
 * The materials available are determined by SSore_generation.ore_vent_minerals, which is a list of all minerals that can be contained in ore vents for a given cave generation.
 * As a result, minerals use a weighted list as seen by ore_vent_minerals_lavaland, which is then copied to ore_vent_minerals.
 * Once a material is picked from the weighted list, it's removed from ore_vent_minerals, so that it can't be picked again and provided its own internal weight used when assigning minerals to boulders spawned by this vent.
 * May also be called after the fact, as seen in SSore_generation's initialize, to add more minerals to an existing vent.
 *
 * The above applies only when spawning in at mapload, otherwise we pick randomly from ore_vent_minerals_lavaland.
 *
 * @params new_minerals How many minerals should be added to this vent? Defaults to MINERAL_TYPE_OPTIONS_RANDOM, which is 4.
 * @params map_loading Is this vent being spawned in at mapload? If so, we use the ore_generation subsystem's ore_vent_minerals list to pick minerals. Otherwise, we pick randomly from ore_vent_minerals_lavaland.
 */
/obj/structure/ore_vent/proc/generate_mineral_breakdown(new_minerals = MINERAL_TYPE_OPTIONS_RANDOM, map_loading = FALSE)
	if(new_minerals < 1)
		CRASH("generate_mineral_breakdown called with new_minerals < 1.")

	//should have enough minerals for the vent during round start
	var/list/available_minerals = SSore_generation.ore_vent_minerals
	if(map_loading && available_minerals.len < new_minerals)
		CRASH("No minerals left to pick from! We may have spawned too many ore vents in init, or the map config in seedRuins may not have enough resources for the mineral budget.")

	var/list/datum/material/picked_minerals = list()
	for(var/_ in 1 to new_minerals)
		var/datum/material/mineral

		//pick an unique mineral but try only MAX_MINERAL_PICK_ATTEMPTS times before giving up else we could be stuck here forever
		var/attempts = 0
		do
			mineral = length(mineral_breakdown) ? pick_weight(mineral_breakdown) : null
			if(map_loading)
				if(!mineral || !available_minerals.Find(mineral))
					mineral = pick(available_minerals)
			else
				mineral = mineral || pick_weight(GLOB.ore_vent_minerals_lavaland)
			attempts += 1
		while(attempts < MAX_MINERAL_PICK_ATTEMPTS && picked_minerals.Find(mineral))

		//register the picked mineral, removing it from the round start available minerals if nessassary
		if(map_loading)
			available_minerals -= mineral
		picked_minerals |= mineral

	//assign random weights to picked minerals
	mineral_breakdown.Cut()
	for(var/datum/material/mineral as anything in picked_minerals)
		mineral_breakdown[mineral] = rand(1, new_minerals)

/**
 * Returns the quantity of mineral sheets in each ore vent's boulder contents roll.
 * First roll can produce the most ore, with subsequent rolls scaling lower logarithmically.
 * Inversely scales with ore_floor, so that the first roll is the largest, and subsequent rolls are smaller.
 * (1 -> from 16 to 7 sheets of materials, and 3 -> from 8 to 6 sheets of materials on a small vent)
 * This also means a large boulder can highroll a boulder with a full stack of 50 sheets of material.
 * @params ore_floor The number of minerals already rolled. Used to scale the logarithmic function.
 */
/obj/structure/ore_vent/proc/ore_quantity_function(ore_floor, ore_per_size = SHEET_MATERIAL_AMOUNT)
	return ore_per_size * max(round(boulder_size * (log(rand(1 + ore_floor, 4 + ore_floor)) ** -1)), 1)

/**
 * This confirms that the user wants to start the wave defense event, and that they can start it.
 */
/obj/structure/ore_vent/proc/pre_wave_defense(mob/user, spawn_drone = TRUE, mech_scan = FALSE)
	if(tgui_alert(user, excavation_warning, "Begin defending ore vent?", list("Yes", "No")) != "Yes")
		return FALSE
	if(!COOLDOWN_FINISHED(src, wave_cooldown) || QDELETED(src))
		return FALSE
	COOLDOWN_START(src, wave_cooldown, INFINITY)
	//This is where we start spitting out mobs.
	Shake(duration = 3 SECONDS)
	if(QDELETED(src))
		return FALSE
	if(spawn_drone)
		node = new /mob/living/basic/node_drone(loc)
		node.arrive(src)
		RegisterSignals(node, list(COMSIG_QDELETING, COMSIG_LIVING_DEATH), PROC_REF(handle_wave_conclusion))

	add_shared_particles(/particles/smoke/ash)
	for(var/i in 1 to 5) // Clears the surroundings of the ore vent before starting wave defense.
		if(QDELETED(src))
			return FALSE
		for(var/turf/rock in oview(i, src))
			if(istype(rock, /turf/closed/mineral)) //Solid wall checks: Mine out the wall, but start skipping more as we move farther away.
				if(prob((i * 15) - 25))
					continue
				var/turf/closed/mineral/drillable = rock
				drillable.gets_drilled(user, FALSE)
				if(prob(15))
					new /obj/effect/decal/cleanable/rubble(rock) // Only throw rubble when we actually mine something, and not all the time.
				continue //skip the rest of the checks

			if(istype(rock, /turf/open/misc/asteroid) && prob(10)) // Open rock floors: make rubble decals occasionally.
				new /obj/effect/decal/cleanable/rubble(rock)
				continue

			if(istype(rock, /turf/open/lava)) // Lava turfs, skip as we get farther away, otherwise produce a boulder and make it a platform, lasting the whole wave.
				if(prob((i * 15) - 35)) // We want to skip these less than the mining walls, since lava is more common to deal with.
					continue

				var/obj/item/boulder/produced = produce_boulder(FALSE)
				var/obj/structure/lattice/catwalk/boulder/platform = produced.create_platform(rock, null, wave_timer + 15 SECONDS)

				if(!platform || !QDELETED(produced))
					qdel(produced)
					continue
				platform.alpha = 0
				platform.pixel_z = -16
				animate(platform, alpha = 255, time = 2 SECONDS, pixel_z = 0, easing = QUAD_EASING|EASE_OUT)
		sleep(0.6 SECONDS)
	if(spawn_drone && (QDELETED(node) || node.stat == DEAD))
		return FALSE
	return TRUE

/**
 * Starts the wave defense event, which will spawn a number of lavaland mobs based on the size of the ore vent.
 * Called after the vent has been tapped by a scanning device.
 * Mobs keep spawning until the node drone holds onto the vent for wave_timer.
 */
/obj/structure/ore_vent/proc/start_wave_defense()
	AddComponent(\
		/datum/component/spawner, \
		spawn_types = defending_mobs, \
		spawn_time = (10 SECONDS + (5 SECONDS * (boulder_size / 5))), \
		max_spawned = 10, \
		max_spawn_per_attempt = round(boulder_size / 5), \
		max_spawn_types_per_attempt = 2, \
		spawn_text = "emerges to assault", \
		spawn_distance = 4, \
		spawn_distance_exclude = 3, \
		initial_spawn_delay = 6 SECONDS, \
		spawner_logic = SPAWN_CONTINUOUS_BEHAVIOR, \
		effect = /obj/effect/temp_visual/dust_cloud, \
		sound_effect = 'sound/effects/node_drilling.ogg', \
		spawn_windup = 0.9 SECONDS, \
		linked_mob = node, \
		clear_spawn_time = ORE_VENT_CLEAR_SPAWN_DELAY, \
	)
	COOLDOWN_START(src, wave_cooldown, INFINITY)
	vent_timer = "tl=[wave_timer]"
	node?.ai_controller?.reset_ai_status()
	node?.start_unbuckled_timeout()
	update_appearance(UPDATE_ICON_STATE)
	update_progress_bar()

/**
 * Called when the wave defense event ends, after the countdown finishes or the drone dies/abandons the vent.
 *
 * If the node drone survived the full countdown, the ore vent is tapped and begins generating boulders.
 * Otherwise, the vent resets so the defense can be reattempted.
 */
/obj/structure/ore_vent/proc/handle_wave_conclusion(datum/source)
	SIGNAL_HANDLER

	QDEL_NULL(progress_bar)
	qdel(GetComponent(/datum/component/spawner))
	remove_shared_particles(/particles/smoke/ash)

	var/remaining_time = wave_time_remaining()
	if(!isnull(vent_timer))
		if(!istext(vent_timer))
			deltimer(vent_timer)
		vent_timer = null

	//happens in COMSIG_QDELETING / COMSIG_LIVING_DEATH
	if(QDELETED(node) || node.stat == DEAD)
		initiate_wave_loss(loss_message = "\the [src] creaks and groans as the mining attempt fails, and the vent closes back up.")
		return

	if(remaining_time > 0)
		initiate_wave_loss(loss_message = "The [node] couldn't hold onto the [src], and the vent closes back up!")
		return

	initiate_wave_win()

/// Pauses or resumes the countdown timer when the node drone latches onto or unlatches from the vent.
/obj/structure/ore_vent/proc/pause_resume_wave(start)
	var/timeleft = wave_time_remaining()
	if(isnull(timeleft))
		return
	if(start && istext(vent_timer) && findtext(vent_timer, "tl=", 1, 4))
		vent_timer = addtimer(CALLBACK(src, PROC_REF(handle_wave_conclusion)), timeleft, TIMER_STOPPABLE)
	else if(!start && !istext(vent_timer) && timeleft(vent_timer))
		deltimer(vent_timer)
		vent_timer = "tl=[timeleft]"
	update_progress_bar()

/// Returns deciseconds remaining in the wave defense, whether active or paused.
/obj/structure/ore_vent/proc/wave_time_remaining()
	if(isnull(vent_timer))
		return null
	if(istext(vent_timer))
		if(findtext(vent_timer, "tl=", 1, 4))
			return text2num(copytext(vent_timer, 4))
		return null
	return timeleft(vent_timer)

/// Shaves deciseconds off the active or paused wave countdown (e.g. when a defending mob is killed).
/obj/structure/ore_vent/proc/advance_wave_timer(amount)
	if(tapped || isnull(vent_timer))
		return
	var/timeleft = wave_time_remaining()
	if(isnull(timeleft))
		return
	var/new_timeleft = max(0, timeleft - amount)
	if(!istext(vent_timer))
		deltimer(vent_timer)
		if(new_timeleft <= 0)
			vent_timer = null
			handle_wave_conclusion()
			return
		vent_timer = addtimer(CALLBACK(src, PROC_REF(handle_wave_conclusion)), new_timeleft, TIMER_STOPPABLE)
	else
		// While paused (drone unlatched), leave a tiny sliver so the drone still has to re-latch to finish.
		vent_timer = "tl=[max(1, new_timeleft)]"
	update_progress_bar()
	node?.update_appearance(UPDATE_OVERLAYS)

/**
 * Handles reseting our ore vent to its original state so we can start over
 */
/obj/structure/ore_vent/proc/initiate_wave_loss(loss_message)
	visible_message(span_danger(loss_message))
	playsound(src, 'sound/effects/rock/rock_break.ogg', 50)
	update_appearance(UPDATE_ICON_STATE)
	reset_drone(success = FALSE)
	COOLDOWN_RESET(src, wave_cooldown)

/**
 * Handles winning the event, gives everyone a payout and start boulder production
 */
/obj/structure/ore_vent/proc/initiate_wave_win(forced = FALSE)
	become_tapped() //The Node Drone has survived the wave defense, and the ore vent is tapped.
	SSore_generation.processed_vents += src
	if(!forced)
		log_game("Ore vent [key_name_and_tag(src)] was tapped")
		SSblackbox.record_feedback("tally", "ore_vent_completed", 1, type)
		balloon_alert_to_viewers("vent tapped!")
	playsound(node, 'sound/effects/node_victory.ogg', 40, TRUE)
	qdel(GetComponent(/datum/component/gps))
	reset_drone(success = TRUE)
	COOLDOWN_RESET(src, wave_cooldown)

	if(forced)
		return

	for(var/mob/living/miner in range(7, src)) //Give the miners who are near the vent points and xp.
		SEND_SIGNAL(miner, COMSIG_LIVING_ON_VENT_WIN, src)
		var/obj/item/card/id/user_id_card = miner.get_idcard(TRUE)
		if(miner.stat <= SOFT_CRIT)
			miner.mind?.adjust_experience(/datum/skill/mining, MINING_SKILL_BOULDER_SIZE_XP * boulder_size)
		if(!user_id_card)
			continue
		var/point_reward_val = (MINER_POINT_MULTIPLIER * boulder_size) - MINER_POINT_MULTIPLIER // We remove the base value of discovering the vent
		if(user_id_card.registered_account)
			user_id_card.registered_account.mining_points += point_reward_val
			user_id_card.registered_account.bank_card_talk("You have been awarded [point_reward_val] mining points for your efforts.")
			GLOB.lavaland_points_generated += point_reward_val

/**
 * Sends our node back to base and cleans up after the reference
 */
/obj/structure/ore_vent/proc/reset_drone(success = TRUE)
	if(isnull(node))
		return
	UnregisterSignal(node, list(COMSIG_QDELETING, COMSIG_LIVING_DEATH))
	if(!QDELETED(node) && node.stat != DEAD)
		node.pre_escape(success = success)
	node = null

/obj/structure/ore_vent/proc/add_tapped_visual()
	if (vent_visual)
		vis_contents |= vent_visual
		return

	vent_visual = new(src)
	vent_visual.icon = 'monkestation/code/modules/factory_type_beat/icons/terrain.dmi'
	vent_visual.icon_state = "well"
	vent_visual.layer = ABOVE_MOB_LAYER
	vent_visual.vis_flags = VIS_INHERIT_PLANE | VIS_INHERIT_ID
	vent_visual.overlays += emissive_appearance('monkestation/code/modules/factory_type_beat/icons/terrain.dmi', "well_e", src, alpha = 192)
	vis_contents += vent_visual

/obj/structure/ore_vent/update_icon_state()
	if (tapped)
		icon_state = "[base_icon_state]_active"
	else
		icon_state = base_icon_state
	if (trimmed)
		icon_state = "[icon_state]_trimmed"
	return ..()

/obj/structure/ore_vent/Moved(atom/old_loc, movement_dir, forced, list/old_locs, momentum_change)
	. = ..()
	set_turf_tracking()

/// Update the turf which we track for mobs entering/exiting
/obj/structure/ore_vent/proc/set_turf_tracking()
	if (tracked_turf)
		UnregisterSignal(tracked_turf, list(COMSIG_ATOM_ENTERED, COMSIG_ATOM_EXITED))

	tracked_turf = locate(x, y + 1, z)
	if (!isnull(tracked_turf))
		RegisterSignal(tracked_turf, COMSIG_ATOM_ENTERED, PROC_REF(on_entered))
		RegisterSignal(tracked_turf, COMSIG_ATOM_EXITED, PROC_REF(on_exited))

/obj/structure/ore_vent/proc/on_entered(atom/source, atom/movable/entered)
	SIGNAL_HANDLER

	if (!isliving(entered))
		return

	if (!trimmed)
		trim_vent()

/obj/structure/ore_vent/proc/on_exited(atom/source, atom/movable/exited, direction)
	SIGNAL_HANDLER

	if (!isliving(exited) || !isnull(locate(/mob/living) in tracked_turf))
		return

	if (trimmed)
		untrim_vent()

/// Turn the top part of the vent transparent and clickthrough
/obj/structure/ore_vent/proc/trim_vent()
	trimmed = TRUE
	update_appearance(UPDATE_ICON_STATE)

	if (vent_visual)
		vent_visual.vis_flags &= ~VIS_INHERIT_ID
		vent_visual.mouse_opacity = MOUSE_OPACITY_TRANSPARENT

	if (!top_bit)
		top_bit = new(src)
		top_bit.icon = 'monkestation/code/modules/factory_type_beat/icons/terrain.dmi'
		// Because its transparent we can't just underlay the full thing
		top_bit.icon_state = "[base_icon_state][tapped ? "_active" : ""]_trimmed_top"
		top_bit.layer = ABOVE_MOB_LAYER
		top_bit.vis_flags = VIS_INHERIT_PLANE | VIS_INHERIT_LAYER | VIS_UNDERLAY
		top_bit.mouse_opacity = MOUSE_OPACITY_TRANSPARENT

	vis_contents |= top_bit
	animate(src, 0.5 SECONDS, alpha = 128)

/// Revert the transparency of the top half of the vent
/obj/structure/ore_vent/proc/untrim_vent()
	trimmed = FALSE
	update_appearance(UPDATE_ICON_STATE)

	if (vent_visual)
		vent_visual.mouse_opacity = MOUSE_OPACITY_ICON
		vent_visual.vis_flags |= VIS_INHERIT_ID

	if (top_bit)
		vis_contents -= top_bit

	animate(src, 0.5 SECONDS, alpha = 255)

/**
 * Called when the ore vent is tapped by a scanning device.
 * Gives a readout of the ores available in the vent that gets added to the description,
 * then asks the user if they want to start wave defense if it's already been discovered.
 * @params user The user who tapped the vent.
 * @params scan_only If TRUE, the vent will only scan, and not prompt to start wave defense. Used by the mech mineral scanner.
 */
/obj/structure/ore_vent/proc/scan_and_confirm(mob/living/user, scan_only = FALSE)
	if(tapped)
		balloon_alert_to_viewers("vent already tapped!")
		return
	if(!COOLDOWN_FINISHED(src, wave_cooldown) || !isnull(vent_timer))
		balloon_alert_to_viewers("protect the node drone!")
		return
	if(!discovered)
		if(DOING_INTERACTION_WITH_TARGET(user, src))
			balloon_alert(user, "already scanning!")
			return
		balloon_alert(user, "scanning...")
		playsound(src, 'sound/items/timer.ogg', 30, TRUE)
		if(!do_after(user, 4 SECONDS, target = src) || discovered) // Prevent multiple scan rewards
			return
		discovered = TRUE
		balloon_alert(user, "vent scanned!")
		generate_description(user)
		AddComponent(/datum/component/gps, name)
		var/obj/item/card/id/user_id_card = user.get_idcard(TRUE)
		if(isnull(user_id_card))
			return
		user_id_card.registered_account.mining_points += (MINER_POINT_MULTIPLIER)
		user_id_card.registered_account.bank_card_talk("You've been awarded [MINER_POINT_MULTIPLIER] mining points for discovery of an ore vent.")
		GLOB.lavaland_points_generated += (MINER_POINT_MULTIPLIER)
		return

	if(scan_only) //Placed here to allow rewards
		return
	if(!pre_wave_defense(user, spawn_drone = spawn_drone_on_tap))
		return
	start_wave_defense()

/**
 * Generates a description of the ore vent to ore_string, based on the minerals contained within it.
 * Ore_string is passed to examine().
 */
/obj/structure/ore_vent/proc/generate_description(mob/user)
	ore_string = ""
	var/list/mineral_names = list()
	for(var/datum/material/resource as anything in mineral_breakdown)
		mineral_names += initial(resource.name)
	ore_string = "[english_list(mineral_names)]."
	if(user)
		ore_string += "\nThis vent was first discovered by [user]."

/**
 * Adds floating temp_visual overlays to the vent, showcasing what minerals are contained within it.
 * If undiscovered, adds a single overlay with the icon_state "unknown".
 */
/obj/structure/ore_vent/proc/add_mineral_overlays()
	if(length(mineral_breakdown) && !discovered)
		var/atom/movable/flick_visual/visual = flick_overlay_view(mutable_appearance('monkestation/code/modules/factory_type_beat/icons/vent_overlays.dmi', "unknown"), 4.5 SECONDS)
		animate(visual, alpha = 0, time = 4.5 SECONDS, easing = CIRCULAR_EASING|EASE_IN)
		return

	for(var/datum/material/selected_mat as anything in mineral_breakdown)
		var/atom/movable/flick_visual/visual = flick_overlay_view(mutable_appearance('monkestation/code/modules/factory_type_beat/icons/vent_overlays.dmi', selected_mat.name), 4.5 SECONDS)
		animate(visual, alpha = 0, time = 4.5 SECONDS, easing = CIRCULAR_EASING|EASE_IN)

	if(artifact_chance)
		var/atom/movable/flick_visual/rare = flick_overlay_view(mutable_appearance('monkestation/code/modules/factory_type_beat/icons/vent_overlays.dmi', "rare_ore"), 4.5 SECONDS)
		animate(rare, alpha = 0, time = 4.5 SECONDS, easing = CIRCULAR_EASING|EASE_IN)

/**
 * Here is where we handle producing a new boulder, based on the qualities of this ore vent.
 * Returns the boulder produced.
 * @params apply_cooldown Should we apply a cooldown to producing boulders? Default's false, used by manual boulder production (goldgrubs, golems, etc).
 */
/obj/structure/ore_vent/proc/produce_boulder(apply_cooldown = FALSE)
	RETURN_TYPE(/obj/item/boulder)

	//cooldown applies only for manual processing by hand
	if(apply_cooldown && !COOLDOWN_FINISHED(src, manual_vent_cooldown))
		return

	//produce the boulder
	var/obj/item/boulder/new_rock
	if(prob(artifact_chance))
		var/picked_artifact = pick(typesof(/obj/item/boulder/artifact))
		new_rock = new picked_artifact(loc)
	else
		new_rock = new /obj/item/boulder(loc)
	Shake(duration = 1.5 SECONDS)

	//decorate the boulder with materials
	var/list/mats_list = new_rock.custom_materials?.Copy() || list()
	for(var/iteration in 1 to MINERALS_PER_BOULDER)
		var/datum/material/material = pick_weight(mineral_breakdown)
		mats_list[material] += ore_quantity_function(iteration, SHEET_MATERIAL_AMOUNT * (boosted ? BOULDER_MAT_MULT_BOOSTED : 1))
	new_rock.set_custom_materials(mats_list)

	//set size & durability
	new_rock.boulder_size = boulder_size
	new_rock.durability = rand(2, boulder_size) //randomize durability a bit for some flavor.
	new_rock.boulder_string = boulder_icon_state

	switch(boulder_size)
		if(BOULDER_SIZE_SMALL)
			new_rock.platform_lifespan = PLATFORM_LIFE_SMALL
		if(BOULDER_SIZE_MEDIUM)
			new_rock.platform_lifespan = PLATFORM_LIFE_MEDIUM
		if(BOULDER_SIZE_LARGE)
			new_rock.platform_lifespan = PLATFORM_LIFE_LARGE

	new_rock.update_appearance(UPDATE_ICON_STATE)

	//start the cooldown & return the boulder
	if(apply_cooldown)
		COOLDOWN_START(src, manual_vent_cooldown, 10 SECONDS)
	return new_rock

/**
 * When the ore vent cannot spawn a mob due to being blocked from all sides, we cause some MILD, MILD explosions.
 * Explosion matches a gibtonite light explosion, as a way to clear neartby solid structures, with a high likelyhood of breaking the NODE drone.
 */
/obj/structure/ore_vent/proc/anti_cheese()
	explosion(src, heavy_impact_range = 1, light_impact_range = 3, flame_range = 0, flash_range = 0, adminlog = FALSE)

/**
 * Handle logging for mobs spawned
 */
/obj/structure/ore_vent/proc/log_mob_spawned(datum/source, mob/living/created)
	SIGNAL_HANDLER
	log_game("Ore vent [key_name_and_tag(src)] spawned the following mob: [key_name_and_tag(created)]")
	SSblackbox.record_feedback("tally", "ore_vent_mobs_spawned", 1, created.type)
	created.AddComponent(/datum/component/leash, owner = src, distance = ORE_VENT_MOB_LEASH_RANGE, silent = TRUE)
	RegisterSignal(created, COMSIG_LIVING_DEATH, PROC_REF(log_mob_killed))

/**
 * Handle logging for mobs killed
 */
/obj/structure/ore_vent/proc/log_mob_killed(mob/living/killed, gibbed)
	SIGNAL_HANDLER
	UnregisterSignal(killed, COMSIG_LIVING_DEATH)
	qdel(killed.GetComponent(/datum/component/leash))
	log_game("Vent-spawned mob [key_name_and_tag(killed)] was killed")
	SSblackbox.record_feedback("tally", "ore_vent_mobs_killed", 1, killed.type)
	advance_wave_timer(ORE_VENT_KILL_TIME_BONUS)
/**
 * The part of initialization and the ore_generation subsystem's setup that assigns the size of an ore_vent and it's boulders.
 * @param random: Used for random sized boulders, and the standard (pre 9-6-2025) behavior.
 * @param force_size: An override we use for map_generation, when we know what size boulder we need from this ore vent already. Use the standard ore_vent size defines.
 */
/obj/structure/ore_vent/proc/vent_size_setup(random = FALSE, force_size, map_loading)
	var/string_boulder_size

	if(force_size)
		string_boulder_size = force_size

	else if(random)
		string_boulder_size = pick_weight(ore_vent_options)

	name = "[string_boulder_size] ore vent"
	switch(string_boulder_size)
		if(LARGE_VENT_TYPE)
			boulder_size = BOULDER_SIZE_LARGE
			wave_timer = WAVE_DURATION_LARGE
			if(map_loading)
				GLOB.ore_vent_sizes["large"] += 1
		if(MEDIUM_VENT_TYPE)
			boulder_size = BOULDER_SIZE_MEDIUM
			wave_timer = WAVE_DURATION_MEDIUM
			if(map_loading)
				GLOB.ore_vent_sizes["medium"] += 1
		if(SMALL_VENT_TYPE)
			boulder_size = BOULDER_SIZE_SMALL
			wave_timer = WAVE_DURATION_SMALL
			if(map_loading)
				GLOB.ore_vent_sizes["small"] += 1
		else
			boulder_size = BOULDER_SIZE_SMALL //Might as well set a default value
			wave_timer = WAVE_DURATION_SMALL
			name = initial(name)

/obj/structure/ore_vent/proc/become_tapped()
	tapped = TRUE
	RegisterSignal(src, COMSIG_CANDELA_NODE_NETWORK_CHANGED, PROC_REF(on_network_changed))
	AddComponent(/datum/component/candela_node, new /datum/mining_beacon_network(), connection_pixel_x = base_pixel_w, connection_pixel_y = base_pixel_z + 36, power_flags = network_power_flags, fulton_point = TRUE)
	update_appearance(UPDATE_ICON_STATE)
	add_tapped_visual()

/obj/structure/ore_vent/proc/on_network_changed(datum/source, datum/mining_beacon_network/old_network, datum/mining_beacon_network/new_network)
	SIGNAL_HANDLER

	if (old_network)
		UnregisterSignal(old_network, COMSIG_CANDELA_NETWORK_POWER_CHANGED)
	on_power_changed(old_state = old_network?.powered, new_state = new_network?.powered)
	if (new_network)
		RegisterSignal(new_network, COMSIG_CANDELA_NETWORK_POWER_CHANGED, PROC_REF(on_power_changed))

/obj/structure/ore_vent/proc/on_power_changed(datum/source, old_state, new_state)
	SIGNAL_HANDLER

	boosted = !!(new_state & CANDELA_NETWORK_BOOSTED)

//comes with the station, and is already tapped.
/obj/structure/ore_vent/starter_resources
	name = "active ore vent"
	desc = "An ore vent, brimming with underground ore. It's already supplying the station with iron and glass."
	tapped = TRUE
	discovered = TRUE
	unique_vent = TRUE
	boulder_size = BOULDER_SIZE_SMALL
	mineral_breakdown = list(
		/datum/material/iron = 1,
		/datum/material/glass = 1,
	)
	network_power_flags = CANDELA_NETWORK_POWERED | CANDELA_NETWORK_BOOSTED

/obj/structure/ore_vent/starter_resources/Initialize(mapload)
	. = ..()
	generate_description()

/obj/structure/ore_vent/random
	// Todo: determine if we need a boulder_size default thats unique from the override performed in vent_size_setup.

/obj/structure/ore_vent/random/Initialize(mapload)
	. = ..()
	if(mapload && !SSore_generation.vent_distribution_complete)
		return
	if(!unique_vent)
		generate_mineral_breakdown(map_loading = FALSE)
		generate_description()
	vent_size_setup(random = TRUE)

/obj/structure/ore_vent/random/icebox //The one that shows up on the top level of icebox
	icon_state = "ore_vent_ice"
	base_icon_state = "ore_vent_ice"
	defending_mobs = list(
		/mob/living/basic/mining/lobstrosity,
		/mob/living/basic/mining/legion/snow/spawner_made,
		/mob/living/basic/mining/polarbear,
		/mob/living/basic/mining/wolf,
	)
	ore_vent_options = list(
		SMALL_VENT_TYPE = 1,
	)

/obj/structure/ore_vent/random/icebox/lower
	defending_mobs = list(
		/mob/living/basic/mining/ice_whelp,
		/mob/living/basic/mining/lobstrosity,
		/mob/living/basic/mining/legion/snow/spawner_made,
		/mob/living/basic/mining/ice_demon,
		/mob/living/basic/mining/polarbear,
		/mob/living/basic/mining/wolf,
	)
	ore_vent_options = list(
		SMALL_VENT_TYPE = 3,
		MEDIUM_VENT_TYPE = 5,
		LARGE_VENT_TYPE = 7,
	)

/obj/structure/ore_vent/boss
	name = "menacing ore vent"
	desc = "An ore vent, brimming with underground ore. This one has an evil aura about it. Better be careful."
	unique_vent = TRUE
	spawn_drone_on_tap = FALSE
	boulder_size = BOULDER_SIZE_LARGE
	mineral_breakdown = list( // All the riches of the world, eeny meeny boulder room.
		/datum/material/iron = 10,
		/datum/material/glass = 10,
		/datum/material/plasma = 10,
		/datum/material/titanium = 10,
		/datum/material/silver = 10,
		/datum/material/gold = 10,
		/datum/material/diamond = 1,
		/datum/material/uranium = 10,
		/datum/material/bluespace = 1,
		/datum/material/plastic = 10,
	)
	defending_mobs = list(
		/mob/living/simple_animal/hostile/megafauna/bubblegum,
		/mob/living/simple_animal/hostile/megafauna/dragon,
		/mob/living/simple_animal/hostile/megafauna/colossus,
	)
	excavation_warning = "Something big is nearby. Are you ABSOLUTELY ready to excavate this ore vent? A NODE drone will be deployed after threat is neutralized."
	/// What boss do we want to spawn?
	var/summoned_boss = null

/obj/structure/ore_vent/boss/Initialize(mapload)
	. = ..()
	if(!summoned_boss)
		summoned_boss = pick(defending_mobs)

/obj/structure/ore_vent/boss/Destroy()
	summoned_boss = null
	return ..()

/obj/structure/ore_vent/boss/examine(mob/user)
	. = ..()
	var/boss_hint = get_boss_examine()
	if(boss_hint)
		. += span_notice(boss_hint)

/// Returns the examine hint describing the boss currently queued for this vent.
/obj/structure/ore_vent/boss/proc/get_boss_examine()
	var/boss_string = ""
	switch(summoned_boss)
		if(/mob/living/simple_animal/hostile/megafauna/bubblegum)
			boss_string = "A giant fleshbound beast"
		if(/mob/living/simple_animal/hostile/megafauna/dragon)
			boss_string = "Sharp teeth and scales"
		if(/mob/living/simple_animal/hostile/megafauna/colossus)
			boss_string = "A giant, armored behemoth"
		if(/mob/living/simple_animal/hostile/megafauna/demonic_frost_miner)
			boss_string = "A bloody drillmark"
		if(/mob/living/simple_animal/hostile/megafauna/wendigo/noportal)
			boss_string = "A chilling skull"
	if(!boss_string)
		return null
	return "[boss_string] is etched onto the side of the vent."

/obj/structure/ore_vent/boss/start_wave_defense()
	// Completely override the normal wave defense, and just spawn the boss.
	var/mob/living/boss = new summoned_boss(loc)
	if(istype(boss, /mob/living/simple_animal/hostile/megafauna/wendigo)) //MONKESTATION EDIT
		var/mob/living/simple_animal/hostile/megafauna/wendigo/noportal = boss
		noportal.make_portal = FALSE
	RegisterSignal(boss, COMSIG_LIVING_DEATH, PROC_REF(handle_wave_conclusion))
	SSblackbox.record_feedback("tally", "ore_vent_mobs_spawned", 1, summoned_boss)
	if(istype(boss, /mob/living/simple_animal/hostile/megafauna))
		var/mob/living/simple_animal/hostile/megafauna/megafauna = boss
		megafauna.say(megafauna.summon_line, language = /datum/language/common, forced = "summon line")

/obj/structure/ore_vent/boss/handle_wave_conclusion(datum/source)
	if(source && source != src)
		UnregisterSignal(source, COMSIG_LIVING_DEATH)
	node = new /mob/living/basic/node_drone(loc) //We're spawning the vent after the boss dies, so the player can just focus on the boss.
	node.attached_vent = src
	SSblackbox.record_feedback("tally", "ore_vent_mobs_killed", 1, summoned_boss)
	COOLDOWN_RESET(src, wave_cooldown)
	return ..()

/obj/structure/ore_vent/boss/icebox
	icon_state = "ore_vent_ice"
	base_icon_state = "ore_vent_ice"
	defending_mobs = list(
		/mob/living/simple_animal/hostile/megafauna/demonic_frost_miner,
		/mob/living/simple_animal/hostile/megafauna/wendigo/noportal,
		/mob/living/simple_animal/hostile/megafauna/colossus,
	)

/// Repeatable boss ore vent that produces a fixed number of boulders before resetting and rotating to a new boss.
/obj/structure/ore_vent/boss/repeatable
	name = "swirling oxide pool"
	desc = "A deep mineral pool laden with massive oxide chunks. This one has an evil aura about it. Better be careful."
	mineral_breakdown = list( // All the riches of the world, eeny meeny boulder room.
		/datum/material/iron = 1,
		/datum/material/glass = 1,
		/datum/material/plasma = 1,
		/datum/material/titanium = 1,
		/datum/material/silver = 1,
		/datum/material/gold = 1,
		/datum/material/diamond = 1,
		/datum/material/uranium = 1,
		/datum/material/bluespace = 1,
		/datum/material/plastic = 1,
	)
	defending_mobs = list(
		/mob/living/simple_animal/hostile/megafauna/dragon,
		/mob/living/simple_animal/hostile/megafauna/colossus,
	)
	summoned_boss = /mob/living/simple_animal/hostile/megafauna/dragon
	/// Boulders remaining before this pool untaps and rotates its boss (roughly 1/minute).
	var/boulder_bounty = 40
	/// How many nodules this pool has completed.
	var/clear_tally = 0
	/// Whether resetting this pool rerolls its mineral breakdown.
	var/new_ore_cycle = FALSE
	/// Number of distinct minerals to roll on reset when new_ore_cycle is enabled.
	var/ore_cycle_count = 4

/obj/structure/ore_vent/boss/repeatable/examine(mob/user)
	. = ..()
	if(tapped)
		. += span_notice("The current nodule holds [boulder_bounty] chunks worth of ore.")
	else
		. += span_notice("The vent holds a nodule breakable into [boulder_bounty] ore chunks.")
	if(clear_tally >= 1)
		. += span_notice("This vent has hauled up [clear_tally] different nodule types.")

/obj/structure/ore_vent/boss/repeatable/get_boss_examine()
	var/boss_string = ""
	switch(summoned_boss)
		if(/mob/living/simple_animal/hostile/megafauna/dragon)
			boss_string = "oily, flames dancing along the edges"
		if(/mob/living/simple_animal/hostile/megafauna/colossus)
			boss_string = "reflective, the mirror image glaring with judgement"
		if(/mob/living/simple_animal/hostile/megafauna/demonic_frost_miner)
			boss_string = "frozen over with bloodened ice"
		if(/mob/living/simple_animal/hostile/megafauna/wendigo/noportal)
			boss_string = "clear, showing a skull just below"
		if(/mob/living/basic/boss/blood_drunk_miner/hunter)
			boss_string = "frothing with blood and scented of alcohol"
		if(/mob/living/basic/boss/blood_drunk_miner/doom)
			boss_string = "swirling angrily and frothing with rage"
		if(/mob/living/simple_animal/hostile/asteroid/elite/broodmother)
			boss_string = "clear, showing a pit of tendrils and worms beneath"
		if(/mob/living/simple_animal/hostile/asteroid/elite/herald)
			boss_string = "reflective, insidious laughter echoing beneath"
		if(/mob/living/simple_animal/hostile/asteroid/elite/legionnaire)
			boss_string = "clear, a bonfire of bones burning beneath"
		if(/mob/living/simple_animal/hostile/asteroid/elite/pandora)
			boss_string = "rippling calmly in odd geometric patterns"
	if(!boss_string)
		return null
	return "The surface of the mineral pool is [boss_string]."

/obj/structure/ore_vent/boss/repeatable/produce_boulder(apply_cooldown = FALSE)
	. = ..()
	if(!. || !tapped)
		return
	boulder_bounty -= 1
	if(boulder_bounty <= 0)
		reset_vent()

/// Untaps the pool, tears down its Candela node and visuals, and picks a fresh boss (and ores if configured).
/obj/structure/ore_vent/boss/repeatable/proc/reset_vent()
	tapped = FALSE
	SSore_generation.processed_vents -= src
	// Delete the candela component before unregistering so its Destroy() clears our network power signal cleanly.
	qdel(GetComponent(/datum/component/candela_node))
	UnregisterSignal(src, COMSIG_CANDELA_NODE_NETWORK_CHANGED)
	boosted = FALSE
	if(vent_visual)
		vis_contents -= vent_visual
		QDEL_NULL(vent_visual)
	if(top_bit)
		vis_contents -= top_bit
		QDEL_NULL(top_bit)
	if(trimmed)
		trim_vent()
	else
		update_appearance(UPDATE_ICON_STATE)

	clear_tally += 1
	boulder_bounty = initial(boulder_bounty)

	if(new_ore_cycle)
		var/list/ore_pool = list(
			/datum/material/iron = 14,
			/datum/material/glass = 12,
			/datum/material/plasma = 10,
			/datum/material/titanium = 9,
			/datum/material/silver = 9,
			/datum/material/gold = 7,
			/datum/material/diamond = 3,
			/datum/material/uranium = 5,
			/datum/material/bluespace = 3,
			/datum/material/plastic = 2,
		)
		mineral_breakdown.Cut()
		for(var/i in 1 to ore_cycle_count)
			var/datum/material/picked = pick_weight(ore_pool)
			if(!picked)
				break
			ore_pool -= picked
			mineral_breakdown[picked] = rand(5, 20)
		generate_description()

	var/list/boss_pool = defending_mobs.Copy()
	boss_pool -= summoned_boss
	if(length(boss_pool))
		summoned_boss = pick(boss_pool)

	AddComponent(/datum/component/gps, "fresh [name]")

/obj/structure/ore_vent/boss/repeatable/icemoon
	icon_state = "ore_vent_ice"
	base_icon_state = "ore_vent_ice"
	summoned_boss = /mob/living/simple_animal/hostile/megafauna/demonic_frost_miner
	defending_mobs = list(
		/mob/living/simple_animal/hostile/megafauna/demonic_frost_miner,
		/mob/living/simple_animal/hostile/megafauna/wendigo/noportal,
		/mob/living/simple_animal/hostile/megafauna/colossus,
	)

/obj/structure/ore_vent/boss/repeatable/elite
	name = "rippling oxide pool"
	mineral_breakdown = list(
		/datum/material/iron = 1,
		/datum/material/glass = 1,
		/datum/material/plasma = 1,
		/datum/material/titanium = 1,
	)
	summoned_boss = /mob/living/basic/boss/blood_drunk_miner/hunter
	new_ore_cycle = TRUE
	excavation_warning = "Something wicked this way comes. Are you ready to excavate this ore vent? A NODE drone will be deployed after threat is neutralized."
	defending_mobs = list(
		/mob/living/simple_animal/hostile/asteroid/elite/broodmother,
		/mob/living/simple_animal/hostile/asteroid/elite/herald,
		/mob/living/simple_animal/hostile/asteroid/elite/pandora,
		/mob/living/simple_animal/hostile/asteroid/elite/legionnaire,
		/mob/living/basic/boss/blood_drunk_miner/hunter,
	)

/obj/structure/ore_vent/boss/repeatable/elite/icemoon
	icon_state = "ore_vent_ice"
	base_icon_state = "ore_vent_ice"
	summoned_boss = /mob/living/basic/boss/blood_drunk_miner/doom
	defending_mobs = list(
		/mob/living/simple_animal/hostile/asteroid/elite/broodmother,
		/mob/living/simple_animal/hostile/asteroid/elite/herald,
		/mob/living/simple_animal/hostile/asteroid/elite/pandora,
		/mob/living/simple_animal/hostile/asteroid/elite/legionnaire,
		/mob/living/basic/boss/blood_drunk_miner/doom,
	)

/obj/effect/landmark/mining_center
	name = "Mining Epicenter"
	icon_state = "mining_epicenter"

/obj/effect/landmark/mining_center/Initialize(mapload)
	..()

	for(var/atom/mining_mark as anything in GLOB.mining_center)
		if(src.z == mining_mark.z)
			CRASH("\The [src] spawned on Z level [z] already exists! Maps should only have at most one mining epicenter for normal ore generation.")

	GLOB.mining_center += loc
	return INITIALIZE_HINT_QDEL

#undef ARTIFACT_ROLL_CHANCE
#undef MINERAL_TYPE_OPTIONS_RANDOM
#undef MINERALS_PER_BOULDER
#undef MAX_MINERAL_PICK_ATTEMPTS
#undef ORE_VENT_MOB_LEASH_RANGE
#undef ORE_VENT_KILL_TIME_BONUS
#undef ORE_VENT_CLEAR_SPAWN_DELAY
