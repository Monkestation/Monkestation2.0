//Largely beneficial effects go here, even if they have drawbacks.

/datum/status_effect/his_grace
	id = "his_grace"
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = 4
	alert_type = /atom/movable/screen/alert/status_effect/his_grace
	var/bloodlust = 0
	/// Base traits given to the user of His Grace.
	var/static/list/base_traits = list(
		TRAIT_ABATES_SHOCK,
		TRAIT_ANALGESIA,
		TRAIT_NO_SHOCK_BUILDUP,
	)

/atom/movable/screen/alert/status_effect/his_grace
	name = "His Grace"
	desc = "His Grace hungers, and you must feed Him."
	icon_state = "his_grace"
	alerttooltipstyle = "hisgrace"

/atom/movable/screen/alert/status_effect/his_grace/MouseEntered(location,control,params)
	desc = initial(desc)
	var/datum/status_effect/his_grace/HG = attached_effect
	desc += "<br><font size=3><b>Current Bloodthirst: [HG.bloodlust]</b></font>\
	<br>Becomes undroppable at <b>[HIS_GRACE_FAMISHED]</b>\
	<br>Will consume you at <b>[HIS_GRACE_CONSUME_OWNER]</b>"
	return ..()

/datum/status_effect/his_grace/on_apply()
	owner.add_stun_absorption(
		source = id,
		priority = 3,
		self_message = span_boldwarning("His Grace protects you from the stun!"),
	)
	owner.add_traits(base_traits, TRAIT_STATUS_EFFECT(id))
	return ..()

