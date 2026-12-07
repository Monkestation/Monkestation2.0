#define SHRIMP_HARM_RESPONSES list(\
	"*me stares blankly.",\
	"*me stares shrimply.",\
	"*me gives a confused look.",\
	"*me chitters unpleasantly.",\
)

/datum/ai_controller/basic_controller/lobstrosity
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_TARGET_PRIORITY_STRATEGY = /datum/target_priority_strategy/mining,
		BB_PET_TARGETING_STRATEGY = /datum/targeting_strategy/basic/not_friends,
		BB_TARGET_MINIMUM_STAT = HARD_CRIT,
		BB_LOBSTROSITY_EXPLOIT_TRAITS = list(TRAIT_INCAPACITATED, TRAIT_FLOORED, TRAIT_IMMOBILIZED, TRAIT_KNOCKEDOUT),
		BB_LOBSTROSITY_FINGER_LUST = 0,
		BB_LOBSTROSITY_NAIVE_HUNTER = FALSE,
		BB_BASIC_MOB_FLEE_DISTANCE = 6,
		BB_EAT_FOOD_COOLDOWN = 3 MINUTES,
		BB_ONLY_FISH_WHILE_HUNGRY = TRUE,
		BB_TARGET_PRIORITY_TRAIT = TRAIT_SCARY_FISHERMAN,
		BB_OWNER_SELF_HARM_RESPONSES = SHRIMP_HARM_RESPONSES,
		BB_BASIC_MOB_SPEAK_LINES = list(
			BB_EMOTE_HEAR = list("chitters."),
			BB_EMOTE_SOUND = list('sound/mobs/non-humanoids/insect/chitter.ogg'),
			BB_SPEAK_CHANCE = 5,
		),
	)

	ai_movement = /datum/ai_movement/basic_avoidance
	behavior_tree_json = "code/modules/mob/living/basic/lavaland/lobstrosity/lobstrosity.bt.json"

/datum/ai_controller/basic_controller/lobstrosity/TryPossessPawn(atom/new_pawn)
	. = ..()
	if(. & AI_CONTROLLER_INCOMPATIBLE)
		return
	var/static/list/food_types = typecacheof(list(/obj/item/fish/lavaloop))
	set_blackboard_key(BB_BASIC_FOODS, food_types)

///Ensure that juveline lobstrosities witll charge at things they can reach.
/datum/ai_controller/basic_controller/lobstrosity/juvenile
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_PET_TARGETING_STRATEGY = /datum/targeting_strategy/basic/not_friends,
		BB_TARGET_MINIMUM_STAT = SOFT_CRIT,
		BB_LOBSTROSITY_EXPLOIT_TRAITS = list(TRAIT_INCAPACITATED, TRAIT_FLOORED, TRAIT_IMMOBILIZED, TRAIT_KNOCKEDOUT),
		BB_LOBSTROSITY_FINGER_LUST = 0,
		BB_LOBSTROSITY_NAIVE_HUNTER = TRUE,
		BB_BASIC_MOB_FLEE_DISTANCE = 4,
		BB_TARGET_PRIORITY_TRAIT = TRAIT_SCARY_FISHERMAN,
		BB_OWNER_SELF_HARM_RESPONSES = SHRIMP_HARM_RESPONSES,
		BB_BASIC_MOB_SPEAK_LINES = list(
			BB_EMOTE_HEAR = list("chitters."),
			BB_EMOTE_SOUND = list('sound/mobs/non-humanoids/insect/chitter.ogg'),
			BB_SPEAK_CHANCE = 5,
		),
	)

///A subtype of juvenile lobster AI that has the target_retaliate behaviour instead of simple_find_target
/datum/ai_controller/basic_controller/lobstrosity/juvenile/calm
	behavior_tree_json = "code/modules/mob/living/basic/lavaland/lobstrosity/lobstrosity_calm.bt.json"

///A subtype of juvenile lobster AI that has the capricious_retaliate behaviour instead of simple_find_target
/datum/ai_controller/basic_controller/lobstrosity/juvenile/capricious
	behavior_tree_json = "code/modules/mob/living/basic/lavaland/lobstrosity/lobstrosity_capricious.bt.json"


