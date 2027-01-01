/mob/living/basic/mining/bileworm
	name = "bileworm"
	desc = "Bileworms are dangerous detritivores that attack with the highly acidic bile they produce from consuming detritus."
	icon = 'icons/mob/simple/lavaland/bileworm.dmi'
	icon_state = "bileworm"
	icon_living = "bileworm"
	icon_dead = "bileworm_dead"
	mob_biotypes = MOB_ORGANIC|MOB_BUG|MOB_MINING
	maxHealth = 110
	health = 110
	verb_say = "spittles"
	verb_ask = "spittles questioningly"
	verb_exclaim = "splutters and gurgles"
	verb_yell = "splutters and gurgles"
	butcher_results = list(/obj/item/food/meat/slab/bugmeat = 4)
	guaranteed_butcher_results = list(
		/obj/effect/gibspawner/generic = 1,
		/obj/item/stack/sheet/animalhide/bileworm = 1,
		/obj/item/stack/ore/gold = 2,
	)
	death_message = "seizes up and falls limp, slowly receeding into its burrow with a dying gurgle..."
	throw_blocked_message = "is absorbed by the spongy hide of"

	//it can't be dragged, just butcher it
	move_resist = INFINITY
	//doesn't melee, at all.
	//or move normally.

	ai_controller = /datum/ai_controller/basic_controller/bileworm

	/// Which action this mob will be given, subtypes have different attacks
	var/attack_action_path = /datum/action/cooldown/mob_cooldown/bileworm_spew
	/// Which, if at all, mob this evolves into at the 30 min mark
	var/evolve_path = /mob/living/basic/mining/bileworm/vileworm
	/// Emissive icon_state
	var/emissive_state = "bileworm_e"
	/// Icon file used for the jumping animation
	var/icon_jump = 'icons/mob/simple/lavaland/bileworm_jump.dmi'
	/// Are we currently in the middle of a jump?
	var/jumping = FALSE

/mob/living/basic/mining/bileworm/Initialize(mapload)
	. = ..()
	//traits and elements

	ADD_TRAIT(src, TRAIT_IMMOBILIZED, INNATE_TRAIT)

	if(ispath(evolve_path))
		AddComponent(/datum/component/evolutionary_leap, 30 MINUTES, evolve_path)
	AddElement(/datum/element/content_barfer)

	//setup mob abilities

	var/datum/action/cooldown/mob_cooldown/spew_bile = new attack_action_path(src)
	spew_bile.Grant(src)
	//well, one of them has to start on infinite cooldown
	spew_bile.StartCooldownSelf(INFINITY)
	var/datum/action/cooldown/mob_cooldown/resurface/resurface = new(src)
	resurface.Grant(src)
	var/datum/action/cooldown/mob_cooldown/devour/devour = new(src)
	devour.Grant(src)
	var/datum/action/adjust_vision/bileworm/adjust_vision = new(src)
	adjust_vision.Grant(src)
	ai_controller.set_blackboard_key(BB_BILEWORM_SPEW_BILE, spew_bile)
	ai_controller.set_blackboard_key(BB_BILEWORM_RESURFACE, resurface)
	ai_controller.set_blackboard_key(BB_BILEWORM_DEVOUR, devour)
	update_appearance(UPDATE_OVERLAYS)

/mob/living/basic/mining/bileworm/update_overlays()
	. = ..()
	if (stat != DEAD && !jumping)
		. += emissive_appearance(icon, emissive_state, src)

/mob/living/basic/mining/bileworm/on_attacked(datum/source, atom/attacker, attack_flags)
	. = ..()
	if (!(attack_flags & (ATTACKER_STAMINA_ATTACK | ATTACKER_SHOVING)))
		ai_controller?.set_blackboard_key(BB_BILEWORM_SCARED, TRUE)
