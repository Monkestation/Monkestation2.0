//pig
/mob/living/basic/pig
	name = "pig"
	desc = "A fat pig."
	icon_state = "pig"
	icon_living = "pig"
	icon_dead = "pig_dead"
	icon_gib = "pig_gib"
	gender = MALE
	mob_biotypes = MOB_ORGANIC | MOB_BEAST
	speak_emote = list("oinks","squees")
	butcher_results = list(/obj/item/food/meat/slab/pig = 6)
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	attack_verb_continuous = "kicks"
	attack_verb_simple = "kick"
	attack_sound = 'sound/items/weapons/punch1.ogg'
	attack_vis_effect = ATTACK_EFFECT_KICK
	melee_damage_lower = 1
	melee_damage_upper = 2
	health = 50
	maxHealth = 50
	biomass_value = 0.4
	slime_meal_multiplier = 1.5
	gold_core_spawnable = FRIENDLY_SPAWN
	blood_volume = BLOOD_VOLUME_NORMAL
	ai_controller = /datum/ai_controller/basic_controller/pig
	/// does this pig contribute to the pig cap?
	var/contributes_to_pigcap = TRUE

/mob/living/basic/pig/Initialize(mapload)
	. = ..()
	if(contributes_to_pigcap)
		var/cap = CONFIG_GET(number/pigcap)
		if (LAZYLEN(SSmobs.cubepigs) > cap)
			do_sparks(rand(3, 4), FALSE, src)
			visible_message(span_warning("ERROR: Bluespace Disturbance Detected. More than [cap] entities will disturb bluespace harmonics. Entity eradicated"))
			ai_controller = null
			return INITIALIZE_HINT_QDEL
		SSmobs.cubepigs |= src
	AddElement(/datum/element/pet_bonus, "oinks!")
	AddElement(/datum/element/ai_retaliate)
	AddElement(/datum/element/ai_flee_while_injured)
	make_tameable()

/mob/living/basic/pig/Destroy()
	SSmobs.cubepigs -= src
	return ..()

///wrapper for the tameable component addition so you can have non tamable cow subtypes
/mob/living/basic/pig/proc/make_tameable()
	var/list/food_types = string_list(list(/obj/item/food/grown/carrot))
	AddComponent(/datum/component/tameable, food_types = food_types, tame_chance = 25, bonus_tame_chance = 15)

/mob/living/basic/pig/tamed(mob/living/tamer, atom/food)
	can_buckle = TRUE
	buckle_lying = 0
	playsound(src, 'sound/mobs/non-humanoids/pig/pig1.ogg', 50)
	AddElement(/datum/element/ridable, /datum/component/riding/creature/pig)
	visible_message(span_notice("[src] snorts respectfully."))
	new /obj/effect/temp_visual/heart(loc)

/datum/ai_controller/basic_controller/pig
	behavior_tree_json = "code/modules/mob/living/basic/farm_animals/pig.bt.json"
	blackboard = list(
		BB_TARGETING_STRATEGY = /datum/targeting_strategy/basic,
		BB_BASIC_MOB_SPEAK_LINES = list(
			BB_EMOTE_SAY = list("oink?", "oink", "snurf"),
			BB_EMOTE_HEAR = list("snorts."),
			BB_EMOTE_SEE = list("sniffs around."),
			BB_EMOTE_SOUND = list('sound/mobs/non-humanoids/pig/pig1.ogg', 'sound/mobs/non-humanoids/pig/pig2.ogg'),
			BB_SPEAK_CHANCE = 3,
		),
	)

	ai_traits = STOP_MOVING_WHEN_PULLED
	ai_movement = /datum/ai_movement/basic_avoidance
