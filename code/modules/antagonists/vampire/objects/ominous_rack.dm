#define RACK_TEACH_COST 150
#define RACK_FAVORITE_CHOICE "Favorite"

/obj/structure/vampire/ominous_rack
	name = "ominous rack"
	desc = "An iron frame fitted with heavy straps. Whatever it's for, you don't want to find out."
	icon = 'icons/obj/antags/vampire/vamp_obj.dmi'
	icon_state = "ominous_rack"
	anchored = FALSE
	density = TRUE
	can_buckle = TRUE
	buckle_lying = 180
	ghost_desc = "This is a vampire's rack. Vampires strap victims to it to hold them still for Share Blood, and strap in their own vassals to teach them a lesser power or name a favorite."
	vampire_desc = "Drag a victim onto it to strap them in, holding them still for Share Blood. Right-click it to release them.\n\
		Strap in one of your own vassals and click it to teach them a lesser power from a discipline you know at level 2 or higher, replacing whatever you taught them before. You can also name one vassal your favorite. Either costs 150 blood."
	vassal_desc = "Your master straps victims to this to hold them still for Share Blood. Help bring prey here; you can unstrap anyone instantly.\n\
		Your master can also strap you in to teach you a lesser power, or to name you their favorite."
	curator_desc = "Vampires strap victims to this rack to hold them still while they force their blood down their throats, and to teach their vassals unholy powers.\n\
		Pulling someone off takes 10 seconds, or 20 to wriggle free yourself."

	custom_materials = list(/datum/material/iron = SHEET_MATERIAL_AMOUNT * 8)

/obj/structure/vampire/ominous_rack/examine(mob/user)
	. = ..()
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	if(vampiredatum)
		var/remaining_vassals = max_vampire_vassals() - vampiredatum.count_vassals()
		if(remaining_vassals > 0)
			. += span_info("You are currently capable of creating <b>[remaining_vassals]</b> more vassal[remaining_vassals == 1 ? "" : "s"].")
		else
			. += span_warning("You cannot create any more vassals at the moment!")

/obj/structure/vampire/ominous_rack/deconstruct(disassembled = TRUE)
	. = ..()
	new /obj/item/stack/sheet/iron(src.loc, 4)
	new /obj/item/stack/rods(loc, 4)
	qdel(src)

/obj/structure/vampire/ominous_rack/mouse_drop_receive(atom/dropped, mob/user, params)
	if(DOING_INTERACTION(user, DOAFTER_SOURCE_OMINOUS_RACK))
		return
	var/mob/living/living_target = dropped
	if(!anchored && IS_VAMPIRE(user))
		to_chat(user, span_warning("Secure \the [src] in your haven before using it."))
		return
	// Default checks
	if(!isliving(living_target) || !living_target.Adjacent(src) || living_target == user || !isliving(user) || has_buckled_mobs() || user.incapacitated() || living_target.buckled)
		return
	// Don't buckle Silicon to it please.
	if(issilicon(living_target))
		if(IS_VAMPIRE(user))
			to_chat(user, span_warning("A machine has no blood to bind; strapping [living_target] here would be pointless."))
		else
			to_chat(user, span_warning("[living_target] won't fit into \the [src]'s restraints."))
		return
	if(do_after(user, 5 SECONDS, living_target, interaction_key = DOAFTER_SOURCE_OMINOUS_RACK))
		set_density(FALSE)
		attach_victim(living_target, user)
		set_density(TRUE)

/**
 * Attempts to buckle target into the rack
 */
/obj/structure/vampire/ominous_rack/proc/attach_victim(mob/living/target, mob/living/user)
	if(!buckle_mob(target))
		return
	user.visible_message(
		span_notice("[user] straps [target] into the rack, immobilizing [target.p_them()]."),
		span_boldnotice("You secure [target] tightly in place. [target.p_They()] won't escape you now."))

	playsound(loc, 'sound/effects/pop_expl.ogg', vol = 25, vary = TRUE)
	update_appearance(UPDATE_ICON)

/// Attempt Unbuckle
/obj/structure/vampire/ominous_rack/user_unbuckle_mob(mob/living/buckled_mob, mob/user)
	if(HAS_MIND_TRAIT(user, TRAIT_VAMPIRE_ALIGNED))
		return ..()

	if(buckled_mob == user)
		buckled_mob.visible_message(
			span_danger("[user] tries to release [user.p_them()]self from the rack!"),
			span_danger("You attempt to release yourself from the rack!"),
			span_hear("You hear iron straps straining."),
		)
		if(!do_after(user, 20 SECONDS, buckled_mob))
			return FALSE
	else
		buckled_mob.visible_message(
			span_danger("[user] tries to pull [buckled_mob] from the rack!"),
			span_danger("You attempt to release [buckled_mob] from the rack!"),
			span_hear("You hear iron straps straining."),
		)
		if(!do_after(user, 10 SECONDS, buckled_mob))
			return FALSE

	return ..()

