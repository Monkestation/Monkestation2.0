/datum/chemical_reaction/heroin
	results = list(/datum/reagent/drug/opium/heroin = 4)
	required_reagents = list(/datum/reagent/drug/opium = 2, /datum/reagent/acetone = 2)
	reaction_tags = REACTION_TAG_CHEMICAL
	required_temp = 480
	optimal_ph_min = 8
	optimal_ph_max = 12
	H_ion_release = -0.04
	rate_up_lim = 12.5
	purity_min = 0.5

/datum/chemical_reaction/powder_heroin
	is_cold_recipe = TRUE
	required_reagents = list(/datum/reagent/drug/opium/heroin = 8)
	required_temp = 250 //freeze it
	// reaction_flags = REACTION_INSTANT
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_CHEMICAL
	mix_message = "The solution freezes into a powder!"

/datum/chemical_reaction/powder_heroin/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	var/location = get_turf(holder.my_atom)
	for(var/i in 1 to created_volume)
		new /obj/item/reagent_containers/heroin(location)

/obj/item/reagent_containers/heroin
	name = "Heroin"
	desc = "Take a line and take some time off, man."
	icon = 'icons/obj/medical/drugs.dmi'
	icon_state = "heroin"
	volume = 4
	has_variable_transfer_amount = FALSE
	list_reagents = list(/datum/reagent/drug/opium/heroin = 4)

/obj/item/reagent_containers/heroin/proc/snort(mob/living/user)
	if(!iscarbon(user))
		return
	var/covered = ""
	if(user.is_mouth_covered(ITEM_SLOT_HEAD))
		covered = "headgear"
	else if(user.is_mouth_covered(ITEM_SLOT_MASK))
		covered = "mask"
	if(covered)
		to_chat(user, span_warning("You have to remove your [covered] first!"))
		return
	var/obj/item/organ/internal/lungs/lungs= user.get_organ_slot(ORGAN_SLOT_LUNGS)
	if(isnull(lungs) || istype(lungs, /obj/item/organ/internal/lungs/synth))
		to_chat(user, span_warning("You have to be able to breathe to snort the heroin!"))
		return
	user.visible_message(span_notice("'[user] starts snorting the [src]."))
	if(do_after(user, 30))
		to_chat(user, span_notice("You finish snorting the [src]."))
		if(reagents.total_volume)
			reagents.trans_to(user, reagents.total_volume, transferred_by = user, methods = INGEST)
		qdel(src)

/obj/item/reagent_containers/heroin/attack_self(mob/user)
		snort(user)

/obj/item/reagent_containers/heroin/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return

	. = SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN

	if(!in_range(user, src) || user.get_active_held_item())
		return

	snort(user)

	return

/obj/item/reagent_containers/heroinbrick
	name = "Heroin Brick"
	desc = "A brick of heroin. Good for transport!"
	icon = 'icons/obj/medical/drugs.dmi'
	icon_state = "heroinbrick"
	volume = 20
	has_variable_transfer_amount = FALSE
	list_reagents = list(/datum/reagent/drug/opium/heroin = 20)


/obj/item/reagent_containers/heroinbrick/attack_self(mob/user)
	user.visible_message(span_notice("[user] starts breaking up the [src]."))
	if(do_after(user,10))
		to_chat(user, span_notice("You finish breaking up the [src]."))
		for(var/i = 1 to 5)
			new /obj/item/reagent_containers/heroin(user.loc)
		qdel(src)

/datum/crafting_recipe/heroinbrick
	name = "Heroin Brick"
	result = /obj/item/reagent_containers/heroinbrick
	reqs = list(/obj/item/reagent_containers/heroin = 5)
	parts = list(/obj/item/reagent_containers/heroin = 5)
	time = 20
	category = CAT_CHEMISTRY

/atom/movable/screen/fullscreen/color_vision/heroin_color
	color = "#444444"

// OPIUM BASE
/datum/reagent/drug/opium
	name = "Opium"
	description = "A extract from opium poppies. Puts the user in a slightly euphoric state."
	color = "#ffe669"
	overdose_threshold = 30
	ph = 8
	taste_description = "flowers"
	inverse_chem = /datum/reagent/drug/copium
	addiction_types = list(/datum/addiction/opioids = 30)