/datum/status_effect/his_grace/on_remove()
	owner.remove_stun_absorption(id)
	owner.remove_traits(base_traits, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/his_grace/tick()
	bloodlust = 0
	var/graces = 0
	for(var/obj/item/his_grace/his_grace as anything in owner.get_held_items_of_type(/obj/item/his_grace))
		if(his_grace.bloodthirst > bloodlust)
			bloodlust = his_grace.bloodthirst
		if(his_grace.awakened)
			graces++
	if(!graces)
		owner.apply_status_effect(/datum/status_effect/his_wrath)
		qdel(src)
		return
	var/grace_heal = bloodlust * 0.05
	var/needs_update = FALSE // Optimization, if nothing changes then don't update our owner's health.
	needs_update += owner.adjustBruteLoss(-grace_heal, updating_health = FALSE)
	needs_update += owner.adjustFireLoss(-grace_heal, updating_health = FALSE)
	needs_update += owner.adjustToxLoss(-grace_heal, updating_health = FALSE, forced = TRUE)
	needs_update += owner.adjustOxyLoss(-(grace_heal * 2), updating_health = FALSE)
	needs_update += owner.adjustCloneLoss(-grace_heal, updating_health = FALSE)
	if(needs_update)
		owner.updatehealth()


/datum/status_effect/wish_granters_gift //Fully revives after ten seconds.
	id = "wish_granters_gift"
	duration = 50
	alert_type = /atom/movable/screen/alert/status_effect/wish_granters_gift

/datum/status_effect/wish_granters_gift/on_apply()
	to_chat(owner, span_notice("Death is not your end! The Wish Granter's energy suffuses you, and you begin to rise..."))
	return ..()


/datum/status_effect/wish_granters_gift/on_remove()
	owner.revive(ADMIN_HEAL_ALL, revival_policy = POLICY_ANTAGONISTIC_REVIVAL)
	owner.visible_message(span_warning("[owner] appears to wake from the dead, having healed all wounds!"), span_notice("You have regenerated."))


/atom/movable/screen/alert/status_effect/wish_granters_gift
	name = "Wish Granter's Immortality"
	desc = "You are being resurrected!"
	icon_state = "wish_granter"

/datum/status_effect/cult_master
	id = "The Cult Master"
	duration = STATUS_EFFECT_PERMANENT
	alert_type = null
	on_remove_on_mob_delete = TRUE
	var/alive = TRUE

/datum/status_effect/cult_master/proc/deathrattle()
	if(!QDELETED(GLOB.cult_narsie))
		return //if Nar'Sie is alive, don't even worry about it
	var/area/A = get_area(owner)
	for(var/datum/mind/B as anything in get_antag_minds(/datum/antagonist/cult))
		if(isliving(B.current))
			var/mob/living/M = B.current
			SEND_SOUND(M, sound('sound/effects/hallucinations/veryfar_noise.ogg'))
			to_chat(M, span_cultlarge("The Cult's Master, [owner], has fallen in \the [A]!"))

/datum/status_effect/cult_master/tick()
	if(owner.stat != DEAD && !alive)
		alive = TRUE
		return
	if(owner.stat == DEAD && alive)
		alive = FALSE
		deathrattle()

/datum/status_effect/cult_master/on_remove()
	deathrattle()
	. = ..()

/datum/status_effect/blooddrunk
	id = "blooddrunk"
	duration = 10
	tick_interval = STATUS_EFFECT_NO_TICK // monkestation edit
	alert_type = /atom/movable/screen/alert/status_effect/blooddrunk

/atom/movable/screen/alert/status_effect/blooddrunk
	name = "Blood-Drunk"
	desc = "You are drunk on blood! Your pulse thunders in your ears! Nothing can harm you!" //not true, and the item description mentions its actual effect
	icon_state = "blooddrunk"

/datum/status_effect/blooddrunk/on_apply()
	ADD_TRAIT(owner, TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_STATUS_EFFECT(id))
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.physiology.brute_mod *= 0.1
		human_owner.physiology.burn_mod *= 0.1
		human_owner.physiology.tox_mod *= 0.1
		human_owner.physiology.oxy_mod *= 0.1
		human_owner.physiology.clone_mod *= 0.1
		human_owner.physiology.stamina_mod *= 0.1
	owner.add_stun_absorption(source = id, priority = 4)
	owner.playsound_local(get_turf(owner), 'sound/effects/singlebeat.ogg', 40, 1, use_reverb = FALSE)
	return TRUE

/datum/status_effect/blooddrunk/on_remove()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.physiology.brute_mod *= 10
		human_owner.physiology.burn_mod *= 10
		human_owner.physiology.tox_mod *= 10
		human_owner.physiology.oxy_mod *= 10
		human_owner.physiology.clone_mod *= 10
		human_owner.physiology.stamina_mod *= 10
	REMOVE_TRAIT(owner, TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_STATUS_EFFECT(id))
	owner.remove_stun_absorption(id)

//Used by changelings to rapidly heal
//Heals 10 brute and oxygen damage every second, and 5 fire
//Being on fire will suppress this healing
/datum/status_effect/fleshmend
	id = "fleshmend"
	duration = 10 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/fleshmend
	show_duration = TRUE

/datum/status_effect/fleshmend/on_apply()
	. = ..()
	if(iscarbon(owner))
		var/mob/living/carbon/carbon_owner = owner
		QDEL_LAZYLIST(carbon_owner.all_scars)

	RegisterSignal(owner, COMSIG_LIVING_IGNITED, PROC_REF(on_ignited))
	RegisterSignal(owner, COMSIG_LIVING_EXTINGUISHED, PROC_REF(on_extinguished))

/datum/status_effect/fleshmend/on_creation(mob/living/new_owner, ...)
	. = ..()
	if(!. || !owner || !linked_alert)
		return
	if(owner.on_fire)
		linked_alert.icon_state = "fleshmend_fire"

/datum/status_effect/fleshmend/on_remove()
	UnregisterSignal(owner, list(COMSIG_LIVING_IGNITED, COMSIG_LIVING_EXTINGUISHED))

/datum/status_effect/fleshmend/tick()
	if(owner.on_fire)
		return

	owner.adjustBruteLoss(-10, FALSE)
	owner.adjustFireLoss(-5, FALSE)
	owner.adjustOxyLoss(-10)

/datum/status_effect/fleshmend/proc/on_ignited(datum/source)
	SIGNAL_HANDLER

	linked_alert?.icon_state = "fleshmend_fire"

/datum/status_effect/fleshmend/proc/on_extinguished(datum/source)
	SIGNAL_HANDLER

	linked_alert?.icon_state = "fleshmend"

/atom/movable/screen/alert/status_effect/fleshmend
	name = "Fleshmend"
	desc = "Our wounds are rapidly healing. <i>This effect is prevented if we are on fire.</i>"
	icon_state = "fleshmend"

/datum/status_effect/exercised
	id = "Exercised"
	duration = 15 SECONDS
	status_type = STATUS_EFFECT_REFRESH // New effects will add to total duration
	alert_type = null
	processing_speed = STATUS_EFFECT_NORMAL_PROCESS
	alert_type = /atom/movable/screen/alert/status_effect/exercised
	/// Having any of these reagents in your system extends the duration
	var/static/list/supplementary_reagents_bonus = list(
		/datum/reagent/consumable/ethanol/protein_blend = 10 SECONDS, // protein shakes are very robust
		/datum/reagent/consumable/nutriment/protein = 5 SECONDS,
		/datum/reagent/consumable/nutriment/vitamin = 4 SECONDS,
		/datum/reagent/consumable/milk = 4 SECONDS,
		/datum/reagent/consumable/rice = 3 SECONDS,
		// keep in mind you can eat a raw egg to acquire both these reagents at the same time
		/datum/reagent/consumable/eggwhite = 3 SECONDS,
		/datum/reagent/consumable/eggyolk = 2 SECONDS,
		// weak workout food
		/datum/reagent/consumable/nutraslop = 2 SECONDS, // prison food to bulk up with
		/datum/reagent/consumable/soymilk = 1 SECONDS, // darn vegans!
		// time for the bad stuff
		/datum/reagent/consumable/sugar = -1 SECONDS,
		/datum/reagent/consumable/monkey_energy = -1 SECONDS, // the marketing was a lie
	)

/// Returns how much extra time a workout adds, based on our diet, traits and athletics level
/datum/status_effect/exercised/proc/workout_duration(mob/living/new_owner, bonus_time)
	if(!bonus_time || !new_owner.mind || !iscarbon(new_owner))
		return 0 SECONDS

	var/modifier = 1
	if(HAS_TRAIT(new_owner, TRAIT_HULK))
		modifier += 0.5

	if(HAS_TRAIT(new_owner, TRAIT_STIMMED)) // Naturally produces stimulants to help get you PUMPED
		modifier += 1

	if(HAS_TRAIT(new_owner, TRAIT_FAT)) // less xp until you get into shape
		modifier -= 0.5

	if(new_owner.reagents.has_reagent(/datum/reagent/drug/pumpup)) // steriods? yes please!
		modifier += 3

	var/food_boost = 0
	for(var/datum/reagent/workout_reagent in supplementary_reagents_bonus)
		if(new_owner.reagents.has_reagent(workout_reagent))
			food_boost += supplementary_reagents_bonus[workout_reagent]

	var/skill_level_boost = (new_owner.mind.get_skill_level(/datum/skill/athletics) - 1) * 2 SECONDS
	bonus_time = (bonus_time + food_boost + skill_level_boost) * modifier

	var/exhaustion_limit = new_owner.mind.get_skill_modifier(/datum/skill/athletics, SKILL_VALUE_MODIFIER) + world.time
	if(duration + bonus_time >= exhaustion_limit)
		duration = exhaustion_limit
		to_chat(new_owner, span_userdanger("Your muscles are exhausted! Might be a good idea to sleep..."))
		new_owner.emote("scream")
		return // exhaustion_limit

	return bonus_time

/datum/status_effect/exercised/on_creation(mob/living/new_owner, bonus_time)
	duration += workout_duration(new_owner, bonus_time)
	return ..()

/datum/status_effect/exercised/refresh(mob/living/new_owner, bonus_time)
	duration += workout_duration(new_owner, bonus_time)
	new_owner.clear_mood_event("exercise") // we need to reset the old mood event in case our fitness skill changes
	new_owner.add_mood_event("exercise", /datum/mood_event/exercise, new_owner.mind.get_skill_level(/datum/skill/athletics))

/datum/status_effect/exercised/on_apply()
	owner.add_mood_event("exercise", /datum/mood_event/exercise, owner.mind.get_skill_level(/datum/skill/athletics))
	return ..()

/datum/status_effect/exercised/on_remove()
	owner.clear_mood_event("exercise")

/atom/movable/screen/alert/status_effect/exercised
	name = "Exercise"
	desc = "You feel well exercised! Sleeping will improve your fitness."
	icon_state = "exercised"

//Hippocratic Oath: Applied when the Rod of Asclepius is activated.
/datum/status_effect/hippocratic_oath
	id = "Hippocratic Oath"
	status_type = STATUS_EFFECT_UNIQUE
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = 25
	alert_type = null

	var/datum/component/aura_healing/aura_healing
	var/hand
	var/deathTick = 0

/datum/status_effect/hippocratic_oath/on_apply()
	var/static/list/organ_healing = list(
		ORGAN_SLOT_BRAIN = 1.4,
	)

	aura_healing = owner.AddComponent( \
		/datum/component/aura_healing, \
		range = 7, \
		brute_heal = 1.4, \
		burn_heal = 1.4, \
		toxin_heal = 1.4, \
		suffocation_heal = 1.4, \
		stamina_heal = 1.4, \
		clone_heal = 0.4, \
		simple_heal = 1.4, \
		organ_healing = organ_healing, \
		healing_color = "#375637", \
	)

	//Makes the user passive, it's in their oath not to harm!
	ADD_TRAIT(owner, TRAIT_PACIFISM, HIPPOCRATIC_OATH_TRAIT)
	ADD_TRAIT(owner, TRAIT_PERFECT_SURGEON, HIPPOCRATIC_OATH_TRAIT)
	var/datum/atom_hud/med_hud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	med_hud.show_to(owner)
	return ..()

/datum/status_effect/hippocratic_oath/on_remove()
	QDEL_NULL(aura_healing)
	REMOVE_TRAIT(owner, TRAIT_PACIFISM, HIPPOCRATIC_OATH_TRAIT)
	REMOVE_TRAIT(owner, TRAIT_PERFECT_SURGEON, HIPPOCRATIC_OATH_TRAIT)
	var/datum/atom_hud/med_hud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	med_hud.hide_from(owner)

/datum/status_effect/hippocratic_oath/get_examine_text()
	return span_notice("[owner.p_they(TRUE)] to have an aura of healing and helpfulness about [owner.p_them()].")

/datum/status_effect/hippocratic_oath/tick()
	if(owner.stat == DEAD)
		if(deathTick < 4)
			deathTick += 1
		else
			consume_owner()
	else
		if(iscarbon(owner))
			var/mob/living/carbon/itemUser = owner
			var/obj/item/heldItem = itemUser.get_item_for_held_index(hand)
			if(heldItem == null || heldItem.type != /obj/item/rod_of_asclepius) //Checks to make sure the rod is still in their hand
				var/obj/item/rod_of_asclepius/newRod = new(itemUser.loc)
				newRod.activated()
				if(!itemUser.has_hand_for_held_index(hand))
					//If user does not have the corresponding hand anymore, give them one and return the rod to their hand
					if(((hand % 2) == 0))
						var/obj/item/bodypart/L = itemUser.newBodyPart(BODY_ZONE_R_ARM, FALSE, FALSE)
						if(L.try_attach_limb(itemUser))
							L.update_limb(is_creating = TRUE)
							itemUser.update_body_parts()
							itemUser.put_in_hand(newRod, hand, forced = TRUE)
						else
							qdel(L)
							consume_owner() //we can't regrow, abort abort
							return
					else
						var/obj/item/bodypart/L = itemUser.newBodyPart(BODY_ZONE_L_ARM, FALSE, FALSE)
						if(L.try_attach_limb(itemUser))
							L.update_limb(is_creating = TRUE)
							itemUser.update_body_parts()
							itemUser.put_in_hand(newRod, hand, forced = TRUE)
						else
							qdel(L)
							consume_owner() //see above comment
							return
					to_chat(itemUser, span_notice("Your arm suddenly grows back with the Rod of Asclepius still attached!"))
				else
					//Otherwise get rid of whatever else is in their hand and return the rod to said hand
					itemUser.put_in_hand(newRod, hand, forced = TRUE)
					to_chat(itemUser, span_notice("The Rod of Asclepius suddenly grows back out of your arm!"))
			//Because a servant of medicines stops at nothing to help others, lets keep them on their toes and give them an additional boost.
			if(itemUser.health < itemUser.maxHealth)
				new /obj/effect/temp_visual/heal(get_turf(itemUser), "#375637")
			itemUser.adjustBruteLoss(-1.5)
			itemUser.adjustFireLoss(-1.5)
			itemUser.adjustToxLoss(-1.5, forced = TRUE) //Because Slime People are people too
			itemUser.adjustOxyLoss(-1.5, forced = TRUE)
			itemUser.stamina.adjust(1.5)
			itemUser.adjustOrganLoss(ORGAN_SLOT_BRAIN, -1.5)
			itemUser.adjustCloneLoss(-0.5) //Becasue apparently clone damage is the bastion of all health

/datum/status_effect/hippocratic_oath/proc/consume_owner()
	owner.visible_message(span_notice("[owner]'s soul is absorbed into the rod, relieving the previous snake of its duty."))
	var/list/chems = list(/datum/reagent/medicine/sal_acid, /datum/reagent/medicine/c2/convermol, /datum/reagent/medicine/oxandrolone)
	var/mob/living/basic/snake/spawned = new(owner.loc, pick(chems))
	spawned.name = "Asclepius's Snake"
	spawned.real_name = "Asclepius's Snake"
	spawned.desc = "A mystical snake previously trapped upon the Rod of Asclepius, now freed of its burden. Unlike the average snake, its bites contain chemicals with minor healing properties."
	new /obj/effect/decal/cleanable/ash(owner.loc)
	new /obj/item/rod_of_asclepius(owner.loc)
	owner.investigate_log("has been consumed by the Rod of Asclepius.", INVESTIGATE_DEATHS)
	qdel(owner)


/datum/status_effect/good_music
	id = "Good Music"
	alert_type = null
	duration = 6 SECONDS
	tick_interval = 1 SECONDS
	status_type = STATUS_EFFECT_REFRESH

/datum/status_effect/good_music/tick()
	if(!HAS_TRAIT(owner, TRAIT_DEAF))
		owner.adjust_dizzy(-4 SECONDS)
		owner.adjust_jitter(-4 SECONDS)
		owner.adjust_confusion(-1 SECONDS)
		owner.add_mood_event("goodmusic", /datum/mood_event/goodmusic)

/atom/movable/screen/alert/status_effect/regenerative_core
	name = "Regenerative Core Tendrils"
	desc = "You can move faster than your broken body could normally handle!"
	icon_state = "regenerative_core"

/datum/status_effect/regenerative_core
	id = "Regenerative Core"
	duration = 1 MINUTES
	status_type = STATUS_EFFECT_REPLACE
	alert_type = /atom/movable/screen/alert/status_effect/regenerative_core
	show_duration = TRUE
	processing_speed = STATUS_EFFECT_PRIORITY

/datum/status_effect/regenerative_core/on_apply()
	ADD_TRAIT(owner, TRAIT_IGNOREDAMAGESLOWDOWN, STATUS_EFFECT_TRAIT)
	owner.heal_overall_damage(brute = 25, burn = 25, updating_health = FALSE) // fully_heal always calls updatehealth anyways
	owner.fully_heal(HEAL_CC_STATUS|HEAL_TEMP)
	return TRUE

/datum/status_effect/regenerative_core/on_remove()
	REMOVE_TRAIT(owner, TRAIT_IGNOREDAMAGESLOWDOWN, STATUS_EFFECT_TRAIT)

/datum/status_effect/lightningorb
	id = "Lightning Orb"
	duration = 30 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/lightningorb
	show_duration = TRUE

/datum/status_effect/lightningorb/on_apply()
	. = ..()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/yellow_orb)
	to_chat(owner, span_notice("You feel fast!"))

