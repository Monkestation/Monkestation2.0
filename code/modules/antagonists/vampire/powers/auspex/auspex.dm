#define AUSPEX_SENSE_VISION "Vision"
#define AUSPEX_SENSE_HEARING "Hearing"
#define AUSPEX_SENSE_SMELL "Smell"
#define AUSPEX_SENSE_TASTE "Taste"

/// What an aura looks like to Auspex right now, as list(color, phrase). Heightened Senses and Soul Painting both read it, so they always agree.
/proc/auspex_aura(mob/living/target)
	if(target.has_status_effect(/datum/status_effect/lasombra_dread) || target.has_status_effect(/datum/status_effect/terrified) || target.has_status_effect(/datum/status_effect/awed))
		return list("#ff9900", "flickers with fear")
	if(target.istate & ISTATE_HARM)
		return list("#ff2222", "burns with anger")
	if(target.mob_mood)
		if(target.mob_mood.mood_level >= MOOD_LEVEL_HAPPY2)
			return list("#ff5522", "glows warm and happy")
		if(target.mob_mood.mood_level <= MOOD_LEVEL_SAD2)
			return list("#999999", "hangs dull and gray")
	return list("#88aaff", "rests calm and steady")

/datum/discipline/auspex
	name = "Auspex"
	discipline_explanation = "Auspex is a Discipline of supernatural perception. Sharpened senses, auras laid bare, the memories clinging to objects, and voices sent straight into another mind.\n\
		The Malkavians especially have a bond with it, being seers at heart."
	icon_state = "auspex"

	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/auspex),
		2 = list(/datum/action/cooldown/vampire/auspex/two),
		3 = list(/datum/action/cooldown/vampire/auspex/three, /datum/action/cooldown/vampire/targeted/spirits_touch),
		4 = list(
			/datum/action/cooldown/vampire/auspex/four,
			/datum/action/cooldown/vampire/targeted/spirits_touch,
			/datum/action/cooldown/vampire/telepathy,
		),
		5 = list(
			/datum/action/cooldown/vampire/auspex/four,
			/datum/action/cooldown/vampire/targeted/spirits_touch,
			/datum/action/cooldown/vampire/telepathy,
			/datum/action/cooldown/vampire/psychic_projection,
		),
	)
	vassal_power = /datum/action/cooldown/vampire/auspex
	favorite_vassal_power = /datum/action/cooldown/vampire/auspex/two

/datum/discipline/auspex/toreador
	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/auspex),
		2 = list(/datum/action/cooldown/vampire/auspex/two),
		3 = list(/datum/action/cooldown/vampire/auspex/three, /datum/action/cooldown/vampire/targeted/spirits_touch),
		4 = list(
			/datum/action/cooldown/vampire/auspex/four,
			/datum/action/cooldown/vampire/targeted/spirits_touch,
			/datum/action/cooldown/vampire/telepathy,
			/datum/action/cooldown/vampire/targeted/soul_painting,
		),
		5 = list(
			/datum/action/cooldown/vampire/auspex/four,
			/datum/action/cooldown/vampire/targeted/spirits_touch,
			/datum/action/cooldown/vampire/telepathy,
			/datum/action/cooldown/vampire/targeted/soul_painting,
			/datum/action/cooldown/vampire/psychic_projection,
		),
	)

/datum/discipline/auspex/malkavian
	level_abilities = alist(
		1 = list(/datum/action/cooldown/vampire/auspex),
		2 = list(/datum/action/cooldown/vampire/auspex/two),
		3 = list(/datum/action/cooldown/vampire/auspex/three, /datum/action/cooldown/vampire/targeted/spirits_touch),
		4 = list(
			/datum/action/cooldown/vampire/auspex/four,
			/datum/action/cooldown/vampire/targeted/spirits_touch,
			/datum/action/cooldown/vampire/telepathy,
		),
		5 = list(
			/datum/action/cooldown/vampire/auspex/four,
			/datum/action/cooldown/vampire/targeted/spirits_touch,
			/datum/action/cooldown/vampire/telepathy,
			/datum/action/cooldown/vampire/astral_projection,
		),
	)

