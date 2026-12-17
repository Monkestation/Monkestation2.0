#define VARIANT_SLASHER "slasher"
#define VARIANT_CLUWNE "cluwne"
#define VARIANT_BRUTE "brute"

/datum/outfit/slasher/slasher
	name = "Slasher Outfit"
	suit = /obj/item/clothing/suit/apron/slasher
	uniform = /obj/item/clothing/under/slasher
	shoes = /obj/item/clothing/shoes/admiral
	mask = /obj/item/clothing/mask/gas/slasher
	belt = /obj/item/storage/belt/slasher
	gloves = /obj/item/clothing/gloves/admiral
	back = /obj/item/storage/backpack/cursed

/datum/outfit/slasher/cluwne
	name = "Cluwne Slasher Outfit"
	suit = /obj/item/clothing/suit/apron/slasher/cluwne
	uniform = /obj/item/clothing/under/slasher/cluwne
	shoes = /obj/item/clothing/shoes/clown_shoes/cluwne
	mask = /obj/item/clothing/mask/gas/slasher/cluwne
	belt = /obj/item/storage/belt/slasher/cluwne
	gloves = /obj/item/clothing/gloves/latex
	back = /obj/item/storage/backpack/cursed

/datum/outfit/slasher/brute
	name = "Brute Slasher Outfit"
	suit = /obj/item/clothing/suit/apron/slasher/brute
	uniform = /obj/item/clothing/under/slasher
	shoes = /obj/item/clothing/shoes/admiral
	mask = /obj/item/clothing/mask/gas/slasher/brute
	belt = /obj/item/storage/belt/slasher
	gloves = /obj/item/clothing/gloves/admiral
	back = /obj/item/storage/backpack/cursed

/datum/antagonist/slasher
	name = "\improper Slasher"
	show_in_antagpanel = TRUE
	roundend_category = "slashers"
	antagpanel_category = "Slasher"
	job_rank = ROLE_SLASHER
	antag_hud_name = "slasher"
	show_name_in_check_antagonists = TRUE
	hud_icon = 'icons/mob/slasher.dmi'
	preview_outfit = /datum/outfit/slasher/slasher
	show_to_ghosts = TRUE
	var/give_objectives = TRUE
	var/datum/action/cooldown/slasher/active_action = null
	///the linked machette that the slasher can summon even if destroyed and is unique to them
	var/obj/item/slasher_machette/linked_machette
	/// the linked apron for increasing his armor values on soul succ
	var/obj/item/clothing/suit/apron/slasher/linked_apron
	/// list of traps owned by this slasher
	var/list/linked_traps = list()
	///rallys the amount of souls effects are based on this
	var/souls_sucked = 0
	/// How many living people our terror screech has stunned, for the screech objective
	var/screech_victims = 0
	/// How many people our traps have ensnared, for the trap objective
	var/trapped_victims = 0
	///our cached brute_mod
	var/cached_brute_mod = 0
	/// the mob we are stalking
	var/mob/living/carbon/human/stalked_human
	///ALL Powers currently owned
	var/list/datum/action/cooldown/slasher/powers = list()

	///this is our team monitor
	var/datum/component/team_monitor/slasher_monitor
	///this is our tracker component
	var/datum/component/tracking_beacon
	var/monitor_key = "slasher_key"

	///weakref list of mobs and their fear
	var/list/fears = list()
	///weakref list of mobs and last fear attempt to stop fear maxxing
	var/list/fear_cooldowns = list()
	///weakref list of mobs and last fear stages
	var/list/fear_stages = list()
	///this is a list of all heartbeaters
	var/list/heartbeats = list()
	//this is a list of all statics
	var/list/mobs_with_fullscreens = list()
	///this is our list of refs over 100 fear
	var/list/total_fear = list()
	///this is our list of tracked people
	var/list/tracked = list()
	///this is our list of seers
	var/list/seers = list()
	///this is value for the slasher's variant
	var/list/slasher_variant = VARIANT_SLASHER

	//aggrograb for slasher
	var/datum/martial_art/slasher_grab/grabart

/datum/antagonist/slasher/on_gain()
	forge_objectives()
	. = ..()