/datum/status_effect/lightningorb/on_remove()
	. = ..()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/yellow_orb)
	to_chat(owner, span_notice("You slow down."))

/atom/movable/screen/alert/status_effect/lightningorb
	name = "Lightning Orb"
	desc = "The speed surges through you!"
	icon_state = "lightningorb"

/datum/status_effect/mayhem
	id = "Mayhem"
	duration = 1 MINUTES
	/// The chainsaw spawned by the status effect
	var/obj/item/chainsaw/doomslayer/chainsaw

/datum/status_effect/mayhem/on_apply()
	. = ..()
	to_chat(owner, "<span class='reallybig redtext'>RIP AND TEAR</span>")
	SEND_SOUND(owner, sound('sound/effects/hallucinations/veryfar_noise.ogg'))
	owner.cause_hallucination( \
		/datum/hallucination/delusion/preset/demon, \
		"[id] status effect", \
		duration = duration, \
		affects_us = FALSE, \
		affects_others = TRUE, \
		skip_nearby = FALSE, \
		play_wabbajack = FALSE, \
	)

	owner.drop_all_held_items()

	if(iscarbon(owner))
		chainsaw = new(get_turf(owner))
		ADD_TRAIT(chainsaw, TRAIT_NODROP, TRAIT_STATUS_EFFECT(id))
		chainsaw.item_flags |= DROPDEL // monkestation addition
		chainsaw.resistance_flags |= INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF // monkestation addition
		owner.put_in_hands(chainsaw, forced = TRUE)
		chainsaw.attack_self(owner)
		//owner.reagents.add_reagent(/datum/reagent/medicine/adminordrazine, 25) MONKESTATION REMOVAL

	owner.log_message("entered a blood frenzy", LOG_ATTACK)
	to_chat(owner, span_warning("KILL, KILL, KILL! YOU HAVE NO ALLIES ANYMORE, KILL THEM ALL!"))

	var/datum/client_colour/colour = owner.add_client_colour(/datum/client_colour/bloodlust)
	QDEL_IN(colour, 1.1 SECONDS)
	return TRUE