/datum/bt_node/subtree/lobstrosity_hoard_fingers
	behavior_tree_json = "code/modules/mob/living/basic/lavaland/lobstrosity/lobstrosity_hoard_fingers.bt.json"

/datum/target_source/loose_arms

/datum/target_source/loose_arms/collect_candidates(mob/living/pawn, datum/ai_controller/controller, range)
	var/list/candidates = list()
	for(var/obj/item/bodypart/arm/arm in oview(range, pawn))
		if(isturf(arm.loc) && !arm.anchored && (isnull(arm.pulledby) || arm.pulledby == pawn))
			candidates += arm
	return candidates

/datum/target_source/nearest_fishable_turfs

/datum/target_source/nearest_fishable_turfs/collect_candidates(mob/living/pawn, datum/ai_controller/controller, range)
	var/list/fishable = controller.blackboard[BB_FISHABLE_LIST]
	if(!length(fishable))
		return list()
	var/list/nearest = list()
	var/best_dist = INFINITY
	for(var/turf/candidate as anything in RANGE_TURFS(range, pawn))
		if(!is_type_in_typecache(candidate, fishable))
			continue
		var/dist = get_dist(pawn, candidate)
		if(dist > best_dist || !can_see(pawn, candidate, range))
			continue
		if(dist < best_dist)
			best_dist = dist
			nearest.Cut()
		nearest += candidate
	return nearest

#define FLEE_TO_RANGE 9
#define MAX_LOBSTROSITY_PATIENCE 15

/datum/bt_node/ai_behavior/hoard_fingers
	time_between_perform = 0.5 SECONDS

/datum/bt_node/ai_behavior/hoard_fingers/perform(seconds_per_tick, datum/ai_controller/controller)
	var/mob/living/basic/living_pawn = controller.pawn
	var/obj/item/fingers = controller.blackboard[BB_LOBSTROSITY_TARGET_LIMB]
	if(QDELETED(fingers) || living_pawn.pulling != fingers)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	var/patience = controller.blackboard[BB_LOBSTROSITY_FINGER_LUST] + 1
	controller.set_blackboard_key(BB_LOBSTROSITY_FINGER_LUST, patience)
	var/atom/threat = controller.blackboard[BB_CURRENT_TARGET]
	if(patience >= MAX_LOBSTROSITY_PATIENCE || QDELETED(threat) || !can_see(living_pawn, threat, FLEE_TO_RANGE))
		INVOKE_ASYNC(living_pawn, TYPE_PROC_REF(/mob/living/basic, melee_attack), fingers, null, TRUE)
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_SUCCEEDED
	var/turf/next_step = get_step_away(living_pawn, threat)
	if(isnull(next_step) || next_step.is_blocked_turf(exclude_mobs = TRUE))
		next_step = null
		var/list/all_dirs = GLOB.alldirs.Copy()
		all_dirs -= get_dir(living_pawn, threat)
		shuffle_inplace(all_dirs)
		for(var/dir in all_dirs)
			var/turf/candidate = get_step(living_pawn, dir)
			if(!isnull(candidate) && !candidate.is_blocked_turf(exclude_mobs = TRUE))
				next_step = candidate
				break
	if(isnull(next_step))
		return AI_BEHAVIOR_DELAY | AI_BEHAVIOR_FAILED
	controller.ai_movement.start_moving_towards(controller, next_step, 0)
	return AI_BEHAVIOR_DELAY

/datum/bt_node/ai_behavior/hoard_fingers/finish_action(datum/ai_controller/controller, succeeded)
	controller.ai_movement.stop_moving_towards(controller)
	controller.set_blackboard_key(BB_LOBSTROSITY_FINGER_LUST, 0)
	controller.clear_blackboard_key(BB_LOBSTROSITY_TARGET_LIMB)
	controller.clear_blackboard_key(BB_CURRENT_TARGET)
	return ..()

#undef FLEE_TO_RANGE
#undef MAX_LOBSTROSITY_PATIENCE
#undef SHRIMP_HARM_RESPONSES
