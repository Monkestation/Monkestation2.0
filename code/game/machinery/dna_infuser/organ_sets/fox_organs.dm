/obj/item/organ/internal/ears/fox
	name = "fox ears"
	icon = 'icons/obj/clothing/head/costume.dmi'
	worn_icon = 'icons/mob/clothing/head/costume.dmi'
	icon_state = "kitty"
	visual = TRUE
	damage_multiplier = 2

/obj/item/organ/internal/ears/fox/on_insert(mob/living/carbon/human/ear_owner)
	. = ..()
	if(istype(ear_owner) && ear_owner.dna)
		color = ear_owner.hair_color
		ear_owner.dna.features[FEATURE_EARS] = ear_owner.dna.species.mutant_bodyparts[FEATURE_EARS] = "Fox"
		ear_owner.dna.update_uf_block(/datum/dna_block/feature/accessory/ears)
		ear_owner.update_body()

/obj/item/organ/internal/ears/fox/on_remove(mob/living/carbon/human/ear_owner)
	. = ..()
	if(istype(ear_owner) && ear_owner.dna)
		color = ear_owner.hair_color
		ear_owner.dna.species.mutant_bodyparts -= FEATURE_EARS
		ear_owner.update_body()
