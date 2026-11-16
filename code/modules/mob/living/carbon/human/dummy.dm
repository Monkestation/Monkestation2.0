/mob/living/carbon/human/dummy
	real_name = "Test Dummy"
	mouse_drag_pointer = MOUSE_INACTIVE_POINTER
	visual_only_organs = TRUE
	var/in_use = FALSE

INITIALIZE_IMMEDIATE(/mob/living/carbon/human/dummy)

/mob/living/carbon/human/dummy/Initialize(mapload, datum/species/species)
	. = ..()
	add_traits(list(TRAIT_GODMODE, TRAIT_NO_TELEPORT), INNATE_TRAIT)

/mob/living/carbon/human/dummy/Destroy()
	in_use = FALSE
	return ..()

// no reason for these to ever be hearing sensitive, it just wastes time on spatial grid stuff
/mob/living/carbon/human/dummy/become_hearing_sensitive(trait_source)
	return

/mob/living/carbon/human/dummy/Life(seconds_per_tick = SSMOBS_DT, times_fired)
	return

/mob/living/carbon/human/dummy/attach_rot(mapload)
	return

/mob/living/carbon/human/dummy/set_species(datum/species/mrace, icon_update = TRUE, pref_load = FALSE)
	harvest_organs()
	return ..()

/mob/living/carbon/human/dummy/med_hud_set_health()
	return

/mob/living/carbon/human/dummy/med_hud_set_status()
	return

/mob/living/carbon/human/dummy/on_can_hear_music_trait_gain(datum/source)
	return

/mob/living/carbon/human/dummy/on_can_hear_music_trait_loss(datum/source)
	return

///Let's extract our dummies organs and limbs for storage, to reduce the cache missed that spamming a dummy cause
/mob/living/carbon/human/dummy/proc/harvest_organs()
	for(var/slot in list(ORGAN_SLOT_BRAIN, ORGAN_SLOT_HEART, ORGAN_SLOT_LUNGS, ORGAN_SLOT_APPENDIX, \
		ORGAN_SLOT_EYES, ORGAN_SLOT_EARS, ORGAN_SLOT_TONGUE, ORGAN_SLOT_LIVER, ORGAN_SLOT_SPLEEN, ORGAN_SLOT_STOMACH))
		var/obj/item/organ/current_organ = get_organ_slot(slot) //Time to cache it lads
		if(current_organ)
			current_organ.Remove(src, special = TRUE) //Please don't somehow kill our dummy
			SSwardrobe.stash_object(current_organ)

	var/datum/species/current_species = dna.species
	for(var/organ_path in current_species.mutant_organs)
		var/obj/item/organ/current_organ = get_organ_by_type(organ_path)
		if(current_organ)
			current_organ.Remove(src, special = TRUE) //Please don't somehow kill our dummy
			SSwardrobe.stash_object(current_organ)

//Instead of just deleting our equipment, we save what we can and reinsert it into SSwardrobe's store
//Hopefully this makes preference reloading not the worst thing ever
/mob/living/carbon/human/dummy/delete_equipment()
	var/list/items_to_check = get_equipped_items(INCLUDE_POCKETS) + held_items
	var/list/to_nuke = list() //List of items queued for deletion, can't qdel them before iterating their contents in case they hold something
	///Travel to the bottom of the contents chain, expanding it out
	for(var/i = 1; i <= length(items_to_check); i++) //Needs to be a c style loop since it can expand
		var/obj/item/checking = items_to_check[i]
		if(QDELETED(checking)) //Nulls in the list, depressing
			continue
		if(!isitem(checking)) //What the fuck are you on
			to_nuke += checking
			continue

		var/list/contents = checking.contents
		if(length(contents))
			items_to_check |= contents //Please don't make an infinite loop somehow thx
			to_nuke += checking //Goodbye
			continue

		//I'm making the bet that if you're empty of other items you're not going to OOM if reapplied. I assume you're here because I was wrong
		if(ismob(checking.loc))
			var/mob/checkings_owner = checking.loc
			checkings_owner.temporarilyRemoveItemFromInventory(checking, TRUE) //Clear out of there yeah?
		SSwardrobe.stash_object(checking)

	for(var/obj/item/delete as anything in to_nuke)
		qdel(delete)

/mob/living/carbon/human/dummy/has_equipped(obj/item/item, slot, initial = FALSE)
	SHOULD_CALL_PARENT(FALSE) // assuming direct control
	item.item_flags |= IN_INVENTORY
	if(!item.visual_equipped(src, slot, initial))
		return FALSE

	add_item_coverage(item)
	return TRUE

/mob/living/carbon/human/dummy/proc/wipe_state()
	delete_equipment()
	cut_overlays(TRUE)

/mob/living/carbon/human/dummy/setup_human_dna()
	randomize_human(src, randomize_mutations = FALSE)

/mob/living/carbon/human/dummy/log_mob_tag(text)
	return

/// Takes in an accessory list and returns the first entry from that list, ensuring that we dont return SPRITE_ACCESSORY_NONE in the process.
/proc/get_consistent_feature_entry(list/accessory_feature_list)
	var/consistent_entry = (accessory_feature_list- SPRITE_ACCESSORY_NONE)[1]
	ASSERT(!isnull(consistent_entry))
	return consistent_entry