/datum/status_effect/mayhem/on_remove()
	. = ..()
	to_chat(owner, span_notice("Your bloodlust seeps back into the bog of your subconscious and you regain self control."))
	owner.log_message("exited a blood frenzy", LOG_ATTACK)
	QDEL_NULL(chainsaw)

/datum/status_effect/speed_boost
	id = "speed_boost"
	duration = 2 SECONDS
	status_type = STATUS_EFFECT_REPLACE
	show_duration = TRUE
	alert_type = null
	//negative speeds up, positive slows down. -1 is default speedup
	var/slowdown = -1

/datum/status_effect/speed_boost/on_creation(mob/living/new_owner, set_duration, multiplier)
	if(multiplier)
		slowdown = multiplier
	if(isnum(set_duration))
		duration = set_duration
	. = ..()

/datum/status_effect/speed_boost/on_apply()
	var/datum/movespeed_modifier/status_speed_boost/newboost = new /datum/movespeed_modifier/status_speed_boost
	newboost.multiplicative_slowdown = slowdown
	owner.add_movespeed_modifier(newboost, update = TRUE)
	return ..()

/datum/status_effect/speed_boost/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_speed_boost, update = TRUE)

/datum/movespeed_modifier/status_speed_boost
	multiplicative_slowdown = 0

