/datum/action/cooldown/vampire/targeted/soul_painting
	name = "Soul Painting"
	desc = "Sketch someone's soul onto a canvas, so anyone can see what they truly are."
	button_icon = 'icons/obj/art/artstuff.dmi'
	button_icon_state = "palette"
	power_explanation = "Hold an unfinished canvas and click someone within 7 tiles, then sketch for 5 seconds. Everyone nearby sees you do it.\n\
		Their portrait is painted onto the canvas in shades of their aura's color. It shows the face they wear, disguises and all.\n\
		Anyone who examines the canvas learns who it really shows, whose face they wear if it isn't their own, whether they're mortal or how much humanity they have left, their mood and what weighs on them most.\n\
		You can touch up and finish the canvas as usual afterwards. A new portrait on the same canvas replaces the old one."
	vampire_power_flags = NONE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 30
	cooldown_time = 30 SECONDS
	target_range = 7
	power_activates_immediately = FALSE
	prefire_message = "Whose soul will you paint?"

/datum/action/cooldown/vampire/targeted/soul_painting/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE
	if(!isliving(target_atom))
		return FALSE
	var/obj/item/canvas/canvas = owner.is_holding_item_of_type(/obj/item/canvas)
	if(!canvas)
		owner.balloon_alert(owner, "hold a canvas!")
		return FALSE
	if(canvas.finalized)
		owner.balloon_alert(owner, "that canvas is finished!")
		return FALSE
	return TRUE

/datum/action/cooldown/vampire/targeted/soul_painting/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/subject = target_atom
	var/obj/item/canvas/canvas = owner.is_holding_item_of_type(/obj/item/canvas)
	owner.visible_message(
		span_warning("[owner] sketches [subject] with unnerving focus."),
		span_notice("You begin to paint [subject]'s soul..."),
	)
	if(!do_after(owner, 5 SECONDS, subject, timed_action_flags = IGNORE_TARGET_LOC_CHANGE) || QDELETED(canvas) || !owner.is_holding(canvas))
		owner.balloon_alert(owner, "interrupted!")
		deactivate_power()
		return
	var/list/aura = auspex_aura(subject)
	var/reading = read_soul(subject, aura[2])
	var/subject_name = "[subject]"
	if(!paint_portrait(canvas, subject, aura[1]))
		owner.balloon_alert(owner, "interrupted!")
		deactivate_power()
		return
	canvas.AddComponent(/datum/component/soul_portrait, reading)
	to_chat(owner, span_notice("You finish [subject_name]'s portrait."))
	power_activated_sucessfully()

/datum/action/cooldown/vampire/targeted/soul_painting/proc/read_soul(mob/living/subject, aura_phrase)
	var/face = subject.get_visible_name()
	var/who = subject.real_name
	if(face != subject.real_name)
		who += " (wearing the face of [face])"
	var/datum/antagonist/vampire/subject_vampire = IS_VAMPIRE(subject)
	var/what
	if(!subject_vampire)
		what = "a mortal"
	else if(subject_vampire.humanity >= VAMPIRE_LOW_HUMANITY)
		what = "a vampire clinging to [subject.p_their()] humanity"
	else if(subject_vampire.humanity > VAMPIRE_HUMANITY_MONSTROUS)
		what = "a vampire slipping toward the Beast"
	else
		what = "a hollow monster"
	var/datum/mood_event/strongest
	for(var/category in subject.mob_mood?.mood_events)
		var/datum/mood_event/event = subject.mob_mood.mood_events[category]
		if(!strongest || abs(event.mood_change) > abs(strongest.mood_change))
			strongest = event
	var/lingering = strongest ? " It lingers on \"[strongest.description]\"" : ""
	return "[who], [what]. [subject.p_Their()] soul [aura_phrase].[lingering]"

/// Paints the subject's bust over the canvas in shades of their aura color, on a wash of that color. Returns FALSE if the canvas went away or got finished meanwhile.
/datum/action/cooldown/vampire/targeted/soul_painting/proc/paint_portrait(obj/item/canvas/canvas, mob/living/subject, aura_color)
	// render a copy of the appearance, not the mob itself, or every HUD image the painter sees on them gets painted too
	var/mutable_appearance/look = new(subject)
	look.dir = SOUTH
	var/icon/portrait
	var/rendered
	// throws "bad client" instead of returning null when the client can't render, so fall back to getFlatIcon
	try
		rendered = owner.client?.RenderIcon(look)
	catch
		rendered = null
	if(rendered)
		portrait = icon(rendered)
	else
		portrait = getFlatIcon(look, SOUTH, no_anim = TRUE)
	if(QDELETED(canvas) || canvas.finalized)
		return FALSE
	// RenderIcon pads around the tile for filters, so the head sits at the top of the middle 32px, not the top of the icon
	var/top = round(portrait.Height() / 2) + 16
	var/crop_height = 18
	var/crop_width = min(round(crop_height * canvas.width / canvas.height), portrait.Width())
	var/left = round((portrait.Width() - crop_width) / 2) + 1
	portrait.Crop(left, top - crop_height + 1, left + crop_width - 1, top)
	// grayscale by luminance, then shade it in the aura color
	var/list/aura_rgb = rgb2num(aura_color)
	var/aura_r = aura_rgb[1] / 255
	var/aura_g = aura_rgb[2] / 255
	var/aura_b = aura_rgb[3] / 255
	portrait.MapColors(0.299 * aura_r, 0.299 * aura_g, 0.299 * aura_b, 0.587 * aura_r, 0.587 * aura_g, 0.587 * aura_b, 0.114 * aura_r, 0.114 * aura_g, 0.114 * aura_b)
	portrait.Scale(canvas.width, canvas.height)
	// underlay after scaling, since scaling antialiases edges into half-transparent pixels and grid cells have to be plain #rrggbb
	portrait.Blend(aura_color, ICON_UNDERLAY)
	canvas.fill_grid_from_icon(portrait)
	canvas.used = TRUE
	canvas.update_appearance()
	SStgui.update_uis(canvas)
	return TRUE

/// A canvas that shows a soul read by Soul Painting.
/datum/component/soul_portrait
	/// What the portrait shows, fixed when it was painted.
	var/reading

/datum/component/soul_portrait/Initialize(reading)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	src.reading = reading

/datum/component/soul_portrait/RegisterWithParent()
	RegisterSignal(parent, COMSIG_ATOM_EXAMINE, PROC_REF(on_examine))

/datum/component/soul_portrait/UnregisterFromParent()
	UnregisterSignal(parent, COMSIG_ATOM_EXAMINE)

/datum/component/soul_portrait/proc/on_examine(datum/source, mob/user, list/examine_list)
	SIGNAL_HANDLER
	examine_list += span_cult("The paint seems to move. It shows the soul of [reading]")