/datum/antagonist/slasher/forge_objectives()
	if(!owner)
		return
	// Add all slasher objective subtypes
	for(var/objective_type in subtypesof(/datum/objective/slasher))
		var/datum/objective/slasher/new_objective = new objective_type
		new_objective.owner = owner
		objectives += new_objective

/datum/antagonist/slasher/apply_innate_effects(mob/living/mob_override)
	. = ..()
	var/mob/living/current_mob = mob_override || owner.current
	current_mob.overlay_fullscreen("slasher_prox", /atom/movable/screen/fullscreen/nearby, 1)
	if(ishuman(current_mob))
		grabart = new(null)
		var/mob/living/carbon/human/slashmob = current_mob
		grabart.teach(slashmob)
	monitor_key = "slasher_monitor_[current_mob.ckey]"
	tracking_beacon = current_mob.AddComponent(/datum/component/tracking_beacon, monitor_key, null, null, TRUE, "#f3d594")
	slasher_monitor = current_mob.AddComponent(/datum/component/team_monitor, monitor_key, null, tracking_beacon)
	slasher_monitor.show_hud(owner.current)

	ADD_TRAIT(current_mob, TRAIT_BATON_RESISTANCE, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_NOGUNS, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_ILLITERATE, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_LIMBATTACHMENT, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_SLASHER, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_VIRUSIMMUNE, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_RESISTHEAT, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_RESISTCOLD, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_RESISTLOWPRESSURE, SLASHER_TRAIT)
	ADD_TRAIT(current_mob, TRAIT_RESISTHIGHPRESSURE, SLASHER_TRAIT)

	var/mob/living/carbon/carbon = current_mob
	var/obj/item/organ/internal/eyes/slasher/eye = new
	eye.Insert(carbon, drop_if_replaced = FALSE)

	RegisterSignal(current_mob, COMSIG_LIVING_LIFE, PROC_REF(LifeTick))
	RegisterSignal(current_mob, COMSIG_MOB_ITEM_ATTACK, PROC_REF(check_attack))
	RegisterSignal(current_mob, COMSIG_LIVING_DEATH, PROC_REF(on_death))

	for(var/datum/quirk/quirk as anything in current_mob.quirks)
		current_mob.remove_quirk(quirk)
	///abilities galore
	for(var/datum/action/cooldown/slasher/listed_slasher as anything in subtypesof(/datum/action/cooldown/slasher))
		var/datum/action/cooldown/slasher/new_ability = new listed_slasher
		new_ability.Grant(current_mob)
		powers |= new_ability

	slasher_variant = pick(VARIANT_SLASHER, VARIANT_CLUWNE, VARIANT_BRUTE)

	var/mob/living/carbon/human/human = current_mob
	if(istype(human))
		switch(slasher_variant)
			if(VARIANT_SLASHER)
				human.equipOutfit(/datum/outfit/slasher/slasher)

			if(VARIANT_CLUWNE)
				human.equipOutfit(/datum/outfit/slasher/cluwne)

			if(VARIANT_BRUTE)
				human.equipOutfit(/datum/outfit/slasher/brute)

		linked_apron = human.get_item_by_slot(ITEM_SLOT_OCLOTHING)

	cached_brute_mod = human.dna.species.brutemod
	current_mob.alpha = 200
	current_mob.playsound_local(current_mob, 'sound/effects/tape_start.ogg', vol = 100, vary = FALSE, pressure_affected = FALSE)

/datum/antagonist/slasher/proc/on_death(mob/living/source)
	SIGNAL_HANDLER
	source.mind.remove_antag_datum(/datum/antagonist/slasher)
	playsound(source, 'sound/effects/tape_end.ogg', vol = 100, vary = FALSE, pressure_affected = FALSE)
	var/mob/living/carbon/human/source_human = source
	source_human.delete_equipment()