/datum/action/cooldown/vampire/auspex
	name = "Heightened Senses"
	desc = "Sharpen your senses far past mortal limits. Pick which ones when you activate it."
	button_icon_state = "power_auspex"
	power_explanation = "Activate to pick which senses to sharpen.\n\
		- Vision: you see farther, and your sight stretches ahead when you stand still. Your eyes grow sensitive to flashes.\n\
		- Hearing: you hear better, and catch radio chatter from headsets and intercoms within 3 tiles. Loud noises hurt more.\n\
		- Smell: you can remember a scent and track it.\n\
		- Taste: you can tell what chemicals are in things.\n\
		- Vision also reveals vampires hiding with Unseen Presence, if your Auspex beats their Obfuscate. On a tie, only within 2 tiles.\n\
		- Level 2 and up: Vision gives meson sight, and shows the aura of anyone you examine. Examine someone twice to read their aura closely, which costs 10 blood and works once per person every 5 minutes."
	vampire_power_flags = BP_AM_TOGGLE | BP_AM_STATIC_COOLDOWN
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 50
	constant_vitaecost = 1
	cooldown_time = 10 SECONDS
	var/zoom_out_amt = 2
	var/zoom_amt = 6
	/// The senses picked for this activation.
	var/list/active_senses
	/// When the owner last took a step, so the look-ahead waits for them to stand still.
	var/last_moved = 0
	/// The eyes we made more flash-sensitive, and by how much.
	var/obj/item/organ/internal/eyes/weakened_eyes
	var/eyes_change = 0
	/// The ears we made more fragile, and by how much.
	var/obj/item/organ/internal/ears/weakened_ears
	var/ears_change = 0
	/// Hiders currently shown to us through Unseen Presence.
	var/list/mob/living/unseen_shown
	/// REF of everyone whose aura we read closely, mapped to when.
	var/list/read_targets

/datum/action/cooldown/vampire/auspex/two
	vitaecost = 40
	constant_vitaecost = 2
	level_current = 2
	zoom_out_amt = 4
	zoom_amt = 7

/datum/action/cooldown/vampire/auspex/three
	vitaecost = 30
	constant_vitaecost = 3
	level_current = 3
	zoom_out_amt = 6
	zoom_amt = 8

/datum/action/cooldown/vampire/auspex/four
	vitaecost = 20
	constant_vitaecost = 4
	level_current = 4
	zoom_out_amt = 10
	zoom_amt = 10

/datum/action/cooldown/vampire/auspex/Destroy()
	UnregisterSignal(SSdcs, COMSIG_GLOB_RADIO_BROADCAST, PROC_REF(overhear))
	weakened_eyes = null
	weakened_ears = null
	unseen_shown = null
	return ..()

/datum/action/cooldown/vampire/auspex/Activate(atom/target)
	if(currently_active)
		return ..()
	if(!can_pay_cost() || !can_use())
		return FALSE
	var/static/list/all_senses = list(AUSPEX_SENSE_VISION, AUSPEX_SENSE_HEARING, AUSPEX_SENSE_SMELL, AUSPEX_SENSE_TASTE)
	var/picked = tgui_input_checkboxes(owner, "Which senses will you sharpen?", name, all_senses)
	if(!picked || QDELETED(src) || QDELETED(owner) || currently_active)
		return FALSE
	// the non-tgui fallback hands back one bare choice
	if(!islist(picked))
		picked = list(picked)
	var/list/picked_senses = picked & all_senses
	if(!length(picked_senses))
		return FALSE
	active_senses = picked_senses
	return ..()

/datum/action/cooldown/vampire/auspex/activate_power()
	. = ..()
	RegisterSignal(owner, COMSIG_MOB_LOGOUT, PROC_REF(on_logout))
	if(AUSPEX_SENSE_VISION in active_senses)
		sharpen_vision()
	if(AUSPEX_SENSE_HEARING in active_senses)
		sharpen_hearing()
	if(AUSPEX_SENSE_SMELL in active_senses)
		astype(owner, /mob/living/carbon)?.dna?.add_mutation(/datum/mutation/olfaction, REF(src))
	if(AUSPEX_SENSE_TASTE in active_senses)
		ADD_TRAIT(owner, TRAIT_REAGENT_SCANNER, REF(src))

/datum/action/cooldown/vampire/auspex/deactivate_power()
	if(!currently_active)
		return
	UnregisterSignal(owner, COMSIG_MOB_LOGOUT)
	if(AUSPEX_SENSE_VISION in active_senses)
		dull_vision()
	if(AUSPEX_SENSE_HEARING in active_senses)
		dull_hearing()
	if(AUSPEX_SENSE_SMELL in active_senses)
		astype(owner, /mob/living/carbon)?.dna?.remove_mutation(/datum/mutation/olfaction, REF(src))
	if(AUSPEX_SENSE_TASTE in active_senses)
		REMOVE_TRAIT(owner, TRAIT_REAGENT_SCANNER, REF(src))
	active_senses = null
	return ..()

/datum/action/cooldown/vampire/auspex/use_power()
	. = ..()
	if(. && (AUSPEX_SENSE_VISION in active_senses))
		update_unseen()

/datum/action/cooldown/vampire/auspex/proc/on_logout()
	SIGNAL_HANDLER
	deactivate_power()

