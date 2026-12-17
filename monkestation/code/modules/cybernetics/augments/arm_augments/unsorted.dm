#define DOAFTER_SOURCE_STRONGARM_INTERACTION "strongarm interaction"

// Strong-Arm Implant //

/obj/item/organ/internal/cyberimp/arm/strongarm
	name = "\proper Strong-Arm empowered musculature implant"
	desc = "When implanted, this cybernetic implant will enhance the muscles of the arm to deliver more power-per-action. Install one in each arm \
		to pry open doors with your bare hands!"
	icon_state = "muscle_implant"

	zone = BODY_ZONE_R_ARM
	slot = ORGAN_SLOT_RIGHT_ARM_MUSCLE
	right_arm_organ_slot = ORGAN_SLOT_RIGHT_ARM_MUSCLE
	left_arm_organ_slot = ORGAN_SLOT_LEFT_ARM_MUSCLE

	actions_types = list()

	///The amount of damage dealt by the empowered attack.
	var/punch_damage = 5
	///Biotypes we apply an additional amount of damage too
	var/biotype_bonus_targets = MOB_BEAST | MOB_SPECIAL | MOB_MINING
	///Extra damage dealt to our targeted mobs
	var/biotype_bonus_damage = 20
	///IF true, the throw attack will not smash people into walls
	var/non_harmful_throw = TRUE
	///How far away your attack will throw your oponent
	var/attack_throw_range = 1
	///Minimum throw power of the attack
	var/throw_power_min = 1
	///Maximum throw power of the attack
	var/throw_power_max = 4
	///How long will the implant malfunction if it is EMP'd
	var/emp_base_duration = 9 SECONDS
	///How long before we get another slam punch; consider that these usually come in pairs of two
	var/slam_cooldown_duration = 5 SECONDS
	///Tracks how soon we can perform another slam attack
	COOLDOWN_DECLARE(slam_cooldown)

/obj/item/organ/internal/cyberimp/arm/strongarm/l
	zone = BODY_ZONE_L_ARM

/obj/item/organ/internal/cyberimp/arm/strongarm/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/organ_set_bonus, /datum/status_effect/organ_set_bonus/strongarm)

