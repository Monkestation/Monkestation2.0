/obj/item/clothing/head/helmet
	name = "helmet"
	desc = "Standard Security gear. Protects the head from impacts."
	icon = 'icons/obj/clothing/head/helmet.dmi'
	worn_icon = 'icons/mob/clothing/head/helmet.dmi'
	icon_state = "helmet"
	base_icon_state = "helmet"
	inhand_icon_state = "helmet"
	armor_type = /datum/armor/head_helmet
	cold_protection = HEAD
	min_cold_protection_temperature = HELMET_MIN_TEMP_PROTECT
	heat_protection = HEAD
	max_heat_protection_temperature = HELMET_MAX_TEMP_PROTECT
	strip_delay = 60
	clothing_flags = SNUG_FIT | PLASMAMAN_HELMET_EXEMPT
	flags_cover = HEADCOVERSEYES
	flags_inv = HIDEHAIR|HIDEEARS
	resistance_flags = FIRE_PROOF

	dog_fashion = /datum/dog_fashion/head/helmet

	var/can_flashlight = FALSE //if a flashlight can be mounted. if it has a flashlight and this is false, it is permanently attached.

	///Does this have a helmet strap?
	var/has_helmet_strap = FALSE
	///Is the helmet strap buckled?
	var/helmet_strap_buckled = TRUE
	var/hud_attachable = FALSE
	var/obj/item/clothing/glasses/hud/hud_glasses = null
	var/datum/atom_hud/our_hud = null
	var/hud_trait = null

/datum/armor/head_helmet
	melee = 35
	bullet = 30
	laser = 30
	energy = 40
	bomb = 25
	fire = 50
	acid = 50
	wound = 10

/obj/item/clothing/head/helmet/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/update_icon_updates_onmob, ITEM_SLOT_HEAD, TRUE)

/obj/item/clothing/head/helmet/examine(mob/user)
	. = ..()
	if(hud_glasses)
		. += "It has \a [hud_glasses] [hud_attachable ? "mounted on it with a few <b>screws</b>" : "permanently mounted on it"]."
	else if (hud_attachable)
		. += "It has a mounting point for some <b>HUD</b> glasses."

/obj/item/clothing/head/helmet/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(!(slot & ITEM_SLOT_HEAD))
		return
	give_hud(user)

/obj/item/clothing/head/helmet/dropped(mob/living/carbon/human/user)
	. = ..()
	if(!istype(user) || user.head != src)
		return
	remove_hud(user)

/obj/item/clothing/head/helmet/Exited(atom/movable/gone, direction)
	. = ..()

	if(gone != hud_glasses)
		return

	hud_glasses = null

	var/mob/living/carbon/human/wearer = loc
	if(istype(wearer) && wearer.head == src)
		remove_hud(wearer)

/obj/item/clothing/head/helmet/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	if(!istype(tool, /obj/item/clothing/glasses/hud))
		return NONE

	if(!hud_attachable || hud_glasses)
		return NONE

	user.transferItemToLoc(tool, src)
	hud_glasses = tool

	balloon_alert(user, "attached [tool]")

	var/mob/living/carbon/human/wearer = loc
	if (istype(wearer) && wearer.head == src)
		give_hud(wearer)

	return ITEM_INTERACT_SUCCESS

/obj/item/clothing/head/helmet/worn_overlays(mutable_appearance/standing, isinhands, icon_file)
	. = ..()
	if(isinhands)
		return
	if(!has_helmet_strap)
		return
	if(helmet_strap_buckled)
		var/mutable_appearance/helmet_strap_overlay = mutable_appearance('icons/mob/clothing/head/helmet.dmi', "helmet_strap", offset_spokesman = src, offset_const = -1)
		. += helmet_strap_overlay

/obj/item/clothing/head/helmet/proc/give_hud(mob/living/carbon/human/user)
	if(!hud_glasses)
		return
	if(hud_glasses.hud_type)
		our_hud = GLOB.huds[hud_glasses.hud_type]
		our_hud.show_to(user)
	if(hud_glasses.hud_trait)
		hud_trait = hud_glasses.hud_trait
		ADD_TRAIT(user, hud_trait, HELMET_TRAIT)

/obj/item/clothing/head/helmet/proc/remove_hud(mob/living/carbon/human/user)
	if(our_hud)
		our_hud.hide_from(user)
		our_hud = null
	if(hud_trait)
		REMOVE_TRAIT(user, hud_trait, HELMET_TRAIT)
		hud_trait = null