/datum/reagent/drug/opium/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	var/high_message = pick("You feel euphoric.", "You feel on top of the world.")
	if(SPT_PROB(2.5, seconds_per_tick))
		to_chat(affected_mob, span_notice("[high_message]"))
	affected_mob.add_mood_event("smacked out", /datum/mood_event/narcotic_heavy, name)
	var/need_mob_update
	need_mob_update += affected_mob.adjustBruteLoss(-0.1 * seconds_per_tick * metabolization_ratio, updating_health = FALSE) //can be used as a (shitty) painkiller
	need_mob_update += affected_mob.adjustFireLoss(-0.1 * seconds_per_tick * metabolization_ratio, updating_health = FALSE)
	if(need_mob_update)
		//. = UPDATE_MOB_HEALTH
		// . = TRUE
		affected_mob.updatehealth() // throwin shit at a wall
	affected_mob.overlay_fullscreen("heroin_euphoria", /atom/movable/screen/fullscreen/color_vision/heroin_color)
	return ..() || .

/datum/reagent/drug/opium/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	affected_mob.adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.5 * seconds_per_tick * metabolization_ratio, required_organ_flag = affected_organ_flags)
	affected_mob.adjustToxLoss(1 * seconds_per_tick * metabolization_ratio, updating_health = FALSE, required_biotype = affected_biotype)
	affected_mob.adjust_drowsiness(1 SECONDS * normalise_creation_purity() * seconds_per_tick * metabolization_ratio)
	return TRUE

/datum/reagent/drug/opium/on_mob_metabolize(mob/living/metabolizer)
	. = ..()
	metabolizer.apply_status_effect(/datum/status_effect/grouped/screwy_hud/fake_healthy, type)

/datum/reagent/drug/opium/on_mob_end_metabolize(mob/living/metabolizer)
	. = ..()
	metabolizer.remove_status_effect(/datum/status_effect/grouped/screwy_hud/fake_healthy, type)
	metabolizer.clear_fullscreen("heroin_euphoria")

// COPIUM
/datum/reagent/drug/copium
	name = "Copium"
	description = "A strange substance that makes the user 'cope and seethe' about 'the game'."
	color = "#3f391b"
	overdose_threshold = 5 // cope
	ph = 0
	taste_description = "coping and seetheing"
	addiction_types = list(/datum/addiction/opioids = 30)

/datum/reagent/drug/copium/on_mob_add(mob/living/carbon/affected_mob)
	affected_mob.say("This game fucking sucks!!", forced = /datum/reagent/drug/copium)
	return ..()

/datum/reagent/drug/copium/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, times_fired)
	//affected_mob.stamina.adjust(-5 * REM * seconds_per_tick, 0)
	if(SPT_PROB(10, seconds_per_tick))
		switch(rand(1, 2))
			if(1)
				affected_mob.say(pick("This server is out to get me", "Security is metagrudging me!!", "I dont suck at the game idiot, YOU powergame", "ADMIN GRIEFING ME HALP", ";Is anyone else lagging REALLY hard?", "why yy is server time dilation so high rn", "Wheres this server hosted? Antarctica?", "I wanna antagroll", "Seethe and cope, loser", "Can we remove slimepeople from the code pls?", "FUCK THIS GAME"), forced = /datum/reagent/drug/copium)
			if(2)
				to_chat(affected_mob, span_warning(pick("You're better than anybody else on this server.", "You should call the admin a slur.", "This game sucks. Let's play something else.", "You have the urge to welderbomb security.")))
	return ..()

/datum/reagent/drug/opium/overdose_process(mob/living/affected_mob, seconds_per_tick, metabolization_ratio)
	affected_mob.adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.5 * seconds_per_tick * metabolization_ratio, required_organ_flag = affected_organ_flags)
return TRUE

// HEROIN
/datum/reagent/drug/opium/heroin
	name = "Heroin"
	description = "She's like heroin to me, she's like heroin to me! She cannot... miss a vein!"
	color = "#ffe669"
	overdose_threshold = 20
	ph = 6
	taste_description = "flowers"
	chemical_flags = REAGENT_CAN_BE_SYNTHESIZED
	// inverse_chem = /datum/reagent/drug/opium/blacktar/liquid
	metabolized_traits = list(TRAIT_ANALGESIA) // heroin removes all your pain

