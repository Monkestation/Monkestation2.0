///SNAIL
/obj/item/bodypart/head/snail
	limb_id = SPECIES_SNAIL
	is_dimorphic = FALSE
	head_flags = HEAD_EYESPRITES|HEAD_DEBRAIN
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/chest/snail
	limb_id = SPECIES_SNAIL
	is_dimorphic = FALSE
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/arm/left/snail
	limb_id = SPECIES_SNAIL
	unarmed_attack_verbs = list("slap")
	unarmed_attack_verbs_continuous = list("slaps")
	unarmed_attack_effect = ATTACK_EFFECT_DISARM
	unarmed_damage_low = 1
	unarmed_damage_high = 2 //snails are soft and squishy
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/arm/right/snail
	limb_id = SPECIES_SNAIL
	unarmed_attack_verbs = list("slap")
	unarmed_attack_verbs_continuous = list("slaps")
	unarmed_attack_effect = ATTACK_EFFECT_DISARM
	unarmed_damage_low = 1
	unarmed_damage_high = 2
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/left/snail
	limb_id = SPECIES_SNAIL
	unarmed_damage_low = 1
	unarmed_damage_high = 2
	speed_modifier = 3 //disgustingly slow
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/right/snail
	limb_id = SPECIES_SNAIL
	unarmed_damage_low = 1
	unarmed_damage_high = 2
	speed_modifier = 3 //disgustingly slow
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/left/zombie/infectious
	limb_id = SPECIES_ZOMBIE
	should_draw_greyscale = FALSE
	speed_modifier = 0.8 //braaaaains
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/right/zombie/infectious
	limb_id = SPECIES_ZOMBIE
	should_draw_greyscale = FALSE
	speed_modifier = 0.8 //braaaaains
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

///ABDUCTOR
/obj/item/bodypart/head/abductor
	limb_id = SPECIES_ABDUCTOR
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/abductor
	limb_id = SPECIES_ABDUCTOR
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	ass_image = 'icons/ass/assgrey.png'

/obj/item/bodypart/arm/left/abductor
	limb_id = SPECIES_ABDUCTOR
	should_draw_greyscale = FALSE
	hand_traits = list(TRAIT_CHUNKYFINGERS, TRAIT_CHUNKYFINGERS_IGNORE_BATON)

/obj/item/bodypart/arm/right/abductor
	limb_id = SPECIES_ABDUCTOR
	should_draw_greyscale = FALSE
	hand_traits = list(TRAIT_CHUNKYFINGERS, TRAIT_CHUNKYFINGERS_IGNORE_BATON)

/obj/item/bodypart/leg/left/abductor
	limb_id = SPECIES_ABDUCTOR
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/abductor
	limb_id = SPECIES_ABDUCTOR
	should_draw_greyscale = FALSE

///SLIME
/obj/item/bodypart/head/oozeling/slime
	limb_id = SPECIES_SLIMEPERSON
	is_dimorphic = FALSE

/obj/item/bodypart/chest/oozeling/slime
	limb_id = SPECIES_SLIMEPERSON

/obj/item/bodypart/arm/left/oozeling/slime
	limb_id = SPECIES_SLIMEPERSON

/obj/item/bodypart/arm/right/oozeling/slime
	limb_id = SPECIES_SLIMEPERSON

/obj/item/bodypart/leg/left/oozeling/slime
	limb_id = SPECIES_SLIMEPERSON

/obj/item/bodypart/leg/right/oozeling/slime
	limb_id = SPECIES_SLIMEPERSON

///LUMINESCENT
/obj/item/bodypart/head/oozeling/luminescent
	limb_id = SPECIES_LUMINESCENT

/obj/item/bodypart/chest/oozeling/luminescent
	limb_id = SPECIES_LUMINESCENT

/obj/item/bodypart/arm/left/oozeling/luminescent
	limb_id = SPECIES_LUMINESCENT

/obj/item/bodypart/arm/right/oozeling/luminescent
	limb_id = SPECIES_LUMINESCENT

/obj/item/bodypart/leg/left/oozeling/luminescent
	limb_id = SPECIES_LUMINESCENT

/obj/item/bodypart/leg/right/oozeling/luminescent
	limb_id = SPECIES_LUMINESCENT