/obj/item/clothing/head/helmet/item_ctrl_click(mob/user)
	if(!has_helmet_strap)
		return CLICK_ACTION_BLOCKING
	var/mob/living/carbon/human/wearer = get(loc, /mob/living)
	if(!istype(wearer))
		return CLICK_ACTION_BLOCKING
	helmet_strap_buckled = !helmet_strap_buckled
	playsound(src, 'sound/items/equip/toolbelt_equip.ogg', 10, TRUE, -3)
	balloon_alert(user, "[helmet_strap_buckled ? "chin strap buckled" : "chin strap unbuckled"]")
	update_appearance()
	if(hair_mask)
		if(helmet_strap_buckled)
			flags_inv |= HIDEHAIR
		else
			flags_inv &= ~HIDEHAIR
		if(wearer.head == src)
			wearer.refresh_obscured()
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/head/helmet/sec
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'
	visor_toggle_up_sound = SFX_VISOR_UP
	visor_toggle_down_sound = SFX_VISOR_DOWN
	flags_inv = HIDEHAIR|HIDEEARS|HIDEEYES
	desc_controls = "CTRL-Click to toggle the chinstrap, Alt-Click to flip the visor."
	has_helmet_strap = TRUE
	hud_attachable = TRUE
	var/flipped_visor = FALSE
	hair_mask = /datum/hair_mask/standard_hat_low

/obj/item/clothing/head/helmet/sec/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/seclite_attachable, light_icon_state = "flight")

/obj/item/clothing/head/helmet/sec/attackby(obj/item/attacking_item, mob/user, list/modifiers, list/attack_modifiers)
	if(issignaler(attacking_item))
		var/obj/item/assembly/signaler/attached_signaler = attacking_item
		// There's a flashlight in us. Remove it first, or it'll be lost forever!
		var/obj/item/flashlight/seclite/blocking_us = locate() in src
		if(blocking_us)
			to_chat(user, span_warning("[blocking_us] is in the way, remove it first!"))
			return TRUE

		if(!attached_signaler.secured)
			to_chat(user, span_warning("Secure [attached_signaler] first!"))
			return TRUE

		to_chat(user, span_notice("You add [attached_signaler] to [src]."))

		qdel(attached_signaler)
		var/obj/item/bot_assembly/secbot/secbot_frame = new(loc)
		user.put_in_hands(secbot_frame)

		qdel(src)
		return TRUE

	return ..()

/obj/item/clothing/head/helmet/sec/click_alt(mob/user)
	flipped_visor = !flipped_visor
	balloon_alert(user, "visor flipped")
	// base_icon_state is modified for seclight attachment component
	base_icon_state = "[initial(base_icon_state)][flipped_visor ? "-novisor" : ""]"
	icon_state = base_icon_state
	if(flipped_visor)
		flags_cover &= ~HEADCOVERSEYES
		flags_inv &= ~HIDEEYES
		playsound(src, SFX_VISOR_DOWN, 20, TRUE, -1)
	else
		flags_cover |= HEADCOVERSEYES
		flags_inv |= HIDEEYES
		playsound(src, SFX_VISOR_UP, 20, TRUE, -1)
	if(ismob(loc))
		var/mob/wearer = loc
		wearer.refresh_obscured()
	user.update_worn_glasses()
	update_appearance()
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/head/helmet/hos
	name = "reinforced helmet"
	desc = "An extremely robust helmet with an ostentatiously shiny golden Nanotrasen logo emblazoned on the top."
	icon_state = "hos"
	base_icon_state = "hos"
	inhand_icon_state = "hos_helmet"
	hud_attachable = TRUE
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH | PEPPERPROOF
	armor_type = /datum/armor/helmet_swat // everyone targets head, c'est la vie
	has_helmet_strap = TRUE
	var/laser_hit_reflect_chance = 6 //6 pixels of incredibly shiny Nanotrasen might
	var/helmet_pop_damage_threshold = 25
	var/helmet_pop_gore_damage_threshold = 35
	var/helmet_pop_gore_ap_threshold = 35

/obj/item/clothing/head/helmet/hos/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/seclite_attachable, light_icon_state = "flight")

/obj/item/clothing/head/helmet/hos/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the attack", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	if(attack_type != PROJECTILE_ATTACK || damage < helmet_pop_damage_threshold || helmet_strap_buckled)
		return FALSE
	if(!isprojectile(hitby)) //shitfuck
		return FALSE
	var/obj/projectile/hitting_projectile = hitby
	if(hitting_projectile.def_zone != BODY_ZONE_HEAD) //has to hit you in the head first
		return FALSE
	var/hit_negation = FALSE
	if(hitting_projectile.damage_type == BRUTE && (damage >= helmet_pop_gore_damage_threshold || hitting_projectile.armour_penetration >= helmet_pop_gore_ap_threshold))
		owner.visible_message(span_danger("[capitalize(attack_text)] knocks off [owner]'s [src.name] in a shower of gore!"))
		playsound(src, 'sound/effects/helmet_pop_gore.ogg', 25, TRUE)
		hitting_projectile.damage = hitting_projectile.damage * 0.5
		hitting_projectile.wound_bonus = max(35, hitting_projectile.wound_bonus * 2)
		hitting_projectile.bare_wound_bonus = max(35, hitting_projectile.bare_wound_bonus * 2)
	else
		owner.visible_message(span_danger("[capitalize(attack_text)] knocks off [owner]'s [src.name]!"))
		playsound(src, 'sound/effects/helmet_pop.ogg', 25, TRUE)
		hit_negation = TRUE
	helmet_pop()
	return hit_negation