/datum/antagonist/slasher/on_removal()
	if(!QDELETED(owner.current))
		owner.current.clear_fullscreen("slasher_prox", 15)
		REMOVE_TRAITS_IN(owner.current, SLASHER_TRAIT)
		for(var/datum/action/cooldown/slasher/listed_slasher as anything in powers)
			listed_slasher.Remove(owner.current)

	for(var/datum/weakref/held_ref as anything in heartbeats | mobs_with_fullscreens)
		var/mob/living/carbon/human/human = held_ref?.resolve()
		if(isnull(human))
			continue
		human.stop_sound_channel(CHANNEL_HEARTBEAT)
		human.clear_fullscreen("slasher_prox", 15)
		human.regenerate_icons()
		reset_fear(human)

	heartbeats.Cut()
	mobs_with_fullscreens.Cut()
	return ..()

/datum/antagonist/slasher/greet()
	. = ..()
	to_chat(owner.current, span_userdanger("The time is ripe to hunt for souls."))
	to_chat(owner.current, span_announce("You are a vengeful spirit that feeds on fear. <b>Stick to maintenance, the darkness reveals us but is our greatest friend</b>."))

	to_chat(owner.current, span_announce("Claim the souls of the fallen, the more souls you have, the sharper your blade."))
	to_chat(owner.current, span_announce("Reject the light, it hides you but makes you vulnerable."))
	owner.current.playsound_local(null, 'sound/music/antag/slasher.ogg', vol = 100, vary = FALSE, pressure_affected = FALSE)
	owner.announce_objectives()

/datum/antagonist/slasher/proc/LifeTick(mob/living/source, seconds_between_ticks, times_fired)
	SIGNAL_HANDLER

	var/list/currently_beating = list()
	var/list/current_statics = list()
	for(var/datum/weakref/held as anything in fear_stages)
		var/stage = fear_stages[held]
		var/mob/living/carbon/human/human = held.resolve()
		if(!human)
			fear_stages -= held
			heartbeats -= held
			mobs_with_fullscreens -= held
			continue

		if(stage >= 1)
			currently_beating |= held
			if(!(held in heartbeats))
				heartbeats |= held
				human.playsound_local(human, 'sound/effects/health/slowbeat.ogg', 40, FALSE, channel = CHANNEL_HEARTBEAT, use_reverb = FALSE)

		if(stage >= 2)
			current_statics |= held
			if(!(held in mobs_with_fullscreens))
				human.overlay_fullscreen("slasher_prox", /atom/movable/screen/fullscreen/nearby, 1)
				mobs_with_fullscreens |= held

		else
			if(held in heartbeats)
				human.stop_sound_channel(CHANNEL_HEARTBEAT)
				heartbeats -= held
			if(held in mobs_with_fullscreens)
				human.clear_fullscreen("slasher_prox", 15)
				mobs_with_fullscreens -= held

		for(var/mob/living/carbon/human/mobs_in_view in view(7, human))
			var/datum/mind/mind_in_view = mobs_in_view.mind
			if(!mind_in_view)
				continue
			if(!mind_in_view.has_antag_datum(/datum/antagonist/slasher))
				reduce_fear(human, 2)


	for(var/datum/weakref/held_ref as anything in (heartbeats - currently_beating))
		var/mob/living/carbon/human/human = held_ref.resolve()
		human.stop_sound_channel(CHANNEL_HEARTBEAT)
		heartbeats -= held_ref
		human.regenerate_icons()

	for(var/datum/weakref/held_ref as anything in (mobs_with_fullscreens - current_statics))
		var/mob/living/carbon/human/human = held_ref.resolve()
		human.clear_fullscreen("slasher_prox", 15)
		mobs_with_fullscreens -= held_ref
		human.regenerate_icons()

/datum/status_effect/slasher
	id = "slasher"
	alert_type = null

/datum/antagonist/slasher/proc/check_attack(mob/living/attacking_person, mob/living/attacked_mob)
	SIGNAL_HANDLER
	var/obj/item/held_item = attacking_person.get_active_held_item()

	var/held_force = 3
	if(held_item)
		held_force = held_item.force

	increase_fear(attacked_mob, held_force / 3)
	attacked_mob.blood_particles(5, max_deviation = rand(-120, 120), min_pixel_z = rand(-4, 12), max_pixel_z = rand(-4, 12))

