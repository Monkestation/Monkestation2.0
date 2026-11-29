/**
 *	# Archives of the Kindred:
 *
 *	A book that can only be used by Curators and Monster Hnters.
 *	When used on a player, after a short timer, will reveal if the player is a Vampire, including their real name and Clan.
 *	This book should not work on Vampires using the Blush of Life ability.
 *	Reading it normally will allow Curators to read what each Clan does, with some extra flavor text ones.
 *
 *	Regular Vampires won't have any negative effects from the book, while everyone else will get burns/eye damage.
 */
/obj/item/book/kindred
	name = "\improper Archive of the Kindred"
	desc = "A heavy, cryptic tome cataloguing the hidden truths of the undead. Only Curators and Monster Hunters can make sense of its ciphers."
	icon = 'icons/obj/antags/vampire/vamp_obj.dmi'
	lefthand_file = 'icons/mob/inhands/antag/vampire_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/antag/vampire_righthand.dmi'
	icon_state = "kindred_book"
	inhand_icon_state = "kindred_book"
	starting_title = "Archive of the Kindred"
	starting_author = "dozens of generations of Curators"
	unique = TRUE
	throw_speed = 1
	throw_range = 10
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/book/kindred/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/stationloving)

/obj/item/book/kindred/carving_act(mob/living/user, obj/item/tool)
	to_chat(user, span_notice("A quiet chill stays your hand from defacing the [starting_title]."))
	return ITEM_INTERACT_BLOCKING

///Attacking someone with the book.
/obj/item/book/kindred/interact_with_atom(mob/target, mob/living/user, list/modifiers)
	if(!ismob(target) || user == target || !user.can_read(src))
		return NONE
	if(DOING_INTERACTION(user, DOAFTER_SOURCE_ARCHIVE_OF_THE_KINDRED))
		return ITEM_INTERACT_BLOCKING
	if(!IS_VAMPIRE_HUNTER(user))
		if(!IS_VAMPIRE(user))
			to_chat(user, span_warning("The [src] scorches your fingers as you try to invoke it!"))
			user.apply_damage(3, BURN, pick(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM))
		else
			to_chat(user, span_notice("The ciphers in the [src] slide away from your undead eyes. Its wards were written to keep your kind out."))
		return ITEM_INTERACT_BLOCKING

	to_chat(user, span_notice("You begin carefully examining [target] while consulting the [src]..."))
	user.visible_message(span_notice("[user] studies [target] while consulting the [src]."), ignored_mobs = list(user))
	if(!do_after(user, 3 SECONDS, target, interaction_key = DOAFTER_SOURCE_ARCHIVE_OF_THE_KINDRED))
		to_chat(user, span_notice("You snap the [src] shut."))
		return ITEM_INTERACT_SUCCESS

	var/datum/antagonist/vampire/vampiredatum = IS_VAMPIRE(target)
	// Are we a Vampire | Are we on Blush of Life. If one is true, they will fail.
	if(vampiredatum && !HAS_TRAIT(target, TRAIT_BLUSH_OF_LIFE))
		to_chat(user, span_warning("[target], known among the Kindred as [vampiredatum.return_full_name()], [vampiredatum.my_clan ? "belongs to the [vampiredatum.my_clan]!" : "belongs to no clan."]"))
		user.log_message("used [src] to identify [key_name(target)] as a vampire.", LOG_ATTACK, color = "red")
		target.log_message("was identified as a vampire by [key_name(user)] with [src].", LOG_VICTIM, color = "orange", log_globally = FALSE)
	else
		to_chat(user, span_notice("You find no trace of the vampiric curse in [target]."))
	return ITEM_INTERACT_SUCCESS

/obj/item/book/kindred/ranged_interact_with_atom(atom/interacting_with, mob/living/user, list/modifiers)
	return interact_with_atom(interacting_with, user, modifiers)

/obj/item/book/kindred/attack_self(mob/living/user)
	if(!IS_VAMPIRE_HUNTER(user))
		if(IS_VAMPIRE(user))
			to_chat(user, span_notice("The ciphers in the [src] slide away from your undead eyes. Its wards were written to keep your kind out."))
		else
			to_chat(user, span_warning("Your eyes glaze over the dense, impenetrable ciphers. You can't make sense of a word."))
		return
	ui_interact(user)

/obj/item/book/kindred/ui_interact(mob/living/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "KindredBook", name)
		ui.set_autoupdate(FALSE)
		ui.open()

/obj/item/book/kindred/ui_static_data(mob/user)
	. = list("clans" = list())

	for(var/datum/vampire_clan/clan as anything in subtypesof(/datum/vampire_clan))
		.["clans"] += list(list(
			"name" = clan::name,
			"desc" = clan::description,
		))