/obj/item/clothing/head/helmet/hos/IsReflect(def_zone)
	if(def_zone != BODY_ZONE_HEAD) //has to hit you in the head first
		return FALSE
	if(prob(laser_hit_reflect_chance))
		return TRUE
	return FALSE

/obj/item/clothing/head/helmet/hos/proc/helmet_pop()
	var/mob/living/carbon/human/user = get(loc, /mob/living)
	if(!istype(user))
		return
	user.dropItemToGround(src)
	update_appearance()
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return
	SpinAnimation(speed = 10, loops = 1)
	AddComponent(/datum/component/movable_physics, \
		physics_flags = MPHYSICS_QDEL_WHEN_NO_MOVEMENT, \
		angle = rand(10,45), \
		horizontal_velocity = rand(-4, 4), \
		vertical_velocity = -rand(5, 8), \
		horizontal_friction = 0.5, \
		vertical_friction = 1, \
		z_floor = 0, \
	)

/obj/item/clothing/head/helmet/surplus
	name = "surplus helmet"
	desc = "Standard Security gear. Protects the head from impacts."
	icon = 'icons/obj/clothing/hats.dmi'
	worn_icon = 'icons/mob/clothing/head.dmi'
	lefthand_file = 'icons/mob/inhands/equipment/helmet_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/helmet_righthand.dmi'
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'

/obj/item/clothing/head/helmet/press
	name = "press helmet"
	desc = "A blue helmet used to distinguish <i>non-combatant</i> \"PRESS\" members, like if anyone cares."
	icon_state = "helmet_press"
	base_icon_state = "helmet_press"
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'

/obj/item/clothing/head/helmet/press/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/seclite_attachable, light_icon_state = "flight")

/obj/item/clothing/head/helmet/press/worn_overlays(mutable_appearance/standing, isinhands, icon_file, bodyshape = NONE)
	. = ..()
	if(!isinhands)
		. += emissive_appearance(icon_file, "[icon_state]-emissive", src, alpha = src.alpha, effect_type = EMISSIVE_SPECULAR)

/obj/item/clothing/head/helmet/alt
	name = "bulletproof helmet"
	desc = "A bulletproof combat helmet that excels in protecting the wearer against traditional projectile weaponry and explosives to a minor extent."
	icon_state = "helmetalt"
	base_icon_state = "helmetalt"
	inhand_icon_state = "helmet"
	armor_type = /datum/armor/helmet_alt
	dog_fashion = null
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH | PEPPERPROOF
	flags_inv = HIDEEARS|HIDEHAIR
	desc_controls = "Alt-Click to flip the visor."
	hud_attachable = TRUE
	var/flipped_visor = FALSE

/datum/armor/helmet_alt
	melee = 15
	bullet = 60
	laser = 10
	energy = 10
	bomb = 40
	fire = 50
	acid = 50
	wound = 5

/obj/item/clothing/head/helmet/alt/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/seclite_attachable, light_icon_state = "flight")

/obj/item/clothing/head/helmet/alt/click_alt(mob/user)
	flipped_visor = !flipped_visor
	balloon_alert(user, "visor flipped")
	// base_icon_state is modified for seclight attachment component
	base_icon_state = "[initial(base_icon_state)][flipped_visor ? "-novisor" : ""]"
	icon_state = base_icon_state
	if(flipped_visor)
		flags_cover &= ~(HEADCOVERSEYES|HEADCOVERSMOUTH|PEPPERPROOF)
		flags_inv &= ~(HIDEEARS|HIDEHAIR)
		playsound(src, SFX_VISOR_DOWN, 20, TRUE, -1)
	else
		flags_cover |= (HEADCOVERSEYES|HEADCOVERSMOUTH|PEPPERPROOF)
		flags_inv |= (HIDEEARS|HIDEHAIR)
		playsound(src, SFX_VISOR_UP, 20, TRUE, -1)
	if(ismob(loc))
		var/mob/wearer = loc
		wearer.refresh_obscured()
	user.update_worn_glasses()
	update_appearance()
	return CLICK_ACTION_SUCCESS