/datum/action/cooldown/vampire/auspex/proc/sharpen_vision()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_moved))
	RegisterSignal(owner, COMSIG_ATOM_POST_DIR_CHANGE, PROC_REF(on_dir_change))
	owner.client?.change_view(get_zoomed_view(world.view, zoom_out_amt))
	look_ahead()

	var/mob/living/carbon/carbon_owner = owner
	weakened_eyes = carbon_owner.get_organ_slot(ORGAN_SLOT_EYES)
	if(weakened_eyes)
		var/new_protect = max(weakened_eyes.flash_protect - 2, FLASH_PROTECTION_HYPER_SENSITIVE)
		eyes_change = weakened_eyes.flash_protect - new_protect
		weakened_eyes.flash_protect = new_protect

	if(level_current >= 2)
		ADD_TRAIT(owner, TRAIT_MESON_VISION, REF(src))
		owner.update_sight()
		RegisterSignal(owner, COMSIG_MOB_EXAMINING, PROC_REF(on_examining))
		RegisterSignal(owner, COMSIG_MOB_EXAMINING_MORE, PROC_REF(on_examining_more))

	update_unseen()

/datum/action/cooldown/vampire/auspex/proc/dull_vision()
	UnregisterSignal(owner, list(COMSIG_MOVABLE_MOVED, COMSIG_ATOM_POST_DIR_CHANGE, COMSIG_MOB_EXAMINING, COMSIG_MOB_EXAMINING_MORE))
	REMOVE_TRAIT(owner, TRAIT_MESON_VISION, REF(src))
	owner.update_sight()
	if(!QDELETED(weakened_eyes))
		weakened_eyes.flash_protect += eyes_change
	weakened_eyes = null
	eyes_change = 0
	clear_unseen()

	// do this last in case weird client shit happens and runtimes
	var/client/client = owner.client
	if(client)
		client.change_view(CONFIG_GET(string/default_view))
		client.pixel_x = 0
		client.pixel_y = 0

/datum/action/cooldown/vampire/auspex/proc/sharpen_hearing()
	ADD_TRAIT(owner, TRAIT_GOOD_HEARING, REF(src))
	RegisterSignal(SSdcs, COMSIG_GLOB_RADIO_BROADCAST, PROC_REF(overhear))
	var/mob/living/carbon/carbon_owner = owner
	weakened_ears = carbon_owner.get_organ_slot(ORGAN_SLOT_EARS)
	if(weakened_ears)
		ears_change = 1
		weakened_ears.damage_multiplier += ears_change

/datum/action/cooldown/vampire/auspex/proc/dull_hearing()
	REMOVE_TRAIT(owner, TRAIT_GOOD_HEARING, REF(src))
	UnregisterSignal(SSdcs, COMSIG_GLOB_RADIO_BROADCAST)
	if(!QDELETED(weakened_ears))
		weakened_ears.damage_multiplier -= ears_change
	weakened_ears = null
	ears_change = 0

/datum/action/cooldown/vampire/auspex/proc/look_ahead()
	var/client/client = owner.client
	if(!client)
		return
	var/offset_x = 0
	var/offset_y = 0
	switch(owner.dir)
		if(NORTH)
			offset_y = zoom_amt
		if(EAST)
			offset_x = zoom_amt
		if(SOUTH)
			offset_y = -zoom_amt
		if(WEST)
			offset_x = -zoom_amt
	client.pixel_x = ICON_SIZE_X * offset_x
	client.pixel_y = ICON_SIZE_Y * offset_y

/datum/action/cooldown/vampire/auspex/proc/on_moved()
	SIGNAL_HANDLER
	last_moved = world.time
	var/client/client = owner.client
	if(client)
		client.pixel_x = 0
		client.pixel_y = 0
	addtimer(CALLBACK(src, PROC_REF(settle_look)), 1 SECONDS, TIMER_UNIQUE | TIMER_OVERRIDE)

/datum/action/cooldown/vampire/auspex/proc/settle_look()
	if(currently_active && (AUSPEX_SENSE_VISION in active_senses))
		look_ahead()

/datum/action/cooldown/vampire/auspex/proc/on_dir_change()
	SIGNAL_HANDLER
	if(world.time - last_moved >= 1 SECONDS)
		look_ahead()

/// Catches chatter from a nearby headset or intercom we aren't tuned into ourselves.
/datum/action/cooldown/vampire/auspex/proc/overhear(datum/source, list/radios, list/receive, atom/movable/virtualspeaker/virt, datum/language/language, message, frequency, list/spans, list/message_mods)
	SIGNAL_HANDLER
	if(owner.stat != CONSCIOUS || (owner in receive))
		return
	var/turf/owner_turf = get_turf(owner)
	var/list/nearby
	var/obj/item/radio/heard_radio
	for(var/obj/item/radio/radio as anything in radios)
		var/turf/radio_turf = get_turf(radio)
		if(radio_turf?.z != owner_turf.z || get_dist(owner_turf, radio_turf) > 3)
			continue
		nearby ||= dview(3, get_turf(owner))
		if(radio_turf in nearby)
			heard_radio = radio
			break
	if(!heard_radio)
		return
	var/source_name = ismob(heard_radio.loc) ? "[heard_radio.loc]'s [heard_radio.name]" : "[heard_radio]"
	var/translated = owner.translate_language(virt, language, message, spans, message_mods)
	var/heard = owner.compose_message(virt, language, translated, frequency, LAZYCOPY(spans), LAZYCOPY(message_mods))
	owner.show_message("[span_italics("Faintly, from [source_name]:")] [heard]", MSG_AUDIBLE)