/obj/structure/vampire/ominous_rack/post_unbuckle_mob(mob/living/unbuckled_mob)
	visible_message(span_notice("[unbuckled_mob][unbuckled_mob.stat == DEAD ? "'s corpse" : ""] slides off the rack."))
	update_appearance(UPDATE_ICON)

/obj/structure/vampire/ominous_rack/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(!. || !has_buckled_mobs() || DOING_INTERACTION(user, DOAFTER_SOURCE_OMINOUS_RACK))
		return FALSE

	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	var/mob/living/carbon/buckled_person = pick(buckled_mobs)

	// oh no let me free this poor soul
	if(!vampiredatum)
		user_unbuckle_mob(buckled_person, user)
		return TRUE

	var/datum/antagonist/vassal/vassaldatum = IS_VASSAL(buckled_person)
	if(vassaldatum?.master != vampiredatum)
		balloon_alert(user, "share your blood with them!")
		return TRUE

	pick_discipline(user, vampiredatum, buckled_person)
	return TRUE

/obj/structure/vampire/ominous_rack/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(!has_buckled_mobs() || !isliving(user) || DOING_INTERACTION(user, DOAFTER_SOURCE_OMINOUS_RACK))
		return
	var/mob/living/carbon/buckled_carbons = pick(buckled_mobs)
	if(buckled_carbons)
		if(user == owner.current)
			unbuckle_mob(buckled_carbons)
		else
			user_unbuckle_mob(buckled_carbons, user)

/obj/structure/vampire/ominous_rack/proc/pick_discipline(mob/living/user, datum/antagonist/vampire/vampiredatum, mob/living/carbon/target)
	var/datum/antagonist/vassal/vassaldatum = IS_VASSAL(target)
	var/list/radial_display = list()
	if(!vassaldatum.favorite && !vampiredatum.favorite_vassal)
		var/datum/radial_menu_choice/favorite_option = new
		favorite_option.image = image(icon = 'icons/mob/huds/vampire.dmi', icon_state = "vassal6")
		favorite_option.info = "[span_boldnotice("Favorite")]\n[span_cult("Make [target] your favorite vassal. They resist mindshields, hold more of your blood, and can learn stronger powers, but they suffer for your clan's curse and wither without your blood.")]"
		radial_display[RACK_FAVORITE_CHOICE] = favorite_option
	for(var/datum/discipline/discipline as anything in vampiredatum.owned_disciplines)
		var/datum/action/cooldown/vampire/power_type = discipline.vassal_power_for(vassaldatum)
		if(!power_type || discipline.level < 2 || vassaldatum.taught_power?.type == power_type)
			continue
		var/datum/radial_menu_choice/option = new
		option.image = image(icon = 'icons/mob/actions/actions_vampire_disciplines.dmi', icon_state = discipline.icon_state)
		option.info = "[span_boldnotice(discipline.name)]\n[span_cult(initial(power_type.desc))]"
		radial_display[discipline.name] = option

	if(!length(radial_display))
		balloon_alert(user, "nothing you can teach!")
		return

	var/choice = show_radial_menu(user, src, radial_display, require_near = TRUE)
	if(!choice)
		return
	if(choice == RACK_FAVORITE_CHOICE)
		make_favorite(user, target)
		return
	for(var/datum/discipline/discipline as anything in vampiredatum.owned_disciplines)
		if(discipline.name == choice)
			teach_discipline(user, target, discipline)
			return

/// Everything after the radial pick, so it all still works with no client around.
/obj/structure/vampire/ominous_rack/proc/teach_discipline(mob/living/user, mob/living/carbon/target, datum/discipline/discipline)
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	var/datum/antagonist/vassal/vassaldatum = IS_VASSAL(target)
	if(!vampiredatum || vassaldatum?.master != vampiredatum || !discipline.vassal_power_for(vassaldatum))
		return FALSE
	if(discipline.level < 2)
		balloon_alert(user, "you don't know [discipline.name]!")
		return FALSE
	if(vassaldatum.taught_power?.type == discipline.vassal_power_for(vassaldatum))
		balloon_alert(user, "[target.p_they()] already know[target.p_s()] it!")
		return FALSE
	if(vampiredatum.current_vitae < RACK_TEACH_COST)
		balloon_alert(user, "not enough blood!")
		return FALSE

	user.balloon_alert_to_viewers("carves bloody runes...", "teaching [discipline.name]...")
	if(!do_after(user, 5 SECONDS, target, interaction_key = DOAFTER_SOURCE_OMINOUS_RACK))
		balloon_alert(user, "interrupted!")
		return FALSE
	if(!(target in buckled_mobs) || vampiredatum.current_vitae < RACK_TEACH_COST || QDELETED(vassaldatum) || vassaldatum.master != vampiredatum)
		return FALSE

	var/datum/action/cooldown/vampire/power_type = discipline.vassal_power_for(vassaldatum)
	vampiredatum.adjust_vitae(-RACK_TEACH_COST)
	vassaldatum.teach_power(power_type)
	to_chat(target, span_cult("[user] carves the secrets of [discipline.name] into your flesh. You can now use [initial(power_type.name)]."))
	to_chat(user, span_notice("You teach [target] [initial(power_type.name)]."))
	return TRUE

/// Everything after the radial pick, same as teaching.
/obj/structure/vampire/ominous_rack/proc/make_favorite(mob/living/user, mob/living/carbon/target)
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	var/datum/antagonist/vassal/vassaldatum = IS_VASSAL(target)
	if(!vampiredatum || vassaldatum?.master != vampiredatum)
		return FALSE
	if(vassaldatum.favorite || vampiredatum.favorite_vassal)
		balloon_alert(user, "you already have a favorite!")
		return FALSE
	if(vampiredatum.current_vitae < RACK_TEACH_COST)
		balloon_alert(user, "not enough blood!")
		return FALSE

	user.balloon_alert_to_viewers("carves bloody runes...", "choosing a favorite...")
	if(!do_after(user, 5 SECONDS, target, interaction_key = DOAFTER_SOURCE_OMINOUS_RACK))
		balloon_alert(user, "interrupted!")
		return FALSE
	if(!(target in buckled_mobs) || vampiredatum.current_vitae < RACK_TEACH_COST || QDELETED(vassaldatum) || vassaldatum.master != vampiredatum || vampiredatum.favorite_vassal)
		return FALSE

	vampiredatum.adjust_vitae(-RACK_TEACH_COST)
	vassaldatum.make_favorite()
	return TRUE

#undef RACK_FAVORITE_CHOICE
#undef RACK_TEACH_COST