/obj/item/clothing/head/helmet/marine
	name = "tactical combat helmet"
	desc = "A tactical black helmet, sealed from outside hazards with a plate of glass and not much else."
	icon_state = "marine_command"
	base_icon_state = "marine_command"
	inhand_icon_state = "marine_helmet"
	armor_type = /datum/armor/helmet_marine
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	clothing_flags = STOPSPRESSUREDAMAGE | PLASMAMAN_HELMET_EXEMPT
	resistance_flags = FIRE_PROOF | ACID_PROOF
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH | PEPPERPROOF
	flags_inv = HIDEEARS|HIDEHAIR|HIDEFACIALHAIR|HIDESNOUT
	dog_fashion = null
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'

/datum/armor/helmet_marine
	melee = 50
	bullet = 50
	laser = 30
	energy = 25
	bomb = 50
	bio = 100
	fire = 40
	acid = 50
	wound = 20

/obj/item/clothing/head/helmet/marine/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/seclite_attachable, starting_light = new /obj/item/flashlight/seclite(src), light_icon_state = "flight")

/obj/item/clothing/head/helmet/marine/security
	name = "marine heavy helmet"
	icon_state = "marine_security"
	base_icon_state = "marine_security"

/obj/item/clothing/head/helmet/marine/engineer
	name = "marine utility helmet"
	icon_state = "marine_engineer"
	base_icon_state = "marine_engineer"

/obj/item/clothing/head/helmet/marine/medic
	name = "marine medic helmet"
	icon_state = "marine_medic"
	base_icon_state = "marine_medic"

/obj/item/clothing/head/helmet/marine/pmc
	icon_state = "marine"
	base_icon_state = "marine"
	desc = "A tactical black helmet, designed to protect one's head from various injuries sustained in operations. Its stellar survivability making up is for it's lack of space worthiness"
	min_cold_protection_temperature = HELMET_MIN_TEMP_PROTECT
	max_heat_protection_temperature = HELMET_MAX_TEMP_PROTECT
	flags_cover = null
	flags_inv = HIDEHAIR|HIDEEARS
	clothing_flags = null
	armor_type = /datum/armor/pmc

/obj/item/clothing/head/helmet/old
	name = "degrading helmet"
	desc = "Standard issue security helmet. Due to degradation the helmet's visor obstructs the users ability to see long distances."
	tint = 2
	flags_inv = HIDEHAIR|HIDEEARS|HIDEEYES

/obj/item/clothing/head/helmet/blueshirt
	name = "blue helmet"
	desc = "A reliable, blue tinted helmet reminding you that you <i>still</i> owe that engineer a beer."
	icon_state = "blueshift"
	inhand_icon_state = "blueshift_helmet"
	custom_premium_price = PAYCHECK_COMMAND

/obj/item/clothing/head/helmet/guardmanhelmet
	name = "guardman's helmet"
	desc = "Keeps your brain intact when fighting heretics"
	icon = 'icons/obj/clothing/hats.dmi'
	worn_icon = 'icons/mob/clothing/head.dmi'
	icon_state = "guardman_helmet"
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'

/obj/item/clothing/head/helmet/balloon
	name = "balloon helmet"
	desc = "A helmet made out of balloons. Its likes saw great usage in the Great Clown - Mime War. Surprisingly resistant to fire. Mimes were doing unspeakable things."
	icon_state = "helmet_balloon"
	inhand_icon_state = "helmet_balloon"
	armor_type = /datum/armor/balloon
	flags_inv = HIDEHAIR|HIDEEARS|HIDESNOUT
	resistance_flags = FIRE_PROOF
	dog_fashion = null

/datum/armor/balloon
	melee = 10
	fire = 60
	acid = 50

/obj/item/clothing/head/helmet/swat
	name = "\improper SWAT helmet"
	desc = "An extremely robust, space-worthy helmet in a nefarious red and black stripe pattern."
	icon_state = "swatsyndie"
	inhand_icon_state = "swatsyndie_helmet"
	armor_type = /datum/armor/helmet_swat
	cold_protection = HEAD
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	flags_inv = HIDEHAIR|HIDEEARS|HIDEEYES
	heat_protection = HEAD
	max_heat_protection_temperature = SPACE_HELM_MAX_TEMP_PROTECT
	clothing_flags = STOPSPRESSUREDAMAGE | PLASMAMAN_HELMET_EXEMPT
	strip_delay = 80
	resistance_flags = FIRE_PROOF | ACID_PROOF
	dog_fashion = null
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'

/datum/armor/helmet_swat
	melee = 40
	bullet = 40
	laser = 30
	energy = 40
	bomb = 50
	bio = 90
	fire = 100
	acid = 100
	wound = 15

