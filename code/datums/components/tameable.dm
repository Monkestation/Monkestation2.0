///This component lets you make specific mobs tameable by feeding them
/datum/component/tameable
	///If true, this atom can only be domesticated by one person
	var/unique
	///Starting success chance for taming.
	var/tame_chance
	///Added success chance after every failed tame attempt.
	var/bonus_tame_chance
	///Current chance to tame on interaction
	var/current_tame_chance
	///Whether a tamed mob inherits the tamer's factions and allies
	var/inherit_tamer_factions = TRUE

/datum/component/tameable/Initialize(food_types, tame_chance, bonus_tame_chance, unique = TRUE, inherit_tamer_factions = TRUE)
	if(!isatom(parent)) //yes, you could make a tameable toolbox.
		return COMPONENT_INCOMPATIBLE

	if(tame_chance)
		src.tame_chance = tame_chance
		src.current_tame_chance = tame_chance
	if(bonus_tame_chance)
		src.bonus_tame_chance = bonus_tame_chance
	src.unique = unique
	src.inherit_tamer_factions = inherit_tamer_factions

	if(food_types && !HAS_TRAIT(parent, TRAIT_MOB_EATER))
		parent.AddElement(/datum/element/basic_eating, food_types = food_types)

	RegisterSignal(parent, COMSIG_MOB_ATE, PROC_REF(try_tame))
	RegisterSignal(parent, COMSIG_SIMPLEMOB_SENTIENCEPOTION, PROC_REF(on_tame)) //Instantly succeeds
	RegisterSignal(parent, COMSIG_SIMPLEMOB_TRANSFERPOTION, PROC_REF(on_tame)) //Instantly succeeds

/datum/component/tameable/proc/try_tame(atom/source, obj/item/food, mob/living/attacker)
	SIGNAL_HANDLER

	if(isnull(attacker) || already_friends(attacker))
		return

	source.balloon_alert(attacker, "eats from your hand")
	if(prob(current_tame_chance)) //note: lack of feedback message is deliberate, keep them guessing!
		on_tame(source, attacker, food)
	else
		current_tame_chance += bonus_tame_chance

/// Check if the passed mob is already considered one of our friends
/datum/component/tameable/proc/already_friends(mob/living/potential_friend)
	if(!isliving(parent))
		return FALSE // Figure this out when we actually need it
	var/mob/living/living_parent = parent
	return living_parent.faction.Find(REF(potential_friend))

///Ran once taming succeeds
/datum/component/tameable/proc/on_tame(atom/source, mob/living/tamer, obj/item/food, inform_tamer = FALSE)
	SIGNAL_HANDLER
	source.tamed(tamer, food)//Run custom behavior if needed
	if(isliving(parent))
		var/mob/living/living_parent = parent
		living_parent.ai_controller?.set_blackboard_key(BB_TAMED, TRUE)
	if(isliving(parent) && isliving(tamer))
		var/mob/living/tamed_mob = parent
		tamed_mob.befriend(tamer)
		if(inherit_tamer_factions)
			tamed_mob.faction |= tamer.faction
		if(inform_tamer)
			source.balloon_alert(tamer, "tamed")

	if(unique)
		qdel(src)
	else
		current_tame_chance = tame_chance