/datum/action/cooldown/vampire/auspex/proc/on_examining(mob/source, atom/examining, list/examine_strings)
	SIGNAL_HANDLER
	if(!isliving(examining) || examining == owner)
		return
	var/mob/living/target = examining
	if(target.stat == DEAD)
		return
	var/list/aura = auspex_aura(target)
	examine_strings += "<span style='color:[aura[1]]'><i>[target.p_Their()] aura [aura[2]].</i></span>"

/datum/action/cooldown/vampire/auspex/proc/on_examining_more(mob/source, atom/examining, list/examine_list)
	SIGNAL_HANDLER
	if(!isliving(examining) || examining == owner)
		return
	var/mob/living/target = examining
	if(target.stat == DEAD)
		return
	var/last_read = LAZYACCESS(read_targets, REF(target))
	if(last_read && world.time - last_read < 5 MINUTES)
		examine_list += span_warning("[target.p_Their()] aura is still settling from your last reading.")
		return
	if(!HAS_TRAIT(owner, TRAIT_FRENZY))
		if(get_vitae() < 10)
			examine_list += span_warning("You're too hungry to focus on [target.p_their()] aura.")
			return
		pay_cost(10)
	LAZYSET(read_targets, REF(target), world.time)

	var/list/lines = list()
	var/datum/antagonist/vampire/target_vampire = IS_VAMPIRE(target)
	if(target_vampire?.diablerie_count > 0)
		lines += span_cultlarge("Black veins of stolen souls run through [target.p_their()] aura. A diablerist!")
	if(target.has_status_effect(/datum/status_effect/frenzy))
		lines += span_warning("[target.p_Their()] aura ripples and thrashes, barely held together.")
	if(target.has_status_effect(/datum/status_effect/blood_bond) && !IS_VASSAL(target) && !IS_VAMPIRE_THRALL(target))
		lines += span_warning("Fresh vampire blood moves through [target.p_them()].")
	vampiredatum_power?.my_clan?.auspex_read_extras(target, lines)
	if(!length(lines))
		if(target_vampire)
			lines += span_notice("A cold, quiet undead aura.")
		else if(issilicon(target))
			lines += span_notice("A dim, sterile pulse beneath metal.")
		else
			lines += span_notice("An ordinary, living aura.")
	examine_list += span_notice("<i>You look deep into [target]'s aura...</i>")
	examine_list += lines

/datum/action/cooldown/vampire/auspex/proc/update_unseen()
	clear_unseen()
	var/client/client = owner.client
	for(var/mob/living/hider in view(client?.view || world.view, owner))
		if(hider == owner)
			continue
		var/datum/action/cooldown/vampire/unseen_presence/hiding = locate() in hider.actions
		if(!hiding?.currently_active)
			continue
		if(level_current < hiding.level_current || (level_current == hiding.level_current && get_dist(owner, hider) > 2))
			continue
		show_unseen(hider)

/datum/action/cooldown/vampire/auspex/proc/show_unseen(mob/living/hider)
	var/image/glimpse = image(loc = hider)
	glimpse.appearance = hider.appearance
	glimpse.override = TRUE
	glimpse.alpha = 90
	glimpse.appearance_flags |= KEEP_TOGETHER
	glimpse.add_filter("auspex_outline", 1, outline_filter(size = 1, color = "#ff0000"))
	hider.add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/one_person, "auspex_unseen_[REF(src)]", glimpse, NONE, owner)
	LAZYADD(unseen_shown, hider)
	RegisterSignal(hider, COMSIG_QDELETING, PROC_REF(on_hider_deleted))

/datum/action/cooldown/vampire/auspex/proc/clear_unseen()
	for(var/mob/living/hider as anything in unseen_shown)
		hider.remove_alt_appearance("auspex_unseen_[REF(src)]")
		UnregisterSignal(hider, COMSIG_QDELETING)
	unseen_shown = null

/datum/action/cooldown/vampire/auspex/proc/on_hider_deleted(mob/living/source)
	SIGNAL_HANDLER
	LAZYREMOVE(unseen_shown, source)

#undef AUSPEX_SENSE_VISION
#undef AUSPEX_SENSE_HEARING
#undef AUSPEX_SENSE_SMELL
#undef AUSPEX_SENSE_TASTE