/obj/item/clothing/head/helmet/swat/nanotrasen
	name = "\improper SWAT helmet"
	desc = "An extremely robust helmet with the Nanotrasen logo emblazoned on the top."
	icon_state = "swat"
	base_icon_state = "swat"
	inhand_icon_state = "swat_helmet"
	clothing_flags = PLASMAMAN_HELMET_EXEMPT | SNUG_FIT
	flags_cover = HEADCOVERSEYES | PEPPERPROOF
	desc_controls = "CTRL-Click to toggle the chinstrap."
	has_helmet_strap = TRUE
	cold_protection = HEAD
	heat_protection = HEAD

/obj/item/clothing/head/helmet/swat/nanotrasen/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/seclite_attachable, light_icon_state = "flight")

/obj/item/clothing/head/helmet/thunderdome
	name = "\improper Thunderdome helmet"
	desc = "<i>'Let the battle commence!'</i>"
	flags_inv = HIDEEARS|HIDEHAIR
	icon_state = "thunderdome"
	inhand_icon_state = "thunderdome_helmet"
	armor_type = /datum/armor/helmet_thunderdome
	cold_protection = HEAD
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	heat_protection = HEAD
	max_heat_protection_temperature = SPACE_HELM_MAX_TEMP_PROTECT
	strip_delay = 80
	dog_fashion = null

/datum/armor/helmet_thunderdome
	melee = 80
	bullet = 80
	laser = 50
	energy = 50
	bomb = 100
	bio = 100
	fire = 90
	acid = 90

/obj/item/clothing/head/helmet/thunderdome/holosuit
	cold_protection = null
	heat_protection = null
	armor_type = /datum/armor/thunderdome_holosuit

/datum/armor/thunderdome_holosuit
	melee = 10
	bullet = 10

/obj/item/clothing/head/helmet/roman
	name = "\improper Roman helmet"
	desc = "An ancient helmet made of bronze and leather."
	flags_inv = HIDEEARS|HIDEHAIR
	flags_cover = HEADCOVERSEYES
	armor_type = /datum/armor/helmet_roman
	resistance_flags = FIRE_PROOF
	icon_state = "roman"
	inhand_icon_state = "roman_helmet"
	strip_delay = 100
	dog_fashion = null

/datum/armor/helmet_roman
	melee = 25
	laser = 25
	energy = 10
	bomb = 10
	fire = 100
	acid = 50
	wound = 5

/obj/item/clothing/head/helmet/roman/fake
	desc = "An ancient helmet made of plastic and leather."
	armor_type = /datum/armor/none

/obj/item/clothing/head/helmet/roman/legionnaire
	name = "\improper Roman legionnaire helmet"
	desc = "An ancient helmet made of bronze and leather. Has a red crest on top of it."
	icon_state = "roman_c"

/obj/item/clothing/head/helmet/roman/legionnaire/fake
	desc = "An ancient helmet made of plastic and leather. Has a red crest on top of it."
	armor_type = /datum/armor/none

/obj/item/clothing/head/helmet/gladiator
	name = "gladiator helmet"
	desc = "Ave, Imperator, morituri te salutant."
	icon_state = "gladiator"
	inhand_icon_state = "gladiator_helmet"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEHAIR
	flags_cover = HEADCOVERSEYES
	dog_fashion = null

/obj/item/clothing/head/helmet/gladiator/cheap
	name = "gladiator helmet replica"
	max_heat_protection_temperature = null
	min_cold_protection_temperature = null
	armor_type = /datum/armor/none

/obj/item/clothing/head/helmet/redtaghelm
	name = "red laser tag helmet"
	desc = "They have chosen their own end."
	icon_state = "redtaghelm"
	flags_cover = HEADCOVERSEYES
	inhand_icon_state = "redtag_helmet"
	armor_type = /datum/armor/helmet_redtaghelm
	// Offer about the same protection as a hardhat.
	dog_fashion = null

/datum/armor/helmet_redtaghelm
	melee = 15
	bullet = 10
	laser = 20
	energy = 10
	bomb = 20
	acid = 50

/obj/item/clothing/head/helmet/bluetaghelm
	name = "blue laser tag helmet"
	desc = "They'll need more men."
	icon_state = "bluetaghelm"
	flags_cover = HEADCOVERSEYES
	inhand_icon_state = "bluetag_helmet"
	armor_type = /datum/armor/helmet_bluetaghelm
	// Offer about the same protection as a hardhat.
	dog_fashion = null

/datum/armor/helmet_bluetaghelm
	melee = 15
	bullet = 10
	laser = 20
	energy = 10
	bomb = 20
	acid = 50

/obj/item/clothing/head/helmet/knight
	name = "medieval helmet"
	desc = "A classic metal helmet."
	icon_state = "knight_green"
	inhand_icon_state = "knight_helmet"
	armor_type = /datum/armor/helmet_knight
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDESNOUT
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH
	strip_delay = 80
	dog_fashion = null