///this buff provides a max health buff and a heal.
/datum/status_effect/limited_buff/health_buff
	id = "health_buff"
	alert_type = null
	///This var stores the mobs max health when the buff was first applied, and determines the size of future buffs.database.database.
	var/historic_max_health
	///This var determines how large the health buff will be. health_buff_modifier * historic_max_health * stacks
	var/health_buff_modifier = 0.1 //translate to a 10% buff over historic health per stack
	///This modifier multiplies the healing by the effect.
	var/healing_modifier = 2
	///If the mob has a low max health, we instead use this flat value to increase max health and calculate any heal.
	var/fragile_mob_health_buff = 10

/datum/status_effect/limited_buff/health_buff/on_creation(mob/living/new_owner)
	historic_max_health = new_owner.maxHealth
	. = ..()

/datum/status_effect/limited_buff/health_buff/on_apply()
	. = ..()
	var/health_increase = round(max(fragile_mob_health_buff, historic_max_health * health_buff_modifier))
	owner.maxHealth += health_increase
	owner.balloon_alert_to_viewers("health buffed")
	to_chat(owner, span_nicegreen("You feel healthy, like if your body is little stronger than it was a moment ago."))

	if(isanimal(owner))	//dumb animals have their own proc for healing.
		var/mob/living/simple_animal/healthy_animal = owner
		healthy_animal.adjustHealth(-(health_increase * healing_modifier))
	else
		owner.adjustBruteLoss(-(health_increase * healing_modifier))

/datum/status_effect/limited_buff/health_buff/maxed_out()
	. = ..()
	to_chat(owner, span_warning("You don't feel any healthier."))

/datum/status_effect/nest_sustenance
	id = "nest_sustenance"
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = 0.4 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/nest_sustenance

