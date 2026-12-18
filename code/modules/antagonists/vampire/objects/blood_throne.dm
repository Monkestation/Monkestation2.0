/// Blood Throne - Allows Vampires to remotely speak with their vassals. - Code (Mostly) stolen from comfy chairs (armrests) and chairs (layers)
/obj/structure/vampire/bloodthrone
	name = "blood throne"
	desc = "Twisted shards of iron jut from the armrests. It would take a masochistic sort to sit on something this jagged."
	icon = 'icons/obj/antags/vampire/vamp_obj_64.dmi'
	icon_state = "throne"
	buckle_lying = 0
	anchored = FALSE
	density = TRUE
	can_buckle = TRUE
	ghost_desc = "This is a blood throne. Any vampire seated on it broadcasts their spoken words telepathically to all other vampires and their own vassals."
	vampire_desc = "This is a blood throne. Sit on it and speak aloud to broadcast your words telepathically to every vampire on the station and all of your vassals."
	vassal_desc = "This is a blood throne. Your master can sit here to speak telepathically to you and to other vampires."
	curator_desc = "A throne of twisted iron that overwhelms mortal minds when sat upon, though the undead endure it easily.\n\
		Seated here, vampires broadcast their voices telepathically across the station."

// Add rotating and armrest
/obj/structure/vampire/bloodthrone/Initialize(mapload)
	AddComponent(/datum/component/simple_rotation)
	return ..()

// Rotating
/obj/structure/vampire/bloodthrone/setDir(newdir)
	. = ..()
	for(var/mob/living/buckled in buckled_mobs)
		buckled.setDir(newdir)

	if(has_buckled_mobs() && dir == NORTH)
		layer = ABOVE_MOB_LAYER
	else
		layer = OBJ_LAYER

/obj/structure/vampire/bloodthrone/update_overlays()
	. = ..()
	if(has_buckled_mobs())
		var/mutable_appearance/armrest = mutable_appearance('icons/obj/antags/vampire/vamp_obj_64.dmi', "thronearm")
		armrest.layer = ABOVE_MOB_LAYER
		. += armrest

// Buckling
/obj/structure/vampire/bloodthrone/buckle_mob(mob/living/user, force = FALSE, check_loc = TRUE)
	if(!anchored)
		to_chat(user, span_warning("\The [src] must be secured in place first."))
		return
	set_density(FALSE)
	. = ..()
	set_density(TRUE)
	if(IS_VAMPIRE(user))
		user.visible_message(
			span_notice("[user] sits down on \the [src]."),
			span_boldnotice("You settle onto \the [src]."),
		)
		RegisterSignal(user, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	else
		unbuckle_mob(user)
		user.Paralyze(10 SECONDS)
		user.visible_message(
			span_warning("[user] is thrown back from \the [src], clutching [user.p_their()] head!"),
			span_cult("The weight of the blood throne slams into your mind!"),
		)

/obj/structure/vampire/bloodthrone/post_buckle_mob(mob/living/target)
	update_appearance(UPDATE_OVERLAYS)
	target.add_offsets(type, z_add = 2)

// Unbuckling
/obj/structure/vampire/bloodthrone/unbuckle_mob(mob/living/user, force = FALSE, can_fall = TRUE)
	if(IS_VAMPIRE(user))
		visible_message(span_notice("[user] rises from \the [src]."))
	UnregisterSignal(user, COMSIG_MOB_SAY)
	return ..()

/obj/structure/vampire/bloodthrone/post_unbuckle_mob(mob/living/target)
	target.remove_offsets(type)
	update_appearance(UPDATE_OVERLAYS)

// The speech itself
/obj/structure/vampire/bloodthrone/proc/handle_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER

	if(speech_args[SPEECH_FORCED])
		return

	var/mob/living/carbon/human/user = source
	var/datum/antagonist/vampire/vampire_datum = IS_VAMPIRE(user)
	if(!vampire_datum)
		CRASH("Non-vampire speaking on blood throne somehow!")

	var/icon_html = "<img class='icon' style='margin-right: -0.1em; transform: scale(1.85); image-rendering: pixelated; font-size: initial; vertical-align: middle;' src='\ref['icons/obj/antags/vampire/vampiric.dmi']?state=vampire'>"
	var/message = speech_args[SPEECH_MESSAGE]
	var/rendered = span_cultlarge("[icon_html] <b>[user.real_name]:</b> [message]")
	user.log_talk(message, LOG_SAY, tag = ROLE_VAMPIRE)

	for(var/datum/antagonist/vampire/receiver as anything in GLOB.all_vampires)
		if(!receiver.owner.current)
			continue
		var/mob/receiver_mob = receiver.owner.current
		to_chat(receiver_mob, rendered, type = MESSAGE_TYPE_RADIO, avoid_highlighting = receiver_mob == user)

	for(var/datum/antagonist/vassal/vassal as anything in vampire_datum.vassals)
		if(!vassal.owner.current)
			continue
		var/mob/receiver_mob = vassal.owner.current
		to_chat(receiver_mob, rendered, type = MESSAGE_TYPE_RADIO)

	for(var/mob/dead_mob in GLOB.dead_mob_list)
		var/link = FOLLOW_LINK(dead_mob, user)
		to_chat(dead_mob, "[link] [rendered]", type = MESSAGE_TYPE_RADIO)

	speech_args[SPEECH_MESSAGE] = ""