///ZOMBIE
/obj/item/bodypart/head/zombie
	limb_id = SPECIES_ZOMBIE
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = HEAD_EYESPRITES | HEAD_DEBRAIN | HEAD_HAIR
	composition_effects = list(TRAIT_COLD_BLOODED = 0.5)
	can_always_dismember = TRUE

/obj/item/bodypart/chest/zombie
	limb_id = SPECIES_ZOMBIE
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	bodypart_traits = list(TRAIT_LIMBATTACHMENT)
	composition_effects = list(TRAIT_COLD_BLOODED = 0.5)

/obj/item/bodypart/arm/left/zombie
	limb_id = SPECIES_ZOMBIE
	should_draw_greyscale = FALSE
	composition_effects = list(TRAIT_COLD_BLOODED = 0.5)

/obj/item/bodypart/arm/right/zombie
	limb_id = SPECIES_ZOMBIE
	should_draw_greyscale = FALSE
	composition_effects = list(TRAIT_COLD_BLOODED = 0.5)

/obj/item/bodypart/leg/left/zombie
	limb_id = SPECIES_ZOMBIE
	should_draw_greyscale = FALSE
	composition_effects = list(TRAIT_COLD_BLOODED = 0.5)

/obj/item/bodypart/leg/right/zombie
	limb_id = SPECIES_ZOMBIE
	should_draw_greyscale = FALSE
	composition_effects = list(TRAIT_COLD_BLOODED = 0.5)

///PODPEOPLE
/obj/item/bodypart/head/pod
	limb_id = SPECIES_PODPERSON
	head_flags = HEAD_EYESPRITES | HEAD_EYEHOLES | HEAD_DEBRAIN
	is_dimorphic = TRUE
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/chest/pod
	limb_id = SPECIES_PODPERSON
	is_dimorphic = TRUE
	ass_image = 'icons/ass/asspodperson.png'
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/arm/left/pod
	limb_id = SPECIES_PODPERSON
	unarmed_attack_verbs = list("slash", "lash")
	unarmed_attack_verbs_continuous = list("slashes", "lashes")
	grappled_attack_verb = "lacerate"
	grappled_attack_verb_continuous = "lacerates"
	unarmed_attack_effect = ATTACK_EFFECT_CLAW
	unarmed_attack_sound = 'sound/items/weapons/slice.ogg'
	unarmed_miss_sound = 'sound/items/weapons/slashmiss.ogg'
	hand_traits = list(TRAIT_PLANT_SAFE)
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/arm/right/pod
	limb_id = SPECIES_PODPERSON
	unarmed_attack_verbs = list("slash", "lash")
	unarmed_attack_verbs_continuous = list("slashes", "lashes")
	grappled_attack_verb = "lacerate"
	grappled_attack_verb_continuous = "lacerates"
	unarmed_attack_effect = ATTACK_EFFECT_CLAW
	unarmed_attack_sound = 'sound/items/weapons/slice.ogg'
	unarmed_miss_sound = 'sound/items/weapons/slashmiss.ogg'
	hand_traits = list(TRAIT_PLANT_SAFE)
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/left/pod
	limb_id = SPECIES_PODPERSON
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/right/pod
	limb_id = SPECIES_PODPERSON
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

///FLY
/obj/item/bodypart/head/fly
	limb_id = SPECIES_FLYPERSON
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
//MONKESTATION ADDITION START
	/*
	head_flags = HEAD_EYESPRITES | HEAD_DEBRAIN
*/
	head_flags = HEAD_EYESPRITES | HEAD_DEBRAIN | HEAD_HAIR
//MONKESTATION ADDITION END
	bodypart_traits = list(TRAIT_ANTENNAE)
/obj/item/bodypart/chest/fly
	limb_id = SPECIES_FLYPERSON
	is_dimorphic = TRUE
	should_draw_greyscale = FALSE
	wing_types = list(/obj/item/organ/external/wings/functional/fly)
	bodypart_traits = list(TRAIT_TACKLING_FRAIL_ATTACKER)

/obj/item/bodypart/arm/left/fly
	limb_id = SPECIES_FLYPERSON
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/fly
	limb_id = SPECIES_FLYPERSON
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/left/fly
	limb_id = SPECIES_FLYPERSON
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/fly
	limb_id = SPECIES_FLYPERSON
	should_draw_greyscale = FALSE