/datum/armor/helmet_knight
	melee = 50
	bullet = 10
	laser = 10
	energy = 10
	fire = 80
	acid = 80

/obj/item/clothing/head/helmet/knight/blue
	icon_state = "knight_blue"

/obj/item/clothing/head/helmet/knight/yellow
	icon_state = "knight_yellow"

/obj/item/clothing/head/helmet/knight/red
	icon_state = "knight_red"

/obj/item/clothing/head/helmet/knight/greyscale
	name = "knight helmet"
	desc = "A classic medieval helmet, if you hold it upside down you could see that it's actually a bucket."
	icon_state = "knight_greyscale"
	inhand_icon_state = null
	armor_type = /datum/armor/knight_greyscale
	material_flags = MATERIAL_EFFECTS | MATERIAL_ADD_PREFIX | MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS //Can change color and add prefix

/datum/armor/knight_greyscale
	melee = 35
	bullet = 10
	laser = 10
	energy = 10
	bomb = 10
	bio = 10
	fire = 40
	acid = 40

/obj/item/clothing/head/helmet/skull
	name = "skull helmet"
	desc = "An intimidating tribal helmet, it doesn't look very comfortable."
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDESNOUT
	flags_cover = HEADCOVERSEYES
	armor_type = /datum/armor/helmet_skull
	icon_state = "skull"
	inhand_icon_state = null
	strip_delay = 100

/datum/armor/helmet_skull
	melee = 35
	bullet = 25
	laser = 25
	energy = 35
	bomb = 25
	fire = 50
	acid = 50

/obj/item/clothing/head/helmet/durathread
	name = "durathread helmet"
	desc = "A helmet made from durathread and leather."
	icon_state = "durathread"
	inhand_icon_state = "durathread_helmet"
	resistance_flags = FLAMMABLE
	armor_type = /datum/armor/helmet_durathread
	strip_delay = 60

/datum/armor/helmet_durathread
	melee = 20
	bullet = 10
	laser = 30
	energy = 40
	bomb = 15
	fire = 40
	acid = 50
	wound = 5

/obj/item/clothing/head/helmet/rus_helmet
	name = "russian helmet"
	desc = "It can hold a bottle of vodka."
	icon_state = "rus_helmet"
	inhand_icon_state = "rus_helmet"
	armor_type = /datum/armor/helmet_rus_helmet

/datum/armor/helmet_rus_helmet
	melee = 25
	bullet = 30
	energy = 10
	bomb = 10
	fire = 20
	acid = 50
	wound = 5

/obj/item/clothing/head/helmet/rus_helmet/Initialize(mapload)
	. = ..()

	create_storage(storage_type = /datum/storage/pockets/helmet)

/obj/item/clothing/head/helmet/rus_ushanka
	name = "battle ushanka"
	desc = "100% bear."
	icon_state = "rus_ushanka"
	inhand_icon_state = "rus_ushanka"
	body_parts_covered = HEAD
	cold_protection = HEAD
	min_cold_protection_temperature = SPACE_HELM_MIN_TEMP_PROTECT
	armor_type = /datum/armor/helmet_rus_ushanka

/datum/armor/helmet_rus_ushanka
	melee = 25
	bullet = 20
	laser = 20
	energy = 30
	bomb = 20
	bio = 50
	fire = -10
	acid = 50
	wound = 5

/obj/item/clothing/head/helmet/elder_atmosian
	name = "\improper Elder Atmosian Helmet"
	desc = "A superb helmet made with the toughest and rarest materials available to man."
	icon_state = "h2helmet"
	inhand_icon_state = "h2_helmet"
	armor_type = /datum/armor/helmet_elder_atmosian
	material_flags = MATERIAL_EFFECTS | MATERIAL_COLOR | MATERIAL_AFFECT_STATISTICS //Can change color and add prefix
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDESNOUT
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH

/datum/armor/helmet_elder_atmosian
	melee = 30
	bullet = 30
	laser = 30
	energy = 30
	bomb = 85
	bio = 10
	fire = 100
	acid = 40
	wound = 15

/obj/item/clothing/head/helmet/laserproof
	name = "reflector helmet"
	desc = "A helmet that excels in protecting the wearer against energy projectiles, as well as reflecting them."
	icon_state = "helmet_reflec"
	armor_type = /datum/armor/armor_laserproof
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/head/helmet/laserproof/IsReflect(def_zone)
	if(def_zone != BODY_ZONE_HEAD) //If not shot where ablative is covering you, you don't get the reflection bonus!
		return FALSE
	return TRUE

/obj/item/clothing/head/helmet/toggleable
	dog_fashion = null