/datum/status_effect/nest_sustenance/tick(seconds_between_ticks, times_fired)
	. = ..()

	if(owner.stat == DEAD) //If the victim has died due to complications in the nest
		qdel(src)
		return

	owner.adjustBruteLoss(-2 * seconds_between_ticks, updating_health = FALSE)
	owner.adjustFireLoss(-2 * seconds_between_ticks, updating_health = FALSE)
	owner.adjustOxyLoss(-4 * seconds_between_ticks, updating_health = FALSE)
	owner.stamina.adjust(4 * seconds_between_ticks)
	owner.adjust_bodytemperature(BODYTEMP_NORMAL, 0, BODYTEMP_NORMAL) //Won't save you from the void of space, but it will stop you from freezing or suffocating in low pressure


/atom/movable/screen/alert/status_effect/nest_sustenance
	name = "Nest Vitalization"
	desc = "The resin seems to pulsate around you. It seems to be sustaining your vital functions. You feel ill..."
	icon_state = "nest_life"

/**
 * Granted to wizards upon satisfying the cheese sacrifice during grand rituals.
 * Halves incoming damage and makes the owner stun immune, damage slow immune, levitating(even in space and hyperspace!) and glowing.
 */
/datum/status_effect/blessing_of_insanity
	id = "blessing_of_insanity"
	duration = STATUS_EFFECT_PERMANENT
	tick_interval = STATUS_EFFECT_NO_TICK
	alert_type = /atom/movable/screen/alert/status_effect/blessing_of_insanity

/atom/movable/screen/alert/status_effect/blessing_of_insanity
	name = "Blessing of Insanity"
	desc = "Your devotion to madness has improved your resilience to all damage and you gain the power to levitate!"
	//no screen alert - the gravity already throws one

/datum/status_effect/blessing_of_insanity/on_apply()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		var/datum/physiology/owner_physiology = human_owner.physiology
		owner_physiology.brute_mod *= 0.5
		owner_physiology.burn_mod *= 0.5
		owner_physiology.tox_mod *= 0.5
		owner_physiology.oxy_mod *= 0.5
		owner_physiology.clone_mod *= 0.5
		owner_physiology.stamina_mod *= 0.5
	owner.add_filter("mad_glow", 2, list("type" = "outline", "color" = "#eed811c9", "size" = 2))
	owner.AddElement(/datum/element/forced_gravity, 0)
	owner.AddElement(/datum/element/simple_flying)
	owner.add_stun_absorption(source = id, priority = 4)
	add_traits(list(TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_FREE_HYPERSPACE_MOVEMENT), TRAIT_STATUS_EFFECT(id))
	owner.playsound_local(get_turf(owner), 'sound/effects/chemistry/ahaha.ogg', vol = 100, vary = TRUE, use_reverb = TRUE)
	return TRUE

/datum/status_effect/blessing_of_insanity/on_remove()
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		var/datum/physiology/owner_physiology = human_owner.physiology
		owner_physiology.brute_mod *= 2
		owner_physiology.burn_mod *= 2
		owner_physiology.tox_mod *= 2
		owner_physiology.oxy_mod *= 2
		owner_physiology.clone_mod *= 2
		owner_physiology.stamina_mod *= 2
	owner.remove_filter("mad_glow")
	owner.RemoveElement(/datum/element/forced_gravity, 0)
	owner.RemoveElement(/datum/element/simple_flying)
	owner.remove_stun_absorption(id)
	owner.remove_traits(list(TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_FREE_HYPERSPACE_MOVEMENT), TRAIT_STATUS_EFFECT(id))

/// Gives you a brief period of anti-gravity
/datum/status_effect/jump_jet
	id = "jump_jet"
	alert_type = null
	duration = 5 SECONDS

/datum/status_effect/jump_jet/on_apply()
	owner.AddElement(/datum/element/forced_gravity, 0)
	return TRUE

/datum/status_effect/jump_jet/on_remove()
	owner.RemoveElement(/datum/element/forced_gravity, 0)

/datum/status_effect/time_dilation //used by darkspawn; greatly increases action times etc
	id = "time_dilation"
	duration = 60 SECONDS
	alert_type = /atom/movable/screen/alert/status_effect/time_dilation

/datum/status_effect/time_dilation/get_examine_text()
	return span_notice("[owner.p_they(TRUE)] seem[owner.p_s()] is moving jerkily and unpredictably!")

/datum/status_effect/time_dilation/on_apply()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/time_dilation)
	owner.next_move_modifier *= 0.5 // For the duration of this you move and attack faster
	owner.ignore_slowdown(id)
	return TRUE

/datum/status_effect/time_dilation/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/time_dilation)
	owner.next_move_modifier *= 2
	owner.unignore_slowdown(id)

/atom/movable/screen/alert/status_effect/time_dilation
	name = "Time Dilation"
	desc = "Your actions are twice as fast, and the delay between them is halved."
	icon = 'icons/mob/actions/actions_darkspawn.dmi'
	icon_state = "time_dilation"

/datum/movespeed_modifier/time_dilation
	multiplicative_slowdown = -0.5

/datum/movespeed_modifier/mayhem
	multiplicative_slowdown = -0.6

/atom/movable/screen/alert/status_effect/mayhem
	name = span_cult("Mayhem")
	desc = span_bolddanger("RIP AND TEAR!!")
	icon = 'icons/obj/weapons/chainsaw.dmi'
	icon_state = "chainsaw_on"
	alerttooltipstyle = "cult"