///SHADOW
/obj/item/bodypart/head/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/left/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/shadow/darkspawn
	limb_id = SPECIES_DARKSPAWN
	should_draw_greyscale = FALSE

///SKELETON
/obj/item/bodypart/head/skeleton
	biological_state = BIO_BONE
	limb_id = SPECIES_SKELETON
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	dmg_overlay_type = null
	head_flags = HEAD_HAIR

/obj/item/bodypart/chest/skeleton
	biological_state = BIO_BONE
	limb_id = SPECIES_SKELETON
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	dmg_overlay_type = null
	bodypart_traits = list(TRAIT_LIMBATTACHMENT)
	wing_types = list(/obj/item/organ/external/wings/functional/skeleton)

/obj/item/bodypart/arm/left/skeleton
	biological_state = (BIO_BONE|BIO_JOINTED)
	limb_id = SPECIES_SKELETON
	should_draw_greyscale = FALSE
	dmg_overlay_type = null

/obj/item/bodypart/arm/right/skeleton
	biological_state = (BIO_BONE|BIO_JOINTED)
	limb_id = SPECIES_SKELETON
	should_draw_greyscale = FALSE
	dmg_overlay_type = null

/obj/item/bodypart/leg/left/skeleton
	biological_state = (BIO_BONE|BIO_JOINTED)
	limb_id = SPECIES_SKELETON
	should_draw_greyscale = FALSE
	dmg_overlay_type = null

/obj/item/bodypart/leg/right/skeleton
	biological_state = (BIO_BONE|BIO_JOINTED)
	limb_id = SPECIES_SKELETON
	should_draw_greyscale = FALSE
	dmg_overlay_type = null

///MUSHROOM
/obj/item/bodypart/head/mushroom
	limb_id = SPECIES_MUSHROOM
	is_dimorphic = TRUE
	head_flags = NONE
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/chest/mushroom
	limb_id = SPECIES_MUSHROOM
	is_dimorphic = TRUE
	bodypart_traits = list(TRAIT_NO_JUMPSUIT)
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/arm/left/mushroom
	limb_id = SPECIES_MUSHROOM
	unarmed_damage_low = 6
	unarmed_damage_high = 14
	unarmed_effectiveness = 15
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/arm/right/mushroom
	limb_id = SPECIES_MUSHROOM
	unarmed_damage_low = 6
	unarmed_damage_high = 14
	unarmed_effectiveness = 15
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/left/mushroom
	limb_id = SPECIES_MUSHROOM
	unarmed_damage_low = 9
	unarmed_damage_high = 21
	unarmed_effectiveness = 20
	speed_modifier = 0.75 //big fungus big fungus
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

/obj/item/bodypart/leg/right/mushroom
	limb_id = SPECIES_MUSHROOM
	unarmed_damage_low = 9
	unarmed_damage_high = 21
	unarmed_effectiveness = 20
	speed_modifier = 0.75 //big fungus big fungus
	palette = /datum/color_palette/generic_colors
	palette_key = MUTANT_COLOR

///GOLEMS (i hate xenobio SO FUCKING MUCH) (from 2022: Yeah I fucking feel your pain brother) (2024: yeah this is shit)
/obj/item/bodypart/head/golem
	biological_state = BIO_BONE
	bodytype = BODYTYPE_ORGANIC
	bodyshape = NONE
	limb_id = SPECIES_GOLEM
	is_dimorphic = FALSE
	dmg_overlay_type = null
	head_flags = HEAD_EYESPRITES

/obj/item/bodypart/chest/golem
	biological_state = BIO_BONE
	acceptable_bodytype = BODYTYPE_ORGANIC
	bodytype =  BODYTYPE_ORGANIC
	bodyshape = NONE
	limb_id = SPECIES_GOLEM
	is_dimorphic = TRUE
	dmg_overlay_type = null
	bodypart_traits = list(TRAIT_NO_JUMPSUIT)

/obj/item/bodypart/arm/left/golem
	biological_state = (BIO_BONE|BIO_JOINTED)
	bodytype = BODYTYPE_ORGANIC
	bodyshape = NONE
	limb_id = SPECIES_GOLEM
	dmg_overlay_type = null
	hand_traits = list(TRAIT_CHUNKYFINGERS)
	unarmed_damage_low = 5 // I'd like to take the moment that maintaining all of these random ass golem speciese is hell and oranges was right
	unarmed_damage_high = 14
	unarmed_effectiveness = 20