/obj/item/clothing/head/helmet/toggleable/attack_self(mob/user)
	if(!try_toggle())
		return
	adjust_visor(user)

///Attempt to toggle the visor. Returns true if it does the thing.
/obj/item/clothing/head/helmet/toggleable/proc/try_toggle()
	return TRUE

/obj/item/clothing/head/helmet/toggleable/update_icon_state()
	. = ..()
	base_icon_state = "[initial(base_icon_state)]"
	var/datum/component/seclite_attachable/light = GetComponent(/datum/component/seclite_attachable)
	if(up)
		base_icon_state += "up"
	light?.on_update_icon_state(src)
	if(!light)
		icon_state = base_icon_state

/obj/item/clothing/head/helmet/toggleable/riot
	name = "riot helmet"
	desc = "It's a helmet specifically designed to protect against close range attacks."
	icon_state = "riot"
	base_icon_state = "riot"
	inhand_icon_state = "riot_helmet"
	toggle_message = "You pull the visor down on the"
	alt_toggle_message = "You push the visor up on the"
	armor_type = /datum/armor/toggleable_riot
	strip_delay = 80
	actions_types = list(/datum/action/item_action/toggle)
	flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH | PEPPERPROOF
	visor_flags_cover = HEADCOVERSEYES | HEADCOVERSMOUTH | PEPPERPROOF
	equip_sound = 'sound/items/handling/helmet/helmet_equip1.ogg'
	pickup_sound = 'sound/items/handling/helmet/helmet_pickup1.ogg'
	drop_sound = 'sound/items/handling/helmet/helmet_drop1.ogg'
	desc_controls = "CTRL-Click to toggle the chinstrap."

/datum/armor/toggleable_riot
	melee = 50
	bullet = 10
	laser = 10
	energy = 10
	fire = 80
	acid = 80
	wound = 15

/obj/item/clothing/head/helmet/toggleable/riot/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/adjust_fishing_difficulty, 2)
	AddComponent(/datum/component/seclite_attachable, light_icon_state = "flight")

/obj/item/clothing/head/helmet/toggleable/justice
	name = "helmet of justice"
	desc = "WEEEEOOO. WEEEEEOOO. WEEEEOOOO."
	icon_state = "justice"
	base_icon_state = "justice"
	inhand_icon_state = "justice_helmet"
	toggle_message = "You turn off the lights on the"
	alt_toggle_message = "You turn on the lights on the"
	flags_inv = HIDEHAIR|HIDEEARS|HIDEEYES
	actions_types = list(/datum/action/item_action/toggle_helmet_light)
	///Cooldown for toggling the visor.
	COOLDOWN_DECLARE(visor_toggle_cooldown)
	///Looping sound datum for the siren helmet
	var/datum/looping_sound/siren/weewooloop
	///The type of looping sound datum we use
	var/weewooloop_type = /datum/looping_sound/siren

/obj/item/clothing/head/helmet/toggleable/justice/try_toggle()
	if(!COOLDOWN_FINISHED(src, visor_toggle_cooldown))
		return FALSE
	COOLDOWN_START(src, visor_toggle_cooldown, 2 SECONDS)
	return TRUE

/obj/item/clothing/head/helmet/toggleable/justice/Initialize(mapload)
	. = ..()
	weewooloop = new weewooloop_type(src, FALSE, FALSE)

/obj/item/clothing/head/helmet/toggleable/justice/Destroy()
	QDEL_NULL(weewooloop)
	return ..()

/obj/item/clothing/head/helmet/toggleable/justice/attack_self(mob/user)
	. = ..()
	if(up)
		weewooloop.start()
	else
		weewooloop.stop()

/obj/item/clothing/head/helmet/toggleable/justice/escape
	name = "alarm helmet"
	desc = "WEEEEOOO. WEEEEEOOO. STOP THAT MONKEY. WEEEOOOO."
	icon_state = "justice2"
	base_icon_state = "justice2"

#define MEDICAL_HELMET_DEFAULT 0
#define MEDICAL_HELMET_SHOUTING 1
#define MEDICAL_HELMET_YELLING 2
#define MEDICAL_HELMET_EXTREME 3

/obj/item/clothing/head/helmet/toggleable/justice/medical
	name = "medical emergency helmet"
	desc = "A fragile, circuitry embedded helmet that was an old R&D project to help medical personnel in emergency retrieval."
	icon_state = "justice_medical"
	base_icon_state = "justice_medical"
	inhand_icon_state = null
	weewooloop_type = /datum/looping_sound/siren/alt
	var/mode = MEDICAL_HELMET_DEFAULT
	COOLDOWN_DECLARE(forcesay_cooldown)
	var/list/forcesay_phrases = list(
		"Move! Out of the way",
		"Medical emergency! Clear the way",
		"Clear the way",
		"Out of the way",
		"Move out of the way",
		"Medical emergency",
	)