/datum/antagonist/slasher/proc/increase_fear(atom/movable/target, amount)
	var/datum/weakref/weak = WEAKREF(target)
	if(!(weak in fear_cooldowns))
		target.AddComponent(/datum/component/hovering_information, /datum/hover_data/slasher_fear, TRAIT_SLASHER)
		fear_cooldowns |= weak
		fear_cooldowns[weak] = 0

	if(fear_cooldowns[weak] > world.time + 10 SECONDS)
		return

	if(!(weak in fears))
		fears |= weak
	fears[weak] += amount

	fear_cooldowns[weak] = world.time
	fear_stage_check(weak)

/datum/antagonist/slasher/proc/reduce_fear_area(amount, area)
	for(var/mob/living/carbon/human/human in range(area, get_turf(owner)))
		var/datum/weakref/weak = WEAKREF(human)
		if(!(weak in fears))
			continue
		fears[weak] -= amount
		fears[weak] = max(fears[weak], 0)
		fear_stage_check(weak)

/datum/antagonist/slasher/proc/reduce_fear(atom/target, amount)
	var/datum/weakref/weak = WEAKREF(target)
	if(!(weak in fears))
		return
	fears[weak] -= amount
	fears[weak] = max(fears[weak], 0)
	fear_stage_check(weak)

/datum/antagonist/slasher/proc/reset_fear(atom/target)
	var/datum/weakref/weak = WEAKREF(target)
	if(!(weak in fears))
		return
	fears[weak] = 0
	fear_stage_check(weak)

/datum/antagonist/slasher/proc/fear_stage_check(datum/weakref/weak)
	var/fear_number = fears[weak]
	var/old_stage = fear_stages[weak]
	var/stage = 0
	switch(fear_number)
		if(0 to 25)
			stage = 0
		if(26 to 50)
			stage = 1
		if(51 to 75)
			stage = 2
		if(76 to 100)
			stage = 3
		else
			stage = 4

	if((weak in fear_stages))
		if(fear_stages[weak] == stage)
			return
	stage_change(weak, stage, old_stage)


/datum/antagonist/slasher/proc/stage_change(datum/weakref/weak, new_stage, last_stage)
	fear_stages[weak] = new_stage

	if(new_stage >= 3)
		try_add_tracker(weak)
	if(new_stage >= 4)
		try_add_seer(weak)


/datum/antagonist/slasher/proc/return_feared_people(range, value)
	var/list/mobs = list()
	for(var/datum/weakref/weak_ref as anything in fears)
		if(fears[weak_ref] < value)
			continue
		var/mob/living/mob = weak_ref.resolve()
		if(get_dist(owner.current, mob) > range)
			continue
		mobs += mob
	return mobs

/datum/antagonist/slasher/proc/try_add_tracker(datum/weakref/weak)
	if(weak in tracked)
		return
	tracked += weak

	var/mob/living/living = weak.resolve()

	var/datum/component/tracking_beacon/beacon = living.AddComponent(/datum/component/tracking_beacon, monitor_key, null, null, TRUE, "#f3d594")
	slasher_monitor.add_to_tracking_network(beacon)

	RegisterSignal(living, COMSIG_LIVING_TRACKER_REMOVED, PROC_REF(remove_tracker))

/datum/antagonist/slasher/proc/remove_tracker(mob/living/source, frequency)
	if(frequency != monitor_key)
		return

	tracked -= WEAKREF(source)
	slasher_monitor.update_all_directions()

/datum/antagonist/slasher/proc/try_add_seer(datum/weakref/weak)
	if(weak in seers)
		return
	seers += weak

	var/mob/living/living = weak.resolve()

	switch(slasher_variant)
		if(VARIANT_SLASHER)
			living.AddComponent(/datum/component/see_as_something, owner.current, "wendigo", 'icons/mob/simple/icemoon/64x64megafauna.dmi', "?????")

		if(VARIANT_CLUWNE)
			living.AddComponent(/datum/component/see_as_something, owner.current, "glutton_tongue", 'icons/mob/simple/clown_mobs.dmi', "?????")

		if(VARIANT_BRUTE)
			living.AddComponent(/datum/component/see_as_something, owner.current, "legionnaire", 'icons/mob/simple/lavaland/lavaland_elites.dmi', "?????")