/obj/item/bodypart/arm/left/golem/clear_ownership(mob/living/carbon/old_owner)
	. = ..()

	old_owner.RemoveComponentSource(REF(src), /datum/component/shovel_hands)

/obj/item/bodypart/arm/left/golem/apply_ownership(mob/living/carbon/new_owner)
	. = ..()

	new_owner.AddComponentFrom(REF(src), /datum/component/shovel_hands)

/obj/item/bodypart/arm/right/golem
	biological_state = (BIO_BONE|BIO_JOINTED)
	bodytype =  BODYTYPE_ORGANIC
	bodyshape = NONE
	limb_id = SPECIES_GOLEM
	dmg_overlay_type = null
	hand_traits = list(TRAIT_CHUNKYFINGERS)
	unarmed_damage_low = 5
	unarmed_damage_high = 14
	unarmed_effectiveness = 20

/obj/item/bodypart/arm/right/golem/clear_ownership(mob/living/carbon/old_owner)
	. = ..()

	old_owner.RemoveComponentSource(REF(src), /datum/component/shovel_hands)

/obj/item/bodypart/arm/right/golem/apply_ownership(mob/living/carbon/new_owner)
	. = ..()

	new_owner.AddComponentFrom(REF(src), /datum/component/shovel_hands)

/obj/item/bodypart/leg/left/golem
	biological_state = (BIO_BONE|BIO_JOINTED)
	bodytype = BODYTYPE_ORGANIC
	bodyshape = NONE
	limb_id = SPECIES_GOLEM
	dmg_overlay_type = null
	unarmed_damage_low = 7
	unarmed_damage_high = 21
	unarmed_effectiveness = 25
	speed_modifier = 1.5

/obj/item/bodypart/leg/right/golem
	biological_state = (BIO_BONE|BIO_JOINTED)
	bodytype = BODYTYPE_ORGANIC
	bodyshape = NONE
	limb_id = SPECIES_GOLEM
	dmg_overlay_type = null
	unarmed_damage_low = 7
	unarmed_damage_high = 21
	unarmed_effectiveness = 25
	speed_modifier = 1.5
///Free golem legs [So they dont move at speed no]
/obj/item/bodypart/leg/left/golem/free
	speed_modifier = 1

/obj/item/bodypart/leg/right/golem/free
	speed_modifier = 1

///CULT GOLEM
/obj/item/bodypart/head/golem/cult
	limb_id = SPECIES_GOLEM_CULT
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/golem/cult
	limb_id = SPECIES_GOLEM_CULT
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/golem/cult
	limb_id = SPECIES_GOLEM_CULT
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/golem/cult
	limb_id = SPECIES_GOLEM_CULT
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/left/golem/cult
	limb_id = SPECIES_GOLEM_CULT
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/golem/cult
	limb_id = SPECIES_GOLEM_CULT
	should_draw_greyscale = FALSE

///CLOTH GOLEM
/obj/item/bodypart/head/golem/cloth
	limb_id = SPECIES_GOLEM_CLOTH
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE

/obj/item/bodypart/chest/golem/cloth
	limb_id = SPECIES_GOLEM_CLOTH
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/golem/cloth
	limb_id = SPECIES_GOLEM_CLOTH
	should_draw_greyscale = FALSE
	unarmed_damage_low = 5
	unarmed_damage_high = 8

/obj/item/bodypart/arm/right/golem/cloth
	limb_id = SPECIES_GOLEM_CLOTH
	should_draw_greyscale = FALSE
	unarmed_damage_low = 5
	unarmed_damage_high = 8

/obj/item/bodypart/leg/left/golem/cloth
	limb_id = SPECIES_GOLEM_CLOTH
	should_draw_greyscale = FALSE
	unarmed_damage_low = 7
	unarmed_damage_high = 12

/obj/item/bodypart/leg/right/golem/cloth
	limb_id = SPECIES_GOLEM_CLOTH
	should_draw_greyscale = FALSE
	unarmed_damage_low = 7
	unarmed_damage_high = 12