/obj/item/clothing/head/helmet/toggleable/justice/medical/examine_more(mob/user)
	. = ..()
	if(!iscarbon(loc))
		return
	var/mob/living/carbon/wearer = loc
	if(wearer?.head == src)
		return
	if(mode == MEDICAL_HELMET_EXTREME)
		. += "A small display on the inside of the helmet next to the amplifier control flashes a bright red [span_red("[mode]")]."
	else
		. += "A small display on the inside of the helmet next to the amplifier flashes a [mode]."

/obj/item/clothing/head/helmet/toggleable/justice/medical/screwdriver_act(mob/living/carbon/human/user, obj/item/I)
	if(..())
		return TRUE
	switch(mode)
		if(MEDICAL_HELMET_DEFAULT)
			to_chat(user, span_notice("You set the amplifier control to the middle position."))
			mode = MEDICAL_HELMET_SHOUTING
		if(MEDICAL_HELMET_SHOUTING)
			to_chat(user, span_notice("You set the amplifier control to the last position."))
			mode = MEDICAL_HELMET_YELLING
		if(MEDICAL_HELMET_YELLING)
			to_chat(user, span_notice("You set the amplifier control to the first position."))
			mode = MEDICAL_HELMET_DEFAULT
		if(MEDICAL_HELMET_EXTREME)
			to_chat(user, span_danger("You adjust amplifier control but nothing happens, probably because it's broken."))
	return TRUE

/obj/item/clothing/head/helmet/toggleable/justice/medical/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return
	obj_flags |= EMAGGED
	mode = MEDICAL_HELMET_EXTREME
	do_sparks(3, FALSE, src)
	sleep(1 SECONDS)
	playsound(src, 'sound/machines/microwave/microwave-end.ogg', 100, FALSE)
	balloon_alert(user, "safeties shorted!")

/obj/item/clothing/head/helmet/toggleable/justice/medical/equipped(mob/M, slot)
	. = ..()
	if(slot & ITEM_SLOT_HEAD)
		RegisterSignal(M, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	else
		UnregisterSignal(M, COMSIG_MOB_SAY)

/obj/item/clothing/head/helmet/toggleable/justice/medical/dropped(mob/M)
	. = ..()
	UnregisterSignal(M, COMSIG_MOB_SAY)

/obj/item/clothing/head/helmet/toggleable/justice/medical/proc/handle_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER
	var/message = speech_args[SPEECH_MESSAGE]
	if(message[1] != "*" && mode != MEDICAL_HELMET_DEFAULT && up)
		switch(mode)
			if(MEDICAL_HELMET_SHOUTING)
				message += "!"
			if(MEDICAL_HELMET_YELLING, MEDICAL_HELMET_EXTREME)
				message += "!!"
		speech_args[SPEECH_MESSAGE] = message


/obj/item/clothing/head/helmet/toggleable/justice/medical/visor_toggling()
	. = ..()
	if(up)
		START_PROCESSING(SSobj, src)
	else
		STOP_PROCESSING(SSobj, src)

/obj/item/clothing/head/helmet/toggleable/justice/medical/process(seconds_per_tick)
	if(!COOLDOWN_FINISHED(src, forcesay_cooldown))
		return
	if(!iscarbon(loc))
		return
	var/mob/living/carbon/wearer = loc
	if(wearer.head != src)
		return
	if(!mode)
		return
	if(wearer.stat == DEAD)
		return
	COOLDOWN_START(src, forcesay_cooldown, 6 SECONDS)
	wearer.say("[pick(forcesay_phrases)]", forced = "(Emergency Medical Helmet Line)")

	if(mode != MEDICAL_HELMET_EXTREME)
		return

	if(ishuman(wearer))
		var/mob/living/carbon/human/brain_ouchy_victim = wearer
		brain_ouchy_victim.emote("twitch")
		brain_ouchy_victim.apply_damage(25,BRAIN,BODY_ZONE_HEAD,FALSE,FALSE,FALSE)
		do_sparks(3, FALSE, src)


/obj/item/clothing/head/helmet/toggleable/justice/medical/Destroy()
	. = ..()
	STOP_PROCESSING(SSobj, src)

#undef MEDICAL_HELMET_DEFAULT
#undef MEDICAL_HELMET_SHOUTING
#undef MEDICAL_HELMET_YELLING
#undef MEDICAL_HELMET_EXTREME


/obj/item/clothing/head/helmet/swat/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/adjust_fishing_difficulty, 3)

/obj/item/clothing/head/helmet/knight/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/adjust_fishing_difficulty, 3)