/obj/item/organ/internal/cyberimp/arm/strongarm/Insert(mob/living/carbon/reciever, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(ishuman(reciever)) //Sorry, only humans
		RegisterSignal(reciever, COMSIG_HUMAN_EARLY_UNARMED_ATTACK, PROC_REF(on_attack_hand))

/obj/item/organ/internal/cyberimp/arm/strongarm/Remove(mob/living/carbon/implant_owner, special = 0)
	. = ..()
	UnregisterSignal(implant_owner, COMSIG_HUMAN_EARLY_UNARMED_ATTACK)

/obj/item/organ/internal/cyberimp/arm/strongarm/emp_act(severity)
	. = ..()
	if((organ_flags & ORGAN_FAILING) || . & EMP_PROTECT_SELF)
		return
	owner.balloon_alert(owner, "your arm spasms wildly!")
	organ_flags |= ORGAN_FAILING
	addtimer(CALLBACK(src, PROC_REF(reboot)), 90 / severity)

/obj/item/organ/internal/cyberimp/arm/strongarm/on_limb_attached(mob/living/carbon/source, obj/item/bodypart/limb)
	. = ..()
	if(!QDELETED(hand))
		ADD_TRAIT(hand, TRAIT_BORG_PUNCHER, REF(src))

/obj/item/organ/internal/cyberimp/arm/strongarm/on_limb_detached(obj/item/bodypart/source)
	if(!QDELETED(hand) && source == hand)
		REMOVE_TRAIT(hand, TRAIT_BORG_PUNCHER, REF(src))
	return ..()

/obj/item/organ/internal/cyberimp/arm/strongarm/proc/reboot()
	organ_flags &= ~ORGAN_FAILING
	owner.balloon_alert(owner, "your arm stops spasming!")

/obj/item/organ/internal/cyberimp/arm/strongarm/proc/on_attack_hand(mob/living/carbon/human/source, atom/target, proximity, modifiers)
	SIGNAL_HANDLER

	if(source.get_active_hand() != source.get_bodypart(check_zone(zone)) || !proximity)
		return NONE
	if(!(source.istate & ISTATE_HARM) || (source.istate & ISTATE_SECONDARY))
		return NONE
	if(!isliving(target))
		return NONE
	var/datum/dna/dna = source.has_dna()
	if(dna?.check_mutation(/datum/mutation/hulk)) //NO HULK
		return NONE
	if(!COOLDOWN_FINISHED(src, slam_cooldown))
		return NONE

	var/mob/living/living_target = target

	source.changeNext_move(CLICK_CD_MELEE)
	var/picked_hit_type = pick("punch", "smash", "pummel", "bash", "slam")

	if(organ_flags & ORGAN_FAILING)
		if(source.body_position != LYING_DOWN && living_target != source && prob(50))
			to_chat(source, span_danger("You try to [picked_hit_type] [living_target], but lose your balance and fall!"))
			source.Knockdown(3 SECONDS)
			source.forceMove(get_turf(living_target))
		else
			to_chat(source, span_danger("Your muscles spasm!"))
			source.Paralyze(1 SECONDS)
		return COMPONENT_CANCEL_ATTACK_CHAIN

	if(ishuman(target))
		var/mob/living/carbon/human/human_target = target
		if(human_target.check_block(source, punch_damage, "[source]'s' [picked_hit_type]"))
			source.do_attack_animation(target)
			playsound(living_target.loc, 'sound/items/weapons/punchmiss.ogg', 25, TRUE, -1)
			log_combat(source, target, "attempted to [picked_hit_type]", "muscle implant")
			return COMPONENT_CANCEL_ATTACK_CHAIN

	var/ground_bounce = FALSE // funny flavor. if you hit someone who's floored you slam them into the ground, breaking tiles
	var/turf/target_turf = get_turf(living_target)

	var/obj/item/bodypart/attacking_bodypart = hand
	var/potential_damage = punch_damage
	potential_damage += rand(attacking_bodypart.unarmed_damage_low, attacking_bodypart.unarmed_damage_high)

	if(living_target.pulledby && living_target.pulledby.grab_state >= GRAB_AGGRESSIVE) // get pummeled idiot
		potential_damage *= attacking_bodypart.unarmed_pummeling_bonus
		if(living_target.body_position == LYING_DOWN)
			ground_bounce = TRUE

	var/is_correct_biotype = living_target.mob_biotypes & biotype_bonus_targets
	if(biotype_bonus_targets && is_correct_biotype) //If we are punching one of our special biotype targets, increase the damage floor by a factor of two.
		potential_damage += biotype_bonus_damage

	source.do_attack_animation(target, ATTACK_EFFECT_SMASH)
	playsound(living_target.loc, 'sound/items/weapons/punch1.ogg', 25, TRUE, -1)

	var/target_zone = living_target.get_random_valid_zone(source.zone_selected)
	var/armor_block = living_target.run_armor_check(target_zone, MELEE/*, armour_penetration = attacking_bodypart.unarmed_effectiveness*/)
	living_target.apply_damage(potential_damage, attacking_bodypart.attack_type, target_zone, armor_block)
	living_target.apply_damage(potential_damage, STAMINA, target_zone, armor_block)

	if(source.body_position != LYING_DOWN) //Throw them if we are standing
		var/atom/throw_target = get_edge_target_turf(living_target, source.dir)
		living_target.throw_at(throw_target, attack_throw_range, rand(throw_power_min,throw_power_max), source, gentle = non_harmful_throw)
		if(ground_bounce && isfloorturf(target_turf))
			var/turf/open/floor/crunched = target_turf
			crunched.crush() // crunch

	living_target.visible_message(
		span_danger("[source] [picked_hit_type]ed [living_target][ground_bounce ? " into [target_turf]" : ""]!"),
		span_userdanger("You're [picked_hit_type]ed by [source][ground_bounce ? " into [target_turf]" : ""]!"),
		span_hear("You hear a sickening sound of flesh hitting flesh!"),
		COMBAT_MESSAGE_RANGE,
		source,
	)

	to_chat(source, span_danger("You [picked_hit_type] [target][ground_bounce ? " into [target_turf]" : ""]!"))

	log_combat(source, target, "[picked_hit_type]ed", "muscle implant")

	COOLDOWN_START(src, slam_cooldown, slam_cooldown_duration)

	return COMPONENT_CANCEL_ATTACK_CHAIN

/datum/status_effect/organ_set_bonus/strongarm
	id = "organ_set_bonus_strongarm"
	organs_needed = 2
	bonus_activate_text = span_notice("Your improved arms allow you to open airlocks by force with your bare hands!")
	bonus_deactivate_text = span_notice("You can no longer force open airlocks with your bare hands.")
	required_biotype = NONE

/datum/status_effect/organ_set_bonus/strongarm/enable_bonus()
	. = ..()
	if(.)
		owner.AddElement(/datum/element/door_pryer, pry_time = 6 SECONDS, interaction_key = DOAFTER_SOURCE_STRONGARM_INTERACTION)

/datum/status_effect/organ_set_bonus/strongarm/disable_bonus()
	. = ..()
	owner.RemoveElement(/datum/element/door_pryer, pry_time = 6 SECONDS, interaction_key = DOAFTER_SOURCE_STRONGARM_INTERACTION)

/obj/item/organ/internal/cyberimp/arm/ammo_counter
	name = "S.M.A.R.T. ammo logistics system"
	desc = "Special inhand implant that allows transmits the current ammo and energy data straight to the user's visual cortex."
	icon = 'monkestation/code/modules/cybernetics/icons/surgery.dmi'
	icon_state = "hand_implant"
	implant_overlay = "hand_implant_overlay"
	implant_color = "#750137"

	actions_types = list()

	/// How much ammo do we have left?
	var/atom/movable/screen/cybernetics/ammo_counter/counter
	/// The gun that is being held by the arm that has this implant installed
	var/obj/item/gun/linked_gun
	/// The cell that is linked, really only found in energy guns because ballistic guns use magazines.
	var/obj/item/stock_parts/power_store/cell/linked_cell

/obj/item/organ/internal/cyberimp/arm/ammo_counter/Destroy()
	unlink_gun()
	remove_counter()
	return ..()

/obj/item/organ/internal/cyberimp/arm/ammo_counter/on_insert(mob/living/carbon/arm_owner)
	. = ..()
	RegisterSignals(arm_owner, list(COMSIG_MOB_EQUIPPED_ITEM, COMSIG_MOB_DROPPED_ITEM), PROC_REF(refresh))
	refresh()

/obj/item/organ/internal/cyberimp/arm/ammo_counter/on_remove(mob/living/carbon/arm_owner)
	. = ..()
	UnregisterSignal(arm_owner, list(COMSIG_MOB_EQUIPPED_ITEM, COMSIG_MOB_DROPPED_ITEM))
	unlink_gun()
	remove_counter()

/obj/item/organ/internal/cyberimp/arm/ammo_counter/on_limb_attached(mob/living/carbon/source, obj/item/bodypart/limb)
	SIGNAL_HANDLER
	. = ..()
	refresh()

/obj/item/organ/internal/cyberimp/arm/ammo_counter/on_limb_detached(obj/item/bodypart/source)
	SIGNAL_HANDLER
	. = ..()
	refresh()

/obj/item/organ/internal/cyberimp/arm/ammo_counter/proc/refresh(datum/source)
	SIGNAL_HANDLER
	var/obj/item/bodypart/arm = hand
	var/obj/item/gun/gun
	if(owner && arm && !QDELETED(arm) && arm.held_index)
		gun = owner.get_item_for_held_index(arm.held_index)
	var/shots = istype(gun) ? gun.get_shots_ready() : null
	if(isnull(shots))
		unlink_gun()
		remove_counter()
		return
	link_gun(gun)
	draw_counter(arm.held_index, shots)

/// Watch the gun (and cell if it has one) for any changes, stop watching if we switch to a new one.
/obj/item/organ/internal/cyberimp/arm/ammo_counter/proc/link_gun(obj/item/gun/gun)
	if(linked_gun != gun)
		unlink_gun()
		linked_gun = gun
		RegisterSignals(gun, list(COMSIG_GUN_CHAMBER_PROCESSED, COMSIG_ATOM_UPDATE_APPEARANCE), PROC_REF(refresh))
	var/obj/item/stock_parts/power_store/cell/cell = gun.get_cell()
	if(cell == linked_cell)
		return
	if(linked_cell)
		UnregisterSignal(linked_cell, COMSIG_CELL_CHANGE_POWER)
	linked_cell = cell
	if(cell)
		RegisterSignal(cell, COMSIG_CELL_CHANGE_POWER, PROC_REF(refresh))

/obj/item/organ/internal/cyberimp/arm/ammo_counter/proc/unlink_gun()
	if(linked_cell)
		UnregisterSignal(linked_cell, COMSIG_CELL_CHANGE_POWER)
		linked_cell = null
	if(linked_gun)
		UnregisterSignal(linked_gun, list(COMSIG_GUN_CHAMBER_PROCESSED, COMSIG_ATOM_UPDATE_APPEARANCE))
		linked_gun = null

/obj/item/organ/internal/cyberimp/arm/ammo_counter/proc/draw_counter(held_index, shots)
	var/datum/hud/hud = owner.hud_used
	if(!hud)
		return
	if(QDELETED(counter))
		counter = new(null, hud)
		counter.screen_loc = ui_hand_position(held_index, 1, 9)
		hud.infodisplay += counter
		owner.client?.screen += counter
	counter.maptext = MAPTEXT("<div align='center' valign='middle' style='position:relative; top:0px; left:6px'><font color='white'>[shots]</font></div>")

/obj/item/organ/internal/cyberimp/arm/ammo_counter/proc/remove_counter()
	if(!counter)
		return
	var/datum/hud/hud = counter.hud
	hud?.infodisplay -= counter
	hud?.mymob?.client?.screen -= counter
	QDEL_NULL(counter)

/obj/item/organ/internal/cyberimp/arm/ammo_counter/syndicate
	organ_flags = parent_type::organ_flags | ORGAN_HIDDEN

/obj/item/organ/internal/cyberimp/arm/cooler
	name = "sub-dermal cooling implant"
	desc = "Special inhand implant that cools you down if overheated."
	icon = 'monkestation/code/modules/cybernetics/icons/surgery.dmi'
	icon_state = "hand_implant"
	implant_overlay = "hand_implant_overlay"
	implant_color = "#00e1ff"

/obj/item/organ/internal/cyberimp/arm/cooler/on_life(seconds_per_tick, times_fired)
	. = ..()
	if(owner.bodytemperature > (owner.get_body_temp_normal() + 2 KELVIN))
		owner.adjust_bodytemperature(-0.25 KELVIN * seconds_per_tick, owner.get_body_temp_normal())

/obj/item/organ/internal/cyberimp/arm/heater
	name = "sub-dermal heater implant"
	desc = "Special inhand implant that heats you up if overcooled."
	icon = 'monkestation/code/modules/cybernetics/icons/surgery.dmi'
	icon_state = "hand_implant"
	implant_overlay = "hand_implant_overlay"
	implant_color = "#ff9100"

/obj/item/organ/internal/cyberimp/arm/heater/on_life(seconds_per_tick, times_fired)
	. = ..()
	if(owner.bodytemperature < (owner.get_body_temp_normal() - 2 KELVIN))
		owner.adjust_bodytemperature(0.25 KELVIN * seconds_per_tick, 0, owner.get_body_temp_normal())

#undef DOAFTER_SOURCE_STRONGARM_INTERACTION
