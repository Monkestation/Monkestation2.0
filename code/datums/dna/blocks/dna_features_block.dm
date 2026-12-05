/datum/dna_block/feature/fish_tail_color
	block_length = DNA_BLOCK_SIZE_COLOR
	feature_key = FEATURE_TAIL_FISH_COLOR

/datum/dna_block/feature/fish_tail_color/create_unique_block(mob/living/carbon/human/target)
	return sanitize_hexcolor(target.dna.features[FEATURE_TAIL_FISH_COLOR], include_crunch = FALSE)

/datum/dna_block/feature/fish_tail_color/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	target.dna.features[feature_key] = sanitize_hexcolor(get_block(dna_hash))

/// Features tied to a sprite accessory
/datum/dna_block/feature/accessory
	abstract_type = /datum/dna_block/feature/accessory

/datum/dna_block/feature/accessory/create_unique_block(mob/living/carbon/human/target)
	var/block_value = SSaccessories.feature_list[feature_key].Find(target.dna.features[feature_key])
	var/max_value = length(SSaccessories.feature_list[feature_key])
	return construct_block(block_value, max_value)

/datum/dna_block/feature/accessory/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	var/block_value = get_block(dna_hash)
	var/max_value = length(SSaccessories.feature_list[feature_key])
	var/deconstructed = deconstruct_block(block_value, max_value)
	target.dna.features[feature_key] = SSaccessories.feature_list[feature_key][deconstructed]

/datum/dna_block/feature/accessory/ears
	feature_key = FEATURE_EARS

// One day, someone should consider merging all tails into one, this is stupid
// No I don't care that it will "Create situations where a felinid grows a lizard tail" that makes it more fun
/datum/dna_block/feature/accessory/tail
	feature_key = FEATURE_TAIL_CAT

/datum/dna_block/feature/accessory/tail_lizard
	feature_key = FEATURE_TAIL_LIZARD

/datum/dna_block/feature/accessory/tail_fish
	feature_key = FEATURE_TAIL_FISH

/datum/dna_block/feature/accessory/snout
	feature_key = FEATURE_SNOUT

/datum/dna_block/feature/accessory/lizard_marking
	feature_key = FEATURE_LIZARD_MARKINGS

/datum/dna_block/feature/accessory/horn
	feature_key = FEATURE_HORNS

/datum/dna_block/feature/accessory/frill
	feature_key = FEATURE_FRILLS

/datum/dna_block/feature/accessory/spine
	feature_key = FEATURE_SPINES

/datum/dna_block/feature/accessory/moth_wing
	feature_key = FEATURE_MOTH_WINGS

/datum/dna_block/feature/accessory/moth_wing/create_unique_block(mob/living/carbon/human/target)
	if(target.dna.features[feature_key] == "Burnt Off") // Why is this snowflake check a thing. Please find a way to fix this later
		return random_string(block_length, GLOB.hex_characters)
	return ..()

/datum/dna_block/feature/accessory/moth_wing/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	. = ..()
	target.dna.features[FEATURE_ORIGINAL_MOTH_WINGS] = target.dna.features[feature_key]

/datum/dna_block/feature/accessory/moth_antenna
	feature_key = FEATURE_MOTH_ANTENNAE

/datum/dna_block/feature/accessory/moth_antenna/create_unique_block(mob/living/carbon/human/target)
	if(target.dna.features[feature_key] == "Burnt Off")
		return random_string(block_length, GLOB.hex_characters)
	return ..()

/datum/dna_block/feature/accessory/moth_antenna/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	. = ..()
	target.dna.features[FEATURE_ORIGINAL_MOTH_ANTENNAE] = target.dna.features[feature_key]

/datum/dna_block/feature/accessory/moth_marking
	feature_key = FEATURE_MOTH_MARKINGS

/datum/dna_block/feature/accessory/mush_cap
	feature_key = FEATURE_MUSH_CAP

/datum/dna_block/feature/accessory/pod_hair
	feature_key = FEATURE_POD_HAIR

/datum/dna_block/feature/accessory/arm_wings
	feature_key = FEATURE_ARM_WINGS

/datum/dna_block/feature/accessory/tail_avian
	feature_key = FEATURE_TAIL_AVIAN

/datum/dna_block/feature/accessory/ears_avian
	feature_key = FEATURE_EARS_AVIAN

/datum/dna_block/feature/accessory/ipc_screen
	feature_key = FEATURE_IPC_SCREEN

/datum/dna_block/feature/accessory/vox_quills
	feature_key = FEATURE_VOX_QUILLS

/datum/dna_block/feature/accessory/vox_facial_quills
	feature_key = FEATURE_VOX_FACIAL_QUILLS

/datum/dna_block/feature/accessory/vox_tail_markings
	feature_key = FEATURE_VOX_TAIL_MARKINGS

/datum/dna_block/feature/accessory/vox_body_markings
	feature_key = FEATURE_VOX_BODY_MARKINGS

/// Vox skin tones are the limb styles in GLOB.vox_skin_tones, not sprite accessories
/datum/dna_block/feature/vox_skin_tone
	feature_key = FEATURE_VOX_SKIN_TONE

/datum/dna_block/feature/vox_skin_tone/create_unique_block(mob/living/carbon/human/target)
	return construct_block(GLOB.vox_skin_tones.Find(target.dna.features[feature_key]), length(GLOB.vox_skin_tones))

/datum/dna_block/feature/vox_skin_tone/apply_to_mob(mob/living/carbon/human/target, dna_hash)
	target.dna.features[feature_key] = GLOB.vox_skin_tones[deconstruct_block(get_block(dna_hash), length(GLOB.vox_skin_tones))]
