//Fast and regenerates... but can only speak like an abductor
/datum/species/golem/alloy
	name = "Alien Alloy Golem"
	id = SPECIES_GOLEM_ALIEN
	fixed_mut_color = "#333333"
	meat = /obj/item/stack/sheet/mineral/abductor
	mutanttongue = /obj/item/organ/internal/tongue/abductor
	info_text = "As an <span class='danger'>Alloy Golem</span>, you are made of advanced alien materials: you are faster and regenerate over time. You are, however, only able to be heard by other alloy golems."
	prefix = "Alien"
	special_names = list("Outsider", "Technology", "Watcher", "Stranger") //ominous and unknown
	examine_limb_id = SPECIES_GOLEM

/datum/species/golem/alloy/on_species_gain(mob/living/carbon/human/human_who_gained_species, datum/species/old_species, pref_load)
	. = ..()
	RegisterSignal(human_who_gained_species, COMSIG_LIVING_LIFE, PROC_REF(on_life))
	// never took the no-breath crit damage before it moved into human Life()
	ADD_TRAIT(human_who_gained_species, TRAIT_NOCRITDAMAGE, SPECIES_TRAIT)

/datum/species/golem/alloy/on_species_loss(mob/living/carbon/human/human, datum/species/new_species, pref_load)
	. = ..()
	UnregisterSignal(human, COMSIG_LIVING_LIFE)
	REMOVE_TRAIT(human, TRAIT_NOCRITDAMAGE, SPECIES_TRAIT)

//Regenerates because self-repairing super-advanced alien tech
/datum/species/golem/alloy/proc/on_life(mob/living/carbon/human/H, seconds_per_tick, times_fired)
	SIGNAL_HANDLER
	if(H.stat == DEAD || HAS_TRAIT(H, TRAIT_STASIS))
		return
	H.heal_overall_damage(brute = 1 * seconds_per_tick, burn = 1 * seconds_per_tick, required_bodytype = BODYTYPE_ORGANIC)
	H.adjustToxLoss(-1 * seconds_per_tick)
	H.adjustOxyLoss(-1 * seconds_per_tick)
