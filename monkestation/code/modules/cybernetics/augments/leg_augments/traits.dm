/obj/item/organ/internal/cyberimp/leg/table_glider
	name = "table-glider implant"
	desc = "Implant that allows you quickly glide tables. You need to implant this in both of your legs to make it work."
	double_legged_type = /obj/item/organ/internal/cyberimp/leg/table_glider

/obj/item/organ/internal/cyberimp/leg/table_glider/l
	zone = BODY_ZONE_L_LEG

/obj/item/organ/internal/cyberimp/leg/table_glider/on_full_insert(mob/living/carbon/M, special, movement_flags)
	. = ..()
	ADD_TRAIT(owner,TRAIT_FAST_CLIMBER,ORGAN_TRAIT)

/obj/item/organ/internal/cyberimp/leg/table_glider/Remove(mob/living/carbon/M, special, movement_flags)
	REMOVE_TRAIT(owner,TRAIT_FAST_CLIMBER,ORGAN_TRAIT)
	return ..()

/obj/item/organ/internal/cyberimp/leg/shove_resist
	name = "BU-TAM resistor implant"
	desc = "Implant that allows you to resist shoves, instead shoves deal pure stamina damage. You need to implant this in both of your legs to make it work."
	double_legged_type = /obj/item/organ/internal/cyberimp/leg/shove_resist


/obj/item/organ/internal/cyberimp/leg/shove_resist/on_full_insert(mob/living/carbon/M, special, movement_flags)
	. = ..()
	ADD_TRAIT(owner,TRAIT_SHOVE_RESIST,ORGAN_TRAIT)

/obj/item/organ/internal/cyberimp/leg/shove_resist/Remove(mob/living/carbon/M, special, movement_flags)
	REMOVE_TRAIT(owner,TRAIT_SHOVE_RESIST,ORGAN_TRAIT)
	return ..()

/obj/item/organ/internal/cyberimp/leg/shove_resist/l
	zone = BODY_ZONE_L_LEG

/obj/item/organ/internal/cyberimp/leg/accelerator
	name = "P.R.Y.Z.H.O.K. accelerator system"
	desc = "Russian implant that allows you to tackle people. You need to implant this in both of your legs to make it work."
	double_legged_type = /obj/item/organ/internal/cyberimp/leg/accelerator
	var/datum/component/tackler

/obj/item/organ/internal/cyberimp/leg/accelerator/on_full_insert(mob/living/carbon/M, special, movement_flags)
	. = ..()
	tackler = M.AddComponent(/datum/component/tackler, stamina_cost=12, base_knockdown = 1.5, range = 5, speed = 2, skill_mod = 1.5, min_distance = 3)

/obj/item/organ/internal/cyberimp/leg/accelerator/Remove(mob/living/carbon/M, special, movement_flags)
	QDEL_NULL(tackler)
	return ..()

/obj/item/organ/internal/cyberimp/leg/accelerator/l
	zone = BODY_ZONE_L_LEG

/obj/item/organ/internal/cyberimp/leg/sprinter
	name = "Vacuole ligament system"
	desc = "Mechicanical servos in ones leg that increases their natural stride. Popular amongst parkour enthusiasts. You need to implant this in both of your legs to make it work."
	double_legged_type = /obj/item/organ/internal/cyberimp/leg/sprinter

/obj/item/organ/internal/cyberimp/leg/sprinter/on_full_insert(mob/living/carbon/M, special, movement_flags)
	. = ..()
	ADD_TRAIT(owner,TRAIT_FREERUNNING,ORGAN_TRAIT)
	ADD_TRAIT(owner,TRAIT_LIGHT_STEP,ORGAN_TRAIT)

/obj/item/organ/internal/cyberimp/leg/sprinter/Remove(mob/living/carbon/M, special, movement_flags)
	REMOVE_TRAIT(owner,TRAIT_FREERUNNING,ORGAN_TRAIT)
	REMOVE_TRAIT(owner,TRAIT_LIGHT_STEP,ORGAN_TRAIT)
	return ..()

/obj/item/organ/internal/cyberimp/leg/sprinter/l
	zone = BODY_ZONE_L_LEG
