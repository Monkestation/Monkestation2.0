#define RACK_TEACH_COST 150
#define RACK_FAVORITE_CHOICE "Favorite"

/obj/structure/vampire/vassalrack
	name = "vassalization rack"
	desc = "If this wasn't meant for brainwashing, then someone has some fairly horrifying hobbies."
	icon = 'icons/obj/antags/vampire/vamp_obj.dmi'
	icon_state = "vassalrack"
	anchored = FALSE
	density = TRUE
	can_buckle = TRUE
	buckle_lying = 180
	ghost_desc = "This is a vassalization rack. Vampires strap victims to it to hold them still, and teach their vassals some of their power here."
	vampire_desc = "This is a vassalization rack. Drag a victim onto it to hold them still for Share Blood; right-click the rack to release them.\n\
		Strap one of your own vassals in and click the rack to teach them a lesser power from one of your disciplines, or to make them your favorite, for 150 blood each."
	vassal_desc = "This is a vassalization rack, where your master holds victims still to share their blood.\n\
		Help your master bring prey here and keep them bound. Your master can also strap you in to teach you a fraction of their power, or to name you their favorite."
	curator_desc = "A vassalization rack used by vampires to restrain crew members while forcing them to drink tainted blood.\n\
		They often bind or cuff their victims first, leaving a window to intervene before the bond takes hold."

	custom_materials = list(/datum/material/iron = SHEET_MATERIAL_AMOUNT * 8)

/obj/structure/vampire/vassalrack/examine(mob/user)
	. = ..()
	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(user)
	if(vampiredatum)
		var/remaining_vassals = max_vampire_vassals() - vampiredatum.count_vassals()
		if(remaining_vassals > 0)
			. += span_info("You are currently capable of creating <b>[remaining_vassals]</b> more vassal[remaining_vassals == 1 ? "" : "s"].")
		else
			. += span_warning("You cannot create any more vassals at the moment!")

/obj/structure/vampire/vassalrack/deconstruct(disassembled = TRUE)
	. = ..()
	new /obj/item/stack/sheet/iron(src.loc, 4)
	new /obj/item/stack/rods(loc, 4)
	qdel(src)

/obj/structure/vampire/vassalrack/mouse_drop_receive(atom/dropped, mob/user, params)
	if(DOING_INTERACTION(user, DOAFTER_SOURCE_PERSUASION_RACK))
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
	if(do_after(user, 5 SECONDS, living_target, interaction_key = DOAFTER_SOURCE_PERSUASION_RACK))
		set_density(FALSE)
		attach_victim(living_target, user)
		set_density(TRUE)

/**
 * Attempts to buckle target into the Vassalization Rack
 */
/obj/structure/vampire/vassalrack/proc/attach_victim(mob/living/target, mob/living/user)
	if(!buckle_mob(target))
		return
	user.visible_message(
		span_notice("[user] straps [target] into the rack, immobilizing [target.p_them()]."),
		span_boldnotice("You secure [target] tightly in place. [target.p_They()] won't escape you now."))

	playsound(loc, 'sound/effects/pop_expl.ogg', vol = 25, vary = TRUE)
	update_appearance(UPDATE_ICON)

/// Attempt Unbuckle
/obj/structure/vampire/vassalrack/user_unbuckle_mob(mob/living/buckled_mob, mob/user)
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

/obj/structure/vampire/vassalrack/post_unbuckle_mob(mob/living/unbuckled_mob)
	visible_message(span_notice("[unbuckled_mob][unbuckled_mob.stat == DEAD ? "'s corpse" : ""] slides off the rack."))
	update_appearance(UPDATE_ICON)

/obj/structure/vampire/vassalrack/attack_hand(mob/user, list/modifiers)
	. = ..()
	if(!. || !has_buckled_mobs() || DOING_INTERACTION(user, DOAFTER_SOURCE_PERSUASION_RACK))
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

/obj/structure/vampire/vassalrack/attack_hand_secondary(mob/user, list/modifiers)
	. = ..()
	if(. == SECONDARY_ATTACK_CANCEL_ATTACK_CHAIN)
		return
	if(!has_buckled_mobs() || !isliving(user) || DOING_INTERACTION(user, DOAFTER_SOURCE_PERSUASION_RACK))
		return
	var/mob/living/carbon/buckled_carbons = pick(buckled_mobs)
	if(buckled_carbons)
		if(user == owner.current)
			unbuckle_mob(buckled_carbons)
		else
			user_unbuckle_mob(buckled_carbons, user)

/obj/structure/vampire/vassalrack/proc/pick_discipline(mob/living/user, datum/antagonist/vampire/vampiredatum, mob/living/carbon/target)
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
/obj/structure/vampire/vassalrack/proc/teach_discipline(mob/living/user, mob/living/carbon/target, datum/discipline/discipline)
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
	if(!do_after(user, 5 SECONDS, target, interaction_key = DOAFTER_SOURCE_PERSUASION_RACK))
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
/obj/structure/vampire/vassalrack/proc/make_favorite(mob/living/user, mob/living/carbon/target)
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
	if(!do_after(user, 5 SECONDS, target, interaction_key = DOAFTER_SOURCE_PERSUASION_RACK))
		balloon_alert(user, "interrupted!")
		return FALSE
	if(!(target in buckled_mobs) || vampiredatum.current_vitae < RACK_TEACH_COST || QDELETED(vassaldatum) || vassaldatum.master != vampiredatum || vampiredatum.favorite_vassal)
		return FALSE

	vampiredatum.adjust_vitae(-RACK_TEACH_COST)
	vassaldatum.make_favorite()
	return TRUE

#undef RACK_FAVORITE_CHOICE
#undef RACK_TEACH_COST