/datum/status_effect/mayhem
	show_duration = TRUE
	tick_interval = STATUS_EFFECT_NO_TICK // Just pass me the SSfastprocess ticks please.

	alert_type = /atom/movable/screen/alert/status_effect/mayhem

	var/list/traits = list(
		TRAIT_NO_SPRINT, // It makes you go really fast already, also makes you focus more on hitting people.
		TRAIT_IGNOREDAMAGESLOWDOWN,
		TRAIT_SLEEPIMMUNE,
		TRAIT_NOSOFTCRIT,
		TRAIT_NOHARDCRIT,
		TRAIT_NOCRITOVERLAY,
	)

/datum/status_effect/mayhem/on_remove()
	. = ..()

	owner.remove_movespeed_modifier(/datum/movespeed_modifier/mayhem)
	owner.remove_client_colour(/datum/client_colour/mayhem)

	owner.remove_traits(traits, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/mayhem/on_apply()
	. = ..()

	owner.SetAllImmobility(0)
	owner.set_resting(FALSE, silent = TRUE, instant = TRUE)

	owner.add_traits(traits, TRAIT_STATUS_EFFECT(id))

	owner.add_movespeed_modifier(/datum/movespeed_modifier/mayhem)

	addtimer(CALLBACK(owner, TYPE_PROC_REF(/mob, add_client_colour), /datum/client_colour/mayhem), 2.1 SECONDS) // So that it lines up with the bloodlust colour perfectly.

	if(!ishuman(owner))
		return

	var/mob/living/carbon/human/user = owner

	if(user.handcuffed)
		shatter(user, ITEM_SLOT_HANDCUFFED)

	if(user.legcuffed)
		shatter(user, ITEM_SLOT_LEGCUFFED)

	if(user.wear_suit?.breakouttime)
		shatter(user, ITEM_SLOT_OCLOTHING)

/datum/status_effect/mayhem/proc/shatter(mob/living/carbon/human/user, slot)
	var/obj/item/restraints = user.get_item_by_slot(slot)

	owner.visible_message(
		message = span_warning("[user] shatters [user.p_their()] [restraints.name]!"),
		self_message = span_notice("You shatter your [restraints.name]!"),
		blind_message = span_hear("You hear something shatter!")
	)

	qdel(restraints)

/datum/status_effect/mayhem/tick(seconds_between_ticks, times_fired) // Replacement for the Adminordazine it used before.
	. = ..()

	var/healing_amount = 5 * seconds_between_ticks

	owner.heal_overall_damage(healing_amount, healing_amount, STAMINA_MAX / 10 * seconds_between_ticks, updating_health = FALSE)
	owner.adjustToxLoss(-healing_amount, updating_health = FALSE)
	owner.adjustOxyLoss(-healing_amount, updating_health = FALSE)

	owner.blood_volume = min(owner.blood_volume + BLOOD_VOLUME_NORMAL / 10 * seconds_between_ticks, BLOOD_VOLUME_NORMAL)

	if(iscarbon(owner))
		var/mob/living/carbon/user = owner
		if(length(user.all_wounds) && SPT_PROB(20, seconds_between_ticks))
			qdel(pick(user.all_wounds))
			to_chat(user, span_green("One of your ailments leaves you.")) // Static message so it gets collapsed in chat.

	owner.updatehealth() // Because we healed, what, 5 different damage types on SSfastprocess, this is way more efficient.

//used by the garibaldi cocktail to grant revolutionaries wound resistance and fearlessness
/datum/status_effect/rev_resilience
	id = "rev_resilience"
	duration = 5 SECONDS //gets refreshed by metabolism
	status_type = STATUS_EFFECT_REFRESH
	alert_type = null

/datum/status_effect/rev_resilience/on_apply()
	to_chat(owner, span_warning("You feel your revolutionary spirit surging! You feel like nothing the oppressors could throw at you could wound your pride!"))
	owner.add_traits(list(TRAIT_HARDLY_WOUNDED,TRAIT_ANALGESIA,TRAIT_FEARLESS), TRAIT_STATUS_EFFECT(id))
	return TRUE

/datum/status_effect/rev_resilience/on_remove()
	to_chat(owner, span_notice("You feel your surge of revolutionary zeal fade. You hope you don't get shot in the foot..."))
	owner.remove_traits(list(TRAIT_HARDLY_WOUNDED,TRAIT_ANALGESIA,TRAIT_FEARLESS), TRAIT_STATUS_EFFECT(id))

/// Heal in darkness and potentially trigger other effects, persists for a short duration after leaving
/datum/status_effect/shadow_regeneration
	id = "shadow_regeneration"
	duration = 2 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/shadow_regeneration

/datum/status_effect/shadow_regeneration/on_apply()
	. = ..()
	if (!.)
		return FALSE
	heal_owner()
	return TRUE

/datum/status_effect/shadow_regeneration/refresh(effect)
	. = ..()
	heal_owner()

/// Regenerate health whenever this status effect is applied or reapplied
/datum/status_effect/shadow_regeneration/proc/heal_owner()
	owner.heal_overall_damage(brute = 1, burn = 1, required_bodytype = BODYTYPE_ORGANIC)

/atom/movable/screen/alert/status_effect/shadow_regeneration
	name = "Shadow Regeneration"
	desc = "Bathed in soothing darkness, you will slowly heal yourself."
	icon_state = "lightless"

/// Makes the mob immune to radiation for a short bit to help with safely spawning in hazardous areas
/datum/status_effect/radiation_immunity
	id = "radiation_immunity"
	duration = 1 MINUTES
	show_duration = TRUE
	alert_type = null

/datum/status_effect/radiation_immunity/on_apply()
	ADD_TRAIT(owner, TRAIT_RADIMMUNE, TRAIT_STATUS_EFFECT(id))
	return TRUE

/datum/status_effect/radiation_immunity/on_remove()
	REMOVE_TRAIT(owner, TRAIT_RADIMMUNE, TRAIT_STATUS_EFFECT(id))

/datum/status_effect/radiation_immunity/radnebula
	alert_type = /atom/movable/screen/alert/status_effect/radiation_immunity

/atom/movable/screen/alert/status_effect/radiation_immunity
	name = "Radiation shielding"
	desc = "You're immune to radiation, get settled quick!"
	icon_state = "radiation_shield"

/// Applies desensitized mood modifier to the mob, carrying between mind transfers
/datum/status_effect/desensitized
	id = "desensitized"
	duration = STATUS_EFFECT_PERMANENT
	status_type = STATUS_EFFECT_MULTIPLE
	alert_type = null
	/// How much to multiply desensitization level by
	var/magnitude = 1.0
	/// Effect ID for removal purposes
	var/effect_id

/datum/status_effect/desensitized/on_creation(mob/living/new_owner, effect_id, magnitude)
	src.effect_id = effect_id
	src.magnitude = max(DESENSITIZED_MINIMUM, magnitude)
	return ..()

/datum/status_effect/desensitized/on_apply()
	owner.mind?.desensitized_level *= magnitude
	RegisterSignal(owner, COMSIG_MOB_MIND_TRANSFERRED_INTO, PROC_REF(add_magnitude))
	RegisterSignal(owner, COMSIG_MOB_MIND_TRANSFERRED_OUT_OF, PROC_REF(remove_magnitude))
	return TRUE

/datum/status_effect/desensitized/on_remove()
	owner.mind?.desensitized_level /= magnitude
	UnregisterSignal(owner, list(COMSIG_MOB_MIND_TRANSFERRED_INTO, COMSIG_MOB_MIND_TRANSFERRED_OUT_OF))

/datum/status_effect/desensitized/before_remove(effect_id, magnitude)
	if(istext(src.effect_id) && istext(effect_id)) // if an id is set, they must match
		return src.effect_id == effect_id
	if(isnum(magnitude)) // otherwise if a magnitude is passed, it must match
		return src.magnitude == magnitude
	return FALSE

/datum/status_effect/desensitized/proc/add_magnitude(datum/source, mob/living/old_body, datum/mind/swapping)
	SIGNAL_HANDLER
	swapping.desensitized_level *= magnitude

/datum/status_effect/desensitized/proc/remove_magnitude(datum/source, mob/living/old_body, datum/mind/swapping)
	SIGNAL_HANDLER
	swapping.desensitized_level /= magnitude

/datum/status_effect/quickdraw
	id = "quickdraw"
	duration = 3 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/quickdraw
	show_duration = TRUE

/datum/status_effect/quickdraw/on_apply()
	ADD_TRAIT(owner, TRAIT_DOUBLE_TAP, TRAIT_STATUS_EFFECT(id))
	return TRUE

/datum/status_effect/quickdraw/on_remove()
	REMOVE_TRAIT(owner, TRAIT_DOUBLE_TAP, TRAIT_STATUS_EFFECT(id))

/atom/movable/screen/alert/status_effect/quickdraw
	name = "High Noon"
	desc = "It's high noon... you can fire twice as fast!"
	icon = 'icons/hud/quickdraw_alerts.dmi'
	icon_state = "quickdraw"

/datum/status_effect/quickdraw_cooldown
	id = "quickdraw_cooldown"
	duration = 10 SECONDS
	status_type = STATUS_EFFECT_REFRESH
	alert_type = /atom/movable/screen/alert/status_effect/quickdraw_cooldown
	show_duration = TRUE
	/// I made the cooldown alert have the revolver cylinder slowly load as the timer decreases pretty neat huh
	tick_interval = 1.5 SECONDS
	/// How many chambers the alert's cylinder has, it has an icon for each count from 0 up to this
	var/chambers = 6
	var/loaded = 0

/datum/status_effect/quickdraw_cooldown/tick(seconds_between_ticks)
	loaded = min(loaded + 1, chambers)
	linked_alert?.set_severity(loaded)

/atom/movable/screen/alert/status_effect/quickdraw_cooldown
	name = "Hand Steady"
	desc = "Your hands are still shaking from the last draw. You can't quickdraw again yet."
	icon = 'icons/hud/quickdraw_alerts.dmi'
	icon_state = "quickdraw_cooldown0"
	base_icon_state = "quickdraw_cooldown"