/proc/create_consistent_human_dna(mob/living/carbon/human/target)
	/* monkestation removal
	target.dna.features["mcolor"] = COLOR_VIBRANT_LIME
	target.dna.features["ethcolor"] = COLOR_WHITE
	*/
	target.dna.features[FEATURE_LIZARD_MARKINGS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_LIZARD_MARKINGS])
	target.dna.features[FEATURE_EARS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_EARS])
	target.dna.features[FEATURE_FRILLS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_FRILLS])
	target.dna.features[FEATURE_HORNS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_HORNS])
	target.dna.features[FEATURE_MOTH_ANTENNAE] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_MOTH_ANTENNAE])
	target.dna.features[FEATURE_MOTH_MARKINGS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_MOTH_MARKINGS])
	target.dna.features[FEATURE_MOTH_WINGS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_MOTH_WINGS])
	target.dna.features[FEATURE_SNOUT] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_SNOUT])
	target.dna.features[FEATURE_SPINES] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_SPINES])
	target.dna.features[FEATURE_TAIL_CAT] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_TAIL_CAT]) // it's a lie
	target.dna.features[FEATURE_TAIL_LIZARD] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_TAIL_LIZARD])
	target.dna.features[FEATURE_TAIL_SHADEKIN] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_TAIL_SHADEKIN])
	target.dna.features[FEATURE_EARS_SHADEKIN] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_EARS_SHADEKIN])
	target.dna.features[FEATURE_TAIL_MONKEY] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_TAIL_MONKEY])
	target.dna.features[FEATURE_TAIL_FISH] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_TAIL_FISH])
	target.dna.features[FEATURE_POD_HAIR] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_POD_HAIR])
	target.dna.features[FEATURE_FUR] = COLOR_MONKEY_BROWN //Monkestation Addition
	target.dna.features[FEATURE_ETHEREAL_HORNS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ETHEREAL_HORNS]) //Monkestation Addition
	target.dna.features[FEATURE_ETHEREAL_TAIL] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ETHEREAL_TAIL]) //Monkestation Addition
	target.dna.features[FEATURE_IPC_SCREEN] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_IPC_SCREEN]) //Monkestation Addition
	target.dna.features[FEATURE_IPC_CHASSIS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_IPC_CHASSIS]) //Monkestation Addition
	target.dna.features[FEATURE_IPC_ANTENNA] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_IPC_ANTENNA]) //Monkestation Addition
	target.dna.features[FEATURE_ANIME_TOP] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ANIME_TOP]) //Monkestation Addition
	target.dna.features[FEATURE_ANIME_MIDDLE] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ANIME_MIDDLE]) //Monkestation Addition
	target.dna.features[FEATURE_ANIME_BOTTOM] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ANIME_BOTTOM]) //Monkestation Addition
	target.dna.features[FEATURE_ANIME_HALO] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ANIME_HALO])
	target.dna.features[FEATURE_ARACHNID_APPENDAGES] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ARACHNID_APPENDAGES]) //Monkestation Addition
	target.dna.features[FEATURE_ARACHNID_CHELICERAE] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ARACHNID_CHELICERAE]) //Monkestation Addition
	target.dna.features[FEATURE_GOBLIN_EARS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_GOBLIN_EARS]) //Monkestation Addition
	target.dna.features[FEATURE_GOBLIN_NOSE] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_GOBLIN_NOSE]) //Monkestation Addition
	target.dna.features[FEATURE_FLORAN_LEAVES] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_FLORAN_LEAVES]) //Monkestation Addition
	target.dna.features[FEATURE_SATYR_FLUFF] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_SATYR_FLUFF]) //Monkestation Addition
	target.dna.features[FEATURE_SATYR_TAIL] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_SATYR_TAIL]) //Monkestation Addition
	target.dna.features[FEATURE_SATYR_HORNS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_SATYR_HORNS]) //Monkestation Addition
	target.dna.features[FEATURE_ARM_WINGS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ARM_WINGS]) //Monkestation Addition
	target.dna.features[FEATURE_EARS_AVIAN] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_EARS_AVIAN]) //Monkestation Addition
	target.dna.features[FEATURE_TAIL_AVIAN] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_TAIL_AVIAN]) //Monkestation Addition
	target.dna.features[FEATURE_ONI_HORNS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ONI_HORNS])
	target.dna.features[FEATURE_ONI_WINGS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ONI_WINGS])
	target.dna.features[FEATURE_ONI_TAIL] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_ONI_TAIL])
	target.dna.features[FEATURE_APID_WINGS] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_APID_WINGS])
	target.dna.features[FEATURE_APID_ANTENNA] = get_consistent_feature_entry(SSaccessories.feature_list[FEATURE_APID_ANTENNA])
	//Monkestation Addition Start: vox
	target.dna.features["vox_skin_tone"] = "lime"
	target.dna.features["tail_vox"] = "lime"
	target.dna.features["vox_quills"] = get_consistent_feature_entry(GLOB.vox_quills_list)
	target.dna.features["vox_quills_color"] = COLOR_DARKER_BROWN
	target.dna.features["vox_facial_quills"] = get_consistent_feature_entry(GLOB.vox_facial_quills_list)
	target.dna.features["vox_facial_quills_color"] = COLOR_DARKER_BROWN
	target.dna.features["vox_body_markings"] = get_consistent_feature_entry(GLOB.vox_body_markings_list)
	target.dna.features["vox_body_markings_color"] = COLOR_DARKER_BROWN
	target.dna.features["vox_tail_markings"] = get_consistent_feature_entry(GLOB.vox_tail_markings_list)
	target.dna.features["vox_tail_markings_color"] = COLOR_DARKER_BROWN
	//Monkestation Addition End


	var/datum/color_palette/generic_colors/palette = target.dna.color_palettes[/datum/color_palette/generic_colors]
	palette.mutant_color = COLOR_VIBRANT_LIME
	palette.mutant_color_secondary = COLOR_VIBRANT_LIME
	palette.ethereal_color = COLOR_WHITE
	target.dna.initialize_dna(create_mutation_blocks = FALSE, randomize_features = FALSE)
	target.dna.features[FEATURE_TAIL_FISH_COLOR] = "#8AC7ED"
	// UF and UI are nondeterministic, even though the features are the same some blocks will randomize slightly
	// In practice this doesn't matter, but this is for the sake of 100%(ish) consistency
	var/static/consistent_UF
	var/static/consistent_UI
	if(isnull(consistent_UF) || isnull(consistent_UI))
		consistent_UF = target.dna.unique_features
		consistent_UI = target.dna.unique_identity
	else
		target.dna.unique_features = consistent_UF
		target.dna.unique_identity = consistent_UI