///CARDBOARD GOLEM
/obj/item/bodypart/head/golem/cardboard
	limb_id = SPECIES_GOLEM_CARDBOARD
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/golem/cardboard
	limb_id = SPECIES_GOLEM_CARDBOARD
	is_dimorphic = TRUE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/golem/cardboard
	limb_id = SPECIES_GOLEM_CARDBOARD
	should_draw_greyscale = FALSE
	unarmed_attack_verbs = list("whip")
	unarmed_attack_verbs_continuous = list("whips")
	unarmed_attack_sound = 'sound/items/weapons/whip.ogg'
	unarmed_miss_sound = 'sound/items/weapons/etherealmiss.ogg'
	unarmed_damage_low = 5
	unarmed_damage_high = 8

/obj/item/bodypart/arm/right/golem/cardboard
	limb_id = SPECIES_GOLEM_CARDBOARD
	should_draw_greyscale = FALSE
	unarmed_attack_verbs = list("whip")
	unarmed_attack_verbs_continuous = list("whips")
	unarmed_attack_sound = 'sound/items/weapons/whip.ogg'
	unarmed_miss_sound = 'sound/items/weapons/etherealmiss.ogg'
	unarmed_damage_low = 5
	unarmed_damage_high = 8

/obj/item/bodypart/leg/left/golem/cardboard
	limb_id = SPECIES_GOLEM_CARDBOARD
	should_draw_greyscale = FALSE
	unarmed_attack_sound = 'sound/items/weapons/whip.ogg'
	unarmed_miss_sound = 'sound/items/weapons/etherealmiss.ogg'
	unarmed_damage_low = 7
	unarmed_damage_high = 12

/obj/item/bodypart/leg/right/golem/cardboard
	limb_id = SPECIES_GOLEM_CARDBOARD
	should_draw_greyscale = FALSE
	unarmed_attack_sound = 'sound/items/weapons/whip.ogg'
	unarmed_miss_sound = 'sound/items/weapons/etherealmiss.ogg'
	unarmed_damage_low = 7
	unarmed_damage_high = 12

///DURATHREAD GOLEM
/obj/item/bodypart/head/golem/durathread
	limb_id = SPECIES_GOLEM_DURATHREAD
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/golem/durathread
	limb_id = SPECIES_GOLEM_DURATHREAD
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/golem/durathread
	limb_id = SPECIES_GOLEM_DURATHREAD
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/golem/durathread
	limb_id = SPECIES_GOLEM_DURATHREAD
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/left/golem/durathread
	limb_id = SPECIES_GOLEM_DURATHREAD
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/golem/durathread
	limb_id = SPECIES_GOLEM_DURATHREAD
	should_draw_greyscale = FALSE

///BONE GOLEM
/obj/item/bodypart/head/golem/bone
	biological_state = BIO_BONE
	limb_id = SPECIES_GOLEM_BONE
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/golem/bone
	biological_state = BIO_BONE
	limb_id = SPECIES_GOLEM_BONE
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/golem/bone
	biological_state = BIO_BONE
	limb_id = SPECIES_GOLEM_BONE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/golem/bone
	biological_state = BIO_BONE
	limb_id = SPECIES_GOLEM_BONE
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/left/golem/bone
	biological_state = BIO_BONE
	limb_id = SPECIES_GOLEM_BONE
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/golem/bone
	biological_state = BIO_BONE
	limb_id = SPECIES_GOLEM_BONE
	should_draw_greyscale = FALSE

///SNOW GOLEM
/obj/item/bodypart/head/golem/snow
	limb_id = SPECIES_GOLEM_SNOW
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/golem/snow
	limb_id = SPECIES_GOLEM_SNOW
	is_dimorphic = TRUE //WHO MADE SNOW BREASTS?
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/golem/snow
	limb_id = SPECIES_GOLEM_SNOW
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/golem/snow
	limb_id = SPECIES_GOLEM_SNOW
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/left/golem/snow
	limb_id = SPECIES_GOLEM_SNOW
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/golem/snow
	limb_id = SPECIES_GOLEM_SNOW
	should_draw_greyscale = FALSE

///URANIUM GOLEM
/obj/item/bodypart/arm/left/golem/uranium
	attack_type = BURN
	unarmed_attack_verbs = list("burn")
	unarmed_attack_verbs_continuous = list("burns")
	unarmed_attack_sound = 'sound/items/weapons/sear.ogg'
	unarmed_damage_low = 5
	unarmed_damage_high = 10