/datum/hover_data/slasher_fear/setup_data(atom/source, mob/enterer)
	if(!enterer.mind?.has_antag_datum(/datum/antagonist/slasher))
		return
	var/datum/antagonist/slasher/slasher = enterer.mind.has_antag_datum(/datum/antagonist/slasher)

	var/datum/weakref/weak = WEAKREF(source)
	if(!(weak in slasher.fear_stages))
		return
	var/fear_stage = slasher.fear_stages[weak]

	var/image/new_image = new
	new_image.icon = 'icons/hud/slasher_ui.dmi'
	new_image.pixel_x = 10
	new_image.plane = GAME_PLANE
	new_image.layer = ABOVE_MOB_LAYER
	switch(fear_stage)
		if(2)
			new_image.icon_state = "they_fear"
		if(3)
			new_image.icon_state = "they_see_no_evil"
		if(4)
			new_image.icon_state = "they_see"
		else
			new_image.icon_state = null

	if(!isturf(source.loc))
		new_image.loc = source.loc
	else
		new_image.loc = source
	add_client_image(new_image, enterer.client)

/datum/objective/slasher
	/// How many times the slasher has to do this to complete the objective, before the random variation
	var/required_count = 1

/datum/objective/slasher/New(text)
	. = ..()
	// randomly varies between -1 to +1 of the amount.
	required_count = max(1, required_count + pick(-1, 0, 1))
	update_explanation_text()

/datum/objective/slasher/check_completion()
	if(..())
		return TRUE
	var/datum/antagonist/slasher/slasher = owner?.has_antag_datum(/datum/antagonist/slasher)
	return !isnull(slasher) && get_progress(slasher) >= required_count

/// How far along the given slasher is with this objective
/datum/objective/slasher/proc/get_progress(datum/antagonist/slasher/slasher)
	return 0

/datum/objective/slasher/harvest_souls
	name = "Harvest Souls"
	required_count = 6
	admin_grantable = FALSE

/datum/objective/slasher/harvest_souls/update_explanation_text()
	explanation_text = "Use soulsteal to harvest at least [required_count] souls from the dead to increase your power."

/datum/objective/slasher/harvest_souls/get_progress(datum/antagonist/slasher/slasher)
	return slasher.souls_sucked

/datum/objective/slasher/scream
	name = "Screech"
	required_count = 8
	admin_grantable = FALSE

/datum/objective/slasher/scream/update_explanation_text()
	explanation_text = "Use your terror screech to temporarily stun at least [required_count] victims."

/datum/objective/slasher/scream/get_progress(datum/antagonist/slasher/slasher)
	return slasher.screech_victims

/datum/objective/slasher/trappem
	name = "Trapping"
	required_count = 5
	admin_grantable = FALSE

/datum/objective/slasher/trappem/update_explanation_text()
	explanation_text = "Use your traps to slow down your targets at least [required_count] times."

/datum/objective/slasher/trappem/get_progress(datum/antagonist/slasher/slasher)
	return slasher.trapped_victims

/datum/antagonist/slasher/antag_token(datum/mind/hosts_mind, mob/spender)
	var/spender_key = spender.key
	if(!spender_key)
		CRASH("wtf, spender had no key")
	var/turf/spawn_loc = find_safe_turf_in_maintenance()//Used for the Drop Pod type of spawn for maints only
	if(isnull(spawn_loc))
		message_admins("Failed to find valid spawn location for [ADMIN_LOOKUPFLW(spender)], who spent a slasher antag token")
		CRASH("Failed to find valid spawn location for slasher antag token")
	if(isliving(spender) && hosts_mind)
		hosts_mind.current.unequip_everything()
		new /obj/effect/holy(hosts_mind.current.loc)
		QDEL_IN(hosts_mind.current, 1 SECONDS)
	var/mob/living/carbon/human/slasher = new (spawn_loc)
	slasher.PossessByPlayer(spender_key)
	slasher.mind.add_antag_datum(/datum/antagonist/slasher)
	if(isobserver(spender))
		qdel(spender)
	message_admins("[ADMIN_LOOKUPFLW(slasher)] has been made into a slasher by using an antag token.")

#undef VARIANT_SLASHER
#undef VARIANT_CLUWNE
#undef VARIANT_BRUTE