/datum/reagent/drug/opium/heroin/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	var/high_message = pick("Your pain melts away as the warmth engulfs your body.", "You feel like God.", "You'll never feel this good again.")
	if(SPT_PROB(2.5, seconds_per_tick))
		to_chat(affected_mob, span_notice("[high_message]"))
	var/need_mob_update = affected_mob.adjustBruteLoss(-0.4 * seconds_per_tick * metabolization_ratio, , updating_health = FALSE) //more powerful as a painkiller, possibly actually useful to medical now
	need_mob_update += affected_mob.adjustFireLoss(-0.4 * seconds_per_tick * metabolization_ratio, , updating_health = FALSE)
	if(need_mob_update)
		// return UPDATE_MOB_HEALTH
		affected_mob.updatehealth() // throwin shit at a wall

/datum/reagent/drug/opium/blacktar
	name = "black tar heroin"
	description = "An impure, freebase form of heroin. Probably not a good idea to take this..."
	color = "#242423"
	overdose_threshold = 10 //more easy to overdose on
	ph = 8
	taste_description = "flowers"
	chemical_flags = REAGENT_CAN_BE_SYNTHESIZED
	metabolized_traits = list(TRAIT_ANALGESIA) // heroin removes all your pain

/datum/reagent/drug/opium/blacktar/on_mob_life(mob/living/carbon/affected_mob, seconds_per_tick, metabolization_ratio)
	. = ..()
	var/high_message = pick("You feel like tar.", "The blood in your veins feel like syrup.")
	if(SPT_PROB(2.5, seconds_per_tick))
		to_chat(affected_mob, span_notice("[high_message]"))

	affected_mob.set_drugginess(20 SECONDS * seconds_per_tick * metabolization_ratio)
	if(affected_mob.adjustToxLoss(0.5 * seconds_per_tick * metabolization_ratio, updating_health = FALSE, required_biotype = affected_biotype))
		// return UPDATE_MOB_HEALTH
		affected_mob.updatehealth() // throwin shit at a wall

/datum/reagent/drug/opium/blacktar/liquid //prevents self-duplication by going one step down when mixed
	name = "liquid black tar heroin"

/datum/chemical_reaction/blacktar
	required_reagents = list(/datum/reagent/drug/opium/heroin = 10, /datum/reagent/water = 5, /datum/reagent/ash = 10) // dirty the heroin to maximise export efficiency
	required_temp = 480
	// reaction_flags = REACTION_INSTANT
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_CHEMICAL

/datum/chemical_reaction/blacktar/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	var/location = get_turf(holder.my_atom)
	for(var/i in 2 to created_volume) // we make double
		new /obj/item/reagent_containers/blacktar(location)

/obj/item/food/drug/opium
	name = "opium"
	desc = "A little of it, taken as much as a grain of ervum is a pain-easer, and a sleep-causer, and a digester... \
	but being drank too much it hurts, making spacemen lethargical, and it kills."
	icon_state = "opium"
	tastes = list("amber", "a bitter vanilla")
	food_reagents = list(
		/datum/reagent/medicine/painkiller/morphine = 10,
		/datum/reagent/consumable/sugar = 1
	)

/// makes the opium food ITEM
/datum/chemical_reaction/opium
	required_reagents = list(/datum/reagent/drug/opium = 5)
	required_temp = 200 // cool it down
	// reaction_flags = REACTION_INSTANT
	reaction_tags = REACTION_TAG_EASY | REACTION_TAG_CHEMICAL

/datum/chemical_reaction/opium/on_reaction(datum/reagents/holder, datum/equilibrium/reaction, created_volume)
	var/location = get_turf(holder.my_atom)
	for(var/i in 1 to created_volume)
		new /obj/item/food/drug/opium(location)

/obj/item/food/drug/opium/examine()
	. = ..()
	if(reagents.get_reagent_amount(/datum/reagent/medicine/painkiller/morphine) >= 10)
		. += span_notice("The opium is large and rich in fragrance; it needs no further refinement.")
	else
		. += span_notice("The opium is still small, and can be pressed together with more to increase its potency and richness.")

///obj/item/food/drug/opium/Initialize(mapload) // For narcotics and black market purchases, pure and proper.
//	. = ..()
//	icon_state = pick("opium1", "opium2", "opium3", "opium4", "opium5")
//	ADD_TRAIT(src, TRAIT_CONTRABAND, INNATE_TRAIT)