/obj/item/bodypart/arm/right/golem/uranium
	attack_type = BURN
	unarmed_attack_verbs = list("burn")
	unarmed_attack_verbs_continuous = list("burns")
	unarmed_attack_sound = 'sound/items/weapons/sear.ogg'
	unarmed_damage_low = 5
	unarmed_damage_high = 10

/obj/item/bodypart/leg/left/golem/uranium
	attack_type = BURN
	unarmed_attack_sound = 'sound/items/weapons/sear.ogg'
	unarmed_damage_low = 7
	unarmed_damage_high = 15

/obj/item/bodypart/leg/right/golem/uranium
	attack_type = BURN
	unarmed_attack_sound = 'sound/items/weapons/sear.ogg'
	unarmed_damage_low = 7
	unarmed_damage_high = 15

///PLASTEEL GOLEM
/obj/item/bodypart/arm/left/golem/plasteel
	unarmed_attack_verbs = list("smash")
	unarmed_attack_verbs_continuous = list("smashes")
	unarmed_attack_effect = ATTACK_EFFECT_SMASH
	unarmed_attack_sound = 'sound/effects/meteorimpact.ogg' //hits pretty hard
	unarmed_damage_low = 10
	unarmed_damage_high = 18

/obj/item/bodypart/arm/right/golem/plasteel
	unarmed_attack_verbs = list("smash")
	unarmed_attack_verbs_continuous = list("smashes")
	unarmed_attack_effect = ATTACK_EFFECT_SMASH
	unarmed_attack_sound = 'sound/effects/meteorimpact.ogg'
	unarmed_damage_low = 10
	unarmed_damage_high = 18


/obj/item/bodypart/leg/left/golem/plasteel
	unarmed_attack_effect = ATTACK_EFFECT_SMASH
	unarmed_attack_sound = 'sound/effects/meteorimpact.ogg'
	unarmed_damage_low = 18
	unarmed_damage_high = 32

/obj/item/bodypart/leg/right/golem/plasteel
	unarmed_attack_effect = ATTACK_EFFECT_SMASH
	unarmed_attack_sound = 'sound/effects/meteorimpact.ogg'
	unarmed_damage_low = 18
	unarmed_damage_high = 32

///BANANIUM GOLEM
/obj/item/bodypart/arm/left/golem/bananium
	unarmed_attack_verbs = list("honk")
	unarmed_attack_verbs_continuous = list("honks")
	unarmed_attack_sound = 'sound/items/airhorn/airhorn2.ogg'
	unarmed_damage_low = 0
	unarmed_damage_high = 1 //Harmless and can't stun

/obj/item/bodypart/arm/right/golem/bananium
	unarmed_attack_verbs = list("honk")
	unarmed_attack_verbs_continuous = list("honks")
	unarmed_attack_sound = 'sound/items/airhorn/airhorn2.ogg'
	unarmed_damage_low = 0
	unarmed_damage_high = 1

/obj/item/bodypart/leg/right/golem/bananium
	unarmed_attack_verbs = list("honk")
	unarmed_attack_verbs_continuous = list("honks")
	unarmed_attack_sound = 'sound/items/airhorn/airhorn2.ogg'
	unarmed_damage_low = 0
	unarmed_damage_high = 1

/obj/item/bodypart/leg/left/golem/bananium
	unarmed_attack_verbs = list("honk")
	unarmed_attack_verbs_continuous = list("honks")
	unarmed_attack_sound = 'sound/items/airhorn/airhorn2.ogg'
	unarmed_damage_low = 0
	unarmed_damage_high = 1

//DARKSPAWN
///SHADOW
/obj/item/bodypart/head/shadow
	limb_id = SPECIES_SHADOW
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE
	head_flags = NONE

/obj/item/bodypart/chest/shadow
	limb_id = SPECIES_SHADOW
	is_dimorphic = FALSE
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/shadow
	limb_id = SPECIES_SHADOW
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/right/shadow
	limb_id = SPECIES_SHADOW
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/left/shadow
	limb_id = SPECIES_SHADOW
	should_draw_greyscale = FALSE

/obj/item/bodypart/leg/right/shadow
	limb_id = SPECIES_SHADOW
	should_draw_greyscale = FALSE

/obj/item/bodypart/arm/left/shadow/nightmare
	hand_traits = list(TRAIT_CHUNKYFINGERS)

/obj/item/bodypart/arm/right/shadow/nightmare
	hand_traits = list(TRAIT_CHUNKYFINGERS)