/// Provides a dummy that is consistently bald, white, naked, etc.
/mob/living/carbon/human/dummy/consistent

/mob/living/carbon/human/dummy/consistent/setup_human_dna()
	create_consistent_human_dna(src)

/// Provides a dummy for unit_tests that functions like a normal human, but with a standardized appearance
/// Copies the stock dna setup from the dummy/consistent type
/mob/living/carbon/human/consistent

/mob/living/carbon/human/consistent/setup_human_dna()
	create_consistent_human_dna(src)
	fully_replace_character_name(real_name, "John Doe")

/mob/living/carbon/human/consistent/domutcheck()
	return // We skipped adding any mutations so this runtimes

//Inefficient pooling/caching way.
GLOBAL_LIST_EMPTY(human_dummy_list)
GLOBAL_LIST_EMPTY(dummy_mob_list)

/proc/generate_or_wait_for_human_dummy(slotkey)
	if(!slotkey)
		return new /mob/living/carbon/human/dummy
	var/mob/living/carbon/human/dummy/D = GLOB.human_dummy_list[slotkey]
	if(istype(D))
		UNTIL(!D.in_use)
	if(QDELETED(D))
		D = new
		GLOB.human_dummy_list[slotkey] = D
		GLOB.dummy_mob_list += D
	else
		D.regenerate_icons() //they were cut in wipe_state()
		D.update_body_parts(update_limb_data = TRUE)
	D.in_use = TRUE
	return D

/proc/generate_dummy_lookalike(slotkey, mob/target)
	if(!istype(target))
		return generate_or_wait_for_human_dummy(slotkey)

	var/mob/living/carbon/human/dummy/copycat = generate_or_wait_for_human_dummy(slotkey)

	if(iscarbon(target))
		var/mob/living/carbon/carbon_target = target
		carbon_target.dna.copy_dna(copycat.dna, COPY_DNA_SE|COPY_DNA_SPECIES)

		if(ishuman(target))
			var/mob/living/carbon/human/human_target = target
			human_target.copy_clothing_prefs(copycat)

		copycat.updateappearance(icon_update=TRUE, mutcolor_update=TRUE, mutations_overlay_update=TRUE)
	else
		//even if target isn't a carbon, if they have a client we can make the
		//dummy look like what their human would look like based on their prefs
		target?.client?.prefs?.apply_prefs_to(copycat, TRUE)

	return copycat

/proc/unset_busy_human_dummy(slotkey)
	if(!slotkey)
		return
	var/mob/living/carbon/human/dummy/D = GLOB.human_dummy_list[slotkey]
	if(istype(D))
		D.wipe_state()
		D.in_use = FALSE

/proc/clear_human_dummy(slotkey)
	if(!slotkey)
		return

	var/mob/living/carbon/human/dummy/dummy = GLOB.human_dummy_list[slotkey]

	GLOB.human_dummy_list -= slotkey
	if(istype(dummy))
		GLOB.dummy_mob_list -= dummy
		qdel(dummy)

/mob/living/carbon/human/dummy/extra_tall
	bound_height = 64
	// this prevents the top of tall characters from being cut off.
	appearance_flags = parent_type::appearance_flags & ~TILE_BOUND
	var/list/extra_bodyparts = list()

/mob/living/carbon/human/dummy/extra_tall/Destroy()
	extra_bodyparts.Cut()
	return ..()