/obj/item/food/drug/opium/raw/Initialize(mapload, potency) // Randomizes amount depending upon potency.
	. = ..()
	reagents.clear_reagents()
	var/mult = max(potency / 20, 1) // 20 = base, 100 = 5x, 200 = 10x
	reagents.add_reagent(/datum/reagent/medicine/painkiller/morphine, (rand(4, 25) / 10) * mult)
	reagents.add_reagent(/datum/reagent/consumable/sugar, rand(1, 7) / 10)

/obj/item/food/drug/opium/raw/interact_with_atom(obj/item/I, mob/user) // allows for combining opium up to 10u, refining it until rich and fragrant.
	if(istype(I, /obj/item/food/drug/opium/raw))
		var/obj/item/food/drug/opium/raw/other = I

		var/current = reagents.get_reagent_amount(/datum/reagent/medicine/painkiller/morphine)
		if(current >= 10)
			to_chat(user, span_notice("This chunk can't hold any more."))
			return TRUE

		var/capacity_left = 10 - current
		var/transferred = other.reagents.trans_to(src, capacity_left)

		if(transferred > 0)
			var/overflow = reagents.get_reagent_amount(/datum/reagent/medicine/painkiller/morphine) - 10
			if(overflow > 0)
				reagents.trans_to(other, overflow)

			to_chat(user, span_notice("You press the chunks of opium together, enriching them."))
			if(!other.reagents.total_volume)
				qdel(other)
		else
			to_chat(user, span_notice("The opium cannot be pressed together further."))

		return TRUE

	return ..()

/obj/item/reagent_containers/blacktar
	name = "black tar heroin"
	desc = "A rock of black tar heroin, an impure, freebase form of heroin."
	icon = 'icons/obj/medical/drugs.dmi'
	icon_state = "blacktar"
	volume = 5
	has_variable_transfer_amount = FALSE
	list_reagents = list(/datum/reagent/drug/opium/blacktar = 5)

// Opium Poppy
// Basically a clone of the regular poppy but contains much more opium.
/obj/item/seeds/poppy/opium
	name = "pack of breadseed poppy seeds"
	desc = "These seeds grow into poppies containing opium."
	icon_state = "seed-poppy"
	species = "poppy"
	plantname = "Breadseed Poppy Plants"
	product = /obj/item/food/grown/poppy/opium
	endurance = 10
	maturation = 8
	// yield = 60
	potency = 10 // usually 20
	growthstages = 3
	genes = list(/datum/plant_gene/trait/preserved)
	reagents_add = list(/datum/reagent/drug/opium = 0.3, /datum/reagent/consumable/nutriment = 0.05)

/obj/item/food/grown/poppy/opium
	seed = /obj/item/seeds/poppy
	name = "breadseed poppy"
	desc = "Long-used as a symbol of rest, peace, and death. And heroin." // maybe change
	icon = 'icons/map_icons/items/_item.dmi'
	SETUP_MAP_ICONS("map_flower", "/obj/item/food/grown/poppy")
	greyscale_config = /datum/greyscale_config/flower_simple
	greyscale_config_worn = /datum/greyscale_config/flower_simple_worn
	greyscale_colors = "#c74e4e" // slightly greyer, although IRL breadseeds are brighter

	slot_flags = ITEM_SLOT_HEAD
	alternate_worn_layer = ABOVE_BODY_FRONT_HEAD_LAYER
	bite_consumption_mod = 2
	foodtypes = VEGETABLES | GROSS
	distill_reagent = /datum/reagent/consumable/ethanol/ritual_wine // crazy wine

// call me the CIA the way i be pushing heroin into the spinward stellar
/datum/export/heroin // powdered heroin
	cost = CARGO_CRATE_VALUE * 0.5
	unit_name = "heroin"
	export_types = list(/obj/item/reagent_containers/heroin)
	include_subtypes = FALSE

/datum/export/heroin/heroinbrick
	cost = CARGO_CRATE_VALUE * 2.5
	unit_name = "heroin brick"
	export_types = list(/obj/item/reagent_containers/heroinbrick)
	include_subtypes = FALSE

/datum/export/heroin/blacktar
	cost = CARGO_CRATE_VALUE * 0.4
	unit_name = "black tar heroin"
	export_types = list(/obj/item/reagent_containers/blacktar)
	include_subtypes = FALSE

/datum/export/opium
	cost = CARGO_CRATE_VALUE * 0.25
	unit_name = "opium"
	export_types = list(/obj/item/food/drug/opium)
	include_subtypes = FALSE
