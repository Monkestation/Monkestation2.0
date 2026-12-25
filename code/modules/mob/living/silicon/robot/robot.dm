/mob/living/silicon/robot/Initialize(mapload)
	spark_system = new /datum/effect_system/spark_spread()
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)

	ADD_TRAIT(src, TRAIT_CAN_STRIP, INNATE_TRAIT)
	AddComponent(/datum/component/tippable, \
		tip_time = 3 SECONDS, \
		untip_time = 2 SECONDS, \
		self_right_time = 60 SECONDS, \
		post_tipped_callback = CALLBACK(src, PROC_REF(after_tip_over)), \
		post_untipped_callback = CALLBACK(src, PROC_REF(after_righted)), \
		roleplay_friendly = TRUE, \
		roleplay_emotes = list(/datum/emote/silicon/buzz, /datum/emote/silicon/buzz2, /datum/emote/silicon/beep), \
		roleplay_callback = CALLBACK(src, PROC_REF(untip_roleplay)))

	set_wires(new /datum/wires/robot(src))
	AddElement(/datum/element/empprotection, EMP_PROTECT_WIRES)
	AddElement(/datum/element/ridable, /datum/component/riding/creature/cyborg)
	AddElement(/datum/element/footstep, footstep_type = FOOTSTEP_OBJ_SILICON)
	RegisterSignal(src, COMSIG_PROCESS_BORGCHARGER_OCCUPANT, PROC_REF(charge))
	RegisterSignal(src, COMSIG_LIGHT_EATER_ACT, PROC_REF(on_light_eater))
	RegisterSignal(src, SIGNAL_ADDTRAIT(TRAIT_GOT_DAMPENED), PROC_REF(on_dampen))

	inv1 = new /atom/movable/screen/robot/module1()
	inv2 = new /atom/movable/screen/robot/module2()
	inv3 = new /atom/movable/screen/robot/module3()

	previous_health = health

	if(cell)
		set_cell(cell)

	create_modularInterface()

	if(!laws)
		make_laws()
		for(var/law in laws.inherent)
			lawcheck += law
	if(lawupdate && !TryConnectToAI())
		lawupdate = FALSE

	if(!scrambledcodes && !builtInCamera)
		builtInCamera = new(src)
		builtInCamera.c_tag = real_name
		if(wires.is_cut(WIRE_CAMERA))
			builtInCamera.toggle_cam(null, displaymessage = FALSE)
	update_icons()
	. = ..()

	LoadComponent(/datum/component/bloodysoles/bot)

	//If this body is meant to be a borg controlled by the AI player
	if(shell)
		make_shell()
	else
		//MMI stuff. Held togheter by magic. ~Miauw
		if(!mmi?.brainmob)
			// monkestation edit start
			/* original
			mmi = new (src)
			mmi.brain = new /obj/item/organ/internal/brain(mmi)
			mmi.brain.organ_flags |= ORGAN_FROZEN
			mmi.brain.name = "[real_name]'s brain"
			mmi.name = "[initial(mmi.name)]: [real_name]"
			mmi.set_brainmob(new /mob/living/brain(mmi))
			mmi.brainmob.name = src.real_name
			mmi.brainmob.real_name = src.real_name
			mmi.brainmob.container = mmi
			mmi.update_appearance()
			*/
			mmi = make_mmi()
			// monkestation edit end
		setup_default_name()

	aicamera = new/obj/item/camera/siliconcam/robot_camera(src)
	toner = tonermax
	diag_hud_set_borgcell()
	logevent("System brought online.")

	log_silicon("New cyborg [key_name(src)] created with [connected_ai ? "master AI: [key_name(connected_ai)]" : "no master AI"]")
	log_current_laws()

	apply_model(model, FALSE)
	apply_skin(skin, FALSE, FALSE)

	var/static/list/alert_areas
	if(isnull(alert_areas))
		alert_areas = (GLOB.the_station_areas + typesof(/area/mine))
	if(is_station_level(z))
		alert_control = new(src, list(ALARM_ATMOS, ALARM_FIRE, ALARM_POWER, ALARM_CAMERA, ALARM_BURGLAR, ALARM_MOTION), SSmapping.levels_by_trait(ZTRAIT_STATION), alert_areas)
	else
		alert_control = new(src, list(ALARM_ATMOS, ALARM_FIRE, ALARM_POWER, ALARM_CAMERA, ALARM_BURGLAR, ALARM_MOTION), (SSmapping.levels_by_trait(ZTRAIT_STATION) + z), alert_areas)
	RegisterSignal(alert_control.listener, COMSIG_ALARM_LISTENER_TRIGGERED, PROC_REF(alarm_triggered))
	RegisterSignal(alert_control.listener, COMSIG_ALARM_LISTENER_CLEARED, PROC_REF(alarm_cleared))
	alert_control.listener.RegisterSignal(src, COMSIG_LIVING_DEATH, TYPE_PROC_REF(/datum/alarm_listener, prevent_alarm_changes))
	alert_control.listener.RegisterSignal(src, COMSIG_LIVING_REVIVE, TYPE_PROC_REF(/datum/alarm_listener, allow_alarm_changes))

	addtimer(CALLBACK(src, PROC_REF(prompt_ghosts_if_unborgable)), 2 SECONDS, TIMER_UNIQUE)

/mob/living/silicon/robot/set_suicide(suicide_state)
	. = ..()
	if(mmi)
		if(mmi.brain)
			mmi.brain.suicided = suicide_state
		if(suicide_state && mmi.brainmob)
			ADD_TRAIT(mmi.brainmob, TRAIT_SUICIDED, REF(src))

/**
 * Sets the tablet theme and icon
 *
 * These variables are based on if the borg is a syndicate type or is emagged. This gets used in model change code
 * and also borg emag code.
 */
/mob/living/silicon/robot/proc/set_modularInterface_theme()
	if(istype(model, /obj/item/robot_model/syndicate) || (emagged && !centcom))
		modularInterface.device_theme = PDA_THEME_SYNDICATE
		modularInterface.icon_state = "tablet-silicon-syndicate"
		modularInterface.icon_state_powered = null
		modularInterface.icon_state_unpowered = null
	else if(istype(model, /obj/item/robot_model/ninja))
		modularInterface.device_theme = PDA_THEME_SYNDICATE
		modularInterface.icon_state = "tablet-silicon-ninja"
		modularInterface.icon_state_powered = null
		modularInterface.icon_state_unpowered = null
	else
		modularInterface.device_theme = PDA_THEME_NTOS
		modularInterface.icon_state = "tablet-silicon"
		modularInterface.icon_state_powered = "tablet-silicon"
		modularInterface.icon_state_unpowered = "tablet-silicon"
	modularInterface.update_appearance()

//If there's an MMI in the robot, have it ejected when the mob goes away. --NEO
/mob/living/silicon/robot/Destroy()
	if(connected_ai)
		set_connected_ai(null)
	if(shell)
		GLOB.available_ai_shells -= src

	QDEL_NULL(modularInterface)
	QDEL_NULL(wires)
	QDEL_NULL(model)
	QDEL_NULL(inv1)
	QDEL_NULL(inv2)
	QDEL_NULL(inv3)
	QDEL_NULL(hands)
	QDEL_NULL(spark_system)
	QDEL_NULL(alert_control)
	QDEL_LIST(upgrades)
	QDEL_NULL(cell)
	QDEL_NULL(robot_suit)
	eye_lights = null
	return ..()

/mob/living/silicon/robot/Topic(href, href_list)
	. = ..()
	//Show alerts window if user clicked on "Show alerts" in chat
	if(href_list["showalerts"])
		alert_control.ui_interact(src)
	if(locked && href_list["unlock_self"])
		toggle_cover()

/mob/living/silicon/robot/proc/pick_model()
	if(has_model())
		return
	if(wires.is_cut(WIRE_RESET_MODEL))
		to_chat(src,span_userdanger("ERROR: Model installer reply timeout. Please check internal connections."))
		return
	if(lockcharge == TRUE)
		to_chat(src,span_userdanger("ERROR: Lockdown is engaged. Please disengage lockdown to pick module."))
		return
	prompt_full_transformation()

/// We have our name-making proc to call after we make our mmi, just set identifier here
/mob/living/silicon/robot/set_name()
	if(identifier == 0)
		identifier = rand(1, 999)

/// Used to setup the a basic and (somewhat) unique name for the robot.
/mob/living/silicon/robot/proc/setup_default_name()
	var/new_name
	if(GLOB.current_anonymous_theme) //only robotic renames will allow for anything other than the anonymous one
		new_name = GLOB.current_anonymous_theme.anonymous_ai_name(FALSE)
	else if(custom_name)
		new_name = custom_name
	else
		new_name = get_standard_name()
	if(new_name != real_name)
		fully_replace_character_name(real_name, new_name)


/// Updates the borg name taking the client preferences into account.
/mob/living/silicon/robot/proc/updatename(client/pref_source)
	if(shell)
		return
	if(!pref_source)
		pref_source = client
	var/changed_name = ""
	if(GLOB.current_anonymous_theme) //only robotic renames will allow for anything other than the anonymous one
		changed_name = GLOB.current_anonymous_theme.anonymous_ai_name(FALSE)
	else if(custom_name)
		changed_name = custom_name
	else if(pref_source && pref_source.prefs.read_preference(/datum/preference/name/cyborg) != DEFAULT_CYBORG_NAME)
		apply_pref_name(/datum/preference/name/cyborg, pref_source)
		return //built in camera handled in proc
	else
		changed_name = get_standard_name()

	fully_replace_character_name(real_name, changed_name)


/mob/living/silicon/robot/proc/get_standard_name()
	return "[(designation ? "[designation] " : "")][(mmi ? mmi.braintype : "Cyborg")]-[identifier]"

/mob/living/silicon/robot/proc/ionpulse()
	if(!ionpulse_on)
		return

	if(!cell.use(0.01 * STANDARD_CELL_CHARGE))
		toggle_ionpulse()
		return
	return TRUE

/mob/living/silicon/robot/proc/toggle_ionpulse()
	if(!ionpulse)
		to_chat(src, span_notice("No thrusters are installed!"))
		return

	if(!ion_trail)
		ion_trail = new
		ion_trail.set_up(src)

	ionpulse_on = !ionpulse_on
	to_chat(src, span_notice("You [ionpulse_on ? null :"de"]activate your ion thrusters."))
	if(ionpulse_on)
		ion_trail.start()
	else
		ion_trail.stop()

/mob/living/silicon/robot/get_status_tab_items()
	. = ..()
	if(cell)
		. += "Charge Left: [display_energy(cell.charge)]/[display_energy(cell.maxcharge)]"
	else
		. += "No Cell Inserted!"

	if(connected_ai)
		. += "Master AI: [connected_ai.name]"

/mob/living/silicon/robot/proc/alarm_triggered(datum/source, alarm_type, area/source_area)
	SIGNAL_HANDLER
	queueAlarm("--- [alarm_type] alarm detected in [source_area.name]!", alarm_type)

/mob/living/silicon/robot/proc/alarm_cleared(datum/source, alarm_type, area/source_area)
	SIGNAL_HANDLER
	queueAlarm("--- [alarm_type] alarm in [source_area.name] has been cleared.", alarm_type, FALSE)

/mob/living/silicon/robot/can_interact_with(atom/A)
	if (A == modularInterface)
		return TRUE //bypass for borg tablets
	if (low_power_mode)
		return FALSE
	return ..()

/// Called when a cyborg is tipped over.
/mob/living/silicon/robot/proc/after_tip_over(mob/user)
	if(worn_hat && !HAS_TRAIT(worn_hat, TRAIT_NODROP))
		place_on_head(null)
	unbuckle_all_mobs()

/// For any special cases for robots after being righted.
/mob/living/silicon/robot/proc/after_righted(mob/user)
	return

/// Toggles the cyborg's cover lock. User is provided only if it's someone else doing it (not the cyborg itself).
/mob/living/silicon/robot/proc/toggle_cover(mob/user)
	locked = !locked
	to_chat(user, span_notice("You [ locked ? "lock" : "unlock"] [src]'s cover."))
	update_icons()
	if(emagged)
		to_chat(user, span_notice("The cover interface glitches out for a split second."))
		logevent("ChÃ¥vÃis cover lock has been [locked ? "engaged" : "released"]") //ChÃ¥vÃis: see above line
	else
		logevent("Chassis cover lock has been [locked ? "engaged" : "released"]")

/mob/living/silicon/robot/on_changed_z_level(turf/old_turf, turf/new_turf, same_z_layer, notify_contents)
	if(same_z_layer)
		return ..()
	if(eye_lights)
		cut_overlay(eye_lights)
		SET_PLANE_EXPLICIT(eye_lights, PLANE_TO_TRUE(eye_lights.plane), src)
		add_overlay(eye_lights)
	return ..()

/mob/living/silicon/robot/setDir(newdir)
	var/old_dir = dir
	. = ..()
	if(. == old_dir)
		return
	update_icons()

/mob/living/silicon/robot/proc/self_destruct(mob/user)
	var/turf/groundzero = get_turf(src)
	message_admins(span_notice("[ADMIN_LOOKUPFLW(user)] detonated [key_name_admin(src, client)] at [ADMIN_VERBOSEJMP(groundzero)]!"))
	user.log_message("detonated [key_name(src)]!", LOG_ATTACK)
	log_message("was detonated by [key_name(user)]!", LOG_ATTACK, log_globally = FALSE)

	log_combat(user, src, "detonated cyborg")
	log_silicon("CYBORG: [key_name(src)] has been detonated by [key_name(user)].")
	if(connected_ai)
		to_chat(connected_ai, "<br><br>[span_alert("ALERT - Cyborg detonation detected: [name]")]<br>")

	if(emagged)
		QDEL_NULL(mmi)
		explosion(src, devastation_range = 1, heavy_impact_range = 2, light_impact_range = 4, flame_range = 2)
	else
		explosion(src, devastation_range = -1, light_impact_range = 2)
	investigate_log("has self-destructed.", INVESTIGATE_DEATHS)
	gib()

/mob/living/silicon/robot/proc/UnlinkSelf()
	set_connected_ai(null)
	lawupdate = FALSE
	set_lockcharge(FALSE)
	scrambledcodes = TRUE
	log_silicon("CYBORG: [key_name(src)] has been unlinked from an AI.")
	//Disconnect it's camera so it's not so easily tracked.
	if(!QDELETED(builtInCamera))
		QDEL_NULL(builtInCamera)
		// I'm trying to get the Cyborg to not be listed in the camera list
		// Instead of being listed as "deactivated". The downside is that I'm going
		// to have to check if every camera is null or not before doing anything, to prevent runtime errors.
		// I could change the network to null but I don't know what would happen, and it seems too hacky for me.

/mob/living/silicon/robot/execute_mode()
	if(incapacitated())
		return
	var/obj/item/W = get_active_held_item()
	if(W)
		W.attack_self(src)


/mob/living/silicon/robot/proc/SetLockdown(state = TRUE)
	// They stay locked down if their wire is cut.
	if(wires?.is_cut(WIRE_LOCKDOWN))
		state = TRUE
	if(state)
		throw_alert(ALERT_HACKED, /atom/movable/screen/alert/locked)
	else
		clear_alert(ALERT_HACKED)
	set_lockcharge(state)

/mob/living/silicon/robot/proc/motivate()
	// :3
	if(!wires?.is_cut(WIRE_MOTIVATIONAL))
		INVOKE_ASYNC(src, TYPE_PROC_REF(/mob, emote), "scream")
		playsound(src, "goon/sounds/sparks/electric_shock_short.ogg", 50, 1)
		emp_act(EMP_HEAVY)
		logevent("System motivational shock applied!")

///Reports the event of the change in value of the lockcharge variable.
/mob/living/silicon/robot/proc/set_lockcharge(new_lockcharge)
	if(new_lockcharge == lockcharge)
		return
	. = lockcharge
	lockcharge = new_lockcharge
	if(lockcharge)
		if(!.)
			ADD_TRAIT(src, TRAIT_IMMOBILIZED, LOCKED_BORG_TRAIT)
	else if(.)
		REMOVE_TRAIT(src, TRAIT_IMMOBILIZED, LOCKED_BORG_TRAIT)
	logevent("System lockdown [lockcharge?"triggered":"released"].")


/mob/living/silicon/robot/proc/SetEmagged(new_state)
	emagged = new_state
	model.rebuild_usable_modules()
	update_icons()
	if(emagged)
		throw_alert(ALERT_HACKED, /atom/movable/screen/alert/hacked)
	else
		clear_alert(ALERT_HACKED)
	set_modularInterface_theme()

/// Special handling for getting hit with a light eater
/mob/living/silicon/robot/proc/on_light_eater(mob/living/silicon/robot/source, datum/light_eater)
	SIGNAL_HANDLER
	if(lamp_enabled)
		smash_headlamp()
	return COMPONENT_BLOCK_LIGHT_EATER

/// special handling for getting shot with a light disruptor/saboteur e.g. the fisher
/mob/living/silicon/robot/on_saboteur(datum/source, disrupt_duration)
	. = ..()
	if(lamp_enabled)
		toggle_headlamp(TRUE)
		balloon_alert(src, "headlamp off!")
	COOLDOWN_START(src, disabled_time, disrupt_duration)
	return TRUE

/**
 * Handles headlamp smashing
 *
 * When called (such as by the shadowperson lighteater's attack), this proc will break the borg's headlamp
 * and then call toggle_headlamp to disable the light. It also plays a sound effect of glass breaking, and
 * tells the borg what happened to its chat. Broken lights can be repaired by using a flashlight on the borg.
 */
/mob/living/silicon/robot/proc/smash_headlamp()
	if(!lamp_functional)
		return
	lamp_functional = FALSE
	playsound(src, 'sound/effects/footstep/glass_step.ogg', 50)
	toggle_headlamp(TRUE)
	to_chat(src, span_danger("Your headlamp is broken! You'll need a human to help replace it."))

/**
 * Handles headlamp toggling, disabling, and color setting.
 *
 * The initial if statment is a bit long, but the gist of it is that should the lamp be on AND the update_color
 * arg be true, we should simply change the color of the lamp but not disable it. Otherwise, should the turn_off
 * arg be true, the lamp already be enabled, any of the normal reasons the lamp would turn off happen, or the
 * update_color arg be passed with the lamp not on, we should set the lamp off. The update_color arg is only
 * ever true when this proc is called from the borg tablet, when the color selection feature is used.
 *
 * Arguments:
 * * arg1 - turn_off, if enabled will force the lamp into an off state (rather than toggling it if possible)
 * * arg2 - update_color, if enabled, will adjust the behavior of the proc to change the color of the light if it is already on.
 */
/mob/living/silicon/robot/proc/toggle_headlamp(turn_off = FALSE, update_color = FALSE)
	//if both lamp is enabled AND the update_color flag is on, keep the lamp on. Otherwise, if anything listed is true, disable the lamp.
	if(!COOLDOWN_FINISHED(src, disabled_time))
		balloon_alert(src, "disrupted!")
		return FALSE
	if(!(update_color && lamp_enabled) && (turn_off || lamp_enabled || update_color || !lamp_functional || stat || low_power_mode))
		set_light_on(lamp_functional && stat != DEAD && lamp_doom) //If the lamp isn't broken and borg isn't dead, doomsday borgs cannot disable their light fully.
		set_light_color(COLOR_RED) //This should only matter for doomsday borgs, as any other time the lamp will be off and the color not seen
		set_light_range(1) //Again, like above, this only takes effect when the light is forced on by doomsday mode.
		lamp_enabled = FALSE
		lampButton?.update_appearance()
		update_icons()
		return
	set_light_range(max(MINIMUM_USEFUL_LIGHT_RANGE, lamp_intensity))
	set_light_color(lamp_doom ? COLOR_RED : lamp_color) //Red for doomsday killborgs, borg's choice otherwise
	set_light_on(TRUE)
	lamp_enabled = TRUE
	lampButton?.update_appearance()
	update_icons()

/mob/living/silicon/robot/proc/cyborg_deconstruct()
	SEND_SIGNAL(src, COMSIG_BORG_SAFE_DECONSTRUCT)
	if(shell)
		undeploy()
	var/turf/drop_to = drop_location()
	if (robot_suit)
		robot_suit.drop_all_parts(drop_to)

	else
		new /obj/item/robot_suit(drop_to)
		new /obj/item/bodypart/leg/left/robot(drop_to)
		new /obj/item/bodypart/leg/right/robot(drop_to)
		new /obj/item/stack/cable_coil(drop_to, 1)
		new /obj/item/bodypart/chest/robot(drop_to)
		new /obj/item/bodypart/arm/left/robot(drop_to)
		new /obj/item/bodypart/arm/right/robot(drop_to)
		new /obj/item/bodypart/head/robot(drop_to)
		for(var/i in 1 to 2)
			var/obj/item/assembly/flash/handheld/borgeye = new(drop_to)
			borgeye.burn_out()

	cell?.forceMove(drop_to) // Cell can be null, if removed beforehand
	radio?.keyslot?.forceMove(drop_to)
	radio?.keyslot = null

	dump_into_mmi(drop_to)

	// Remove upgrades.
	for(var/obj/item/borg/upgrade/I in upgrades)
		I.forceMove(get_turf(src))

	qdel(src)


/// Dumps the current occupant of the cyborg into an MMI at the passed location
/// Returns the borg's MMI on success
/mob/living/silicon/robot/proc/dump_into_mmi(atom/at_location = drop_location())
	if(isnull(mmi))
		return

	var/obj/item/mmi/removing = mmi
	mmi.forceMove(at_location) // Nulls it out via exited

	if(isnull(mind)) // no one to transfer, just leave the MMI.
		return mmi

	if(removing.brainmob)
		if(removing.brainmob.stat == DEAD)
			removing.brainmob.set_stat(CONSCIOUS)
		mind.transfer_to(removing.brainmob)
		removing.update_appearance()
		removing.try_brainwash()
	else
		to_chat(src, span_boldannounce("Oops! Something went very wrong, your MMI was unable to receive your mind. \
			You have been ghosted. Please make a bug report so we can fix this bug."))
		ghostize()
		stack_trace("Borg MMI lacked a brainmob")

	return mmi

/mob/living/silicon/robot/proc/notify_ai(notifytype, oldname, newname)
	if(!connected_ai)
		return
	switch(notifytype)
		if(AI_NOTIFICATION_NEW_BORG) //New Cyborg
			to_chat(connected_ai, "<br><br>[span_notice("NOTICE - New cyborg connection detected: <a href='byond://?src=[REF(connected_ai)];track=[html_encode(name)]'>[name]</a>")]<br>")
		if(AI_NOTIFICATION_NEW_MODEL) //New Model
			to_chat(connected_ai, "<br><br>[span_notice("NOTICE - Cyborg model change detected: [name] has loaded the [designation] model.")]<br>")
		if(AI_NOTIFICATION_CYBORG_RENAMED) //New Name
			to_chat(connected_ai, "<br><br>[span_notice("NOTICE - Cyborg reclassification detected: [oldname] is now designated as [newname].")]<br>")
		if(AI_NOTIFICATION_AI_SHELL) //New Shell
			to_chat(connected_ai, "<br><br>[span_notice("NOTICE - New cyborg shell detected: <a href='byond://?src=[REF(connected_ai)];track=[html_encode(name)]'>[name]</a>")]<br>")
		if(AI_NOTIFICATION_CYBORG_DISCONNECTED) //Tampering with the wires
			to_chat(connected_ai, "<br><br>[span_notice("NOTICE - Remote telemetry lost with [name].")]<br>")
		if(AI_NOTIFICATION_CYBORG_DEATH)
			to_chat(connected_ai, "<br><br>[span_notice("NOTICE - Cyborg unit failure detected: <a href='byond://?src=[REF(connected_ai)];track=[html_encode(name)]'>[name]</a>")]<br>")

/mob/living/silicon/robot/can_perform_action(atom/movable/target, action_bitflags)
	if(lockcharge || low_power_mode)
		to_chat(src, span_warning("You can't do that right now!"))
		return FALSE
	return ..()

/mob/living/silicon/robot/updatehealth()
	..()
	if(!model.breakable_modules)
		return

	/// the current percent health of the robot (-1 to 1)
	var/percent_hp = health/maxHealth
	if(health <= previous_health) //if change in health is negative (we're losing hp)
		if(percent_hp <= 0.5)
			break_cyborg_slot(3)

		if(percent_hp <= 0)
			break_cyborg_slot(2)

		if(percent_hp <= -0.5)
			break_cyborg_slot(1)

	else //if change in health is positive (we're gaining hp)
		if(percent_hp >= 0.5)
			repair_cyborg_slot(3)

		if(percent_hp >= 0)
			repair_cyborg_slot(2)

		if(percent_hp >= -0.5)
			repair_cyborg_slot(1)

	previous_health = health

/mob/living/silicon/robot/update_sight()
	if(!client)
		return
	if(stat == DEAD)
		if(SSmapping.level_trait(z, ZTRAIT_NOXRAY))
			set_sight(null)
		else if(is_secret_level(z))
			set_sight(initial(sight))
		else
			set_sight(SEE_TURFS|SEE_MOBS|SEE_OBJS)
		set_invis_see(SEE_INVISIBLE_OBSERVER)
		return

	set_invis_see(initial(see_invisible))
	var/new_sight = initial(sight)
	lighting_cutoff = LIGHTING_CUTOFF_VISIBLE
	lighting_color_cutoffs = list(lighting_cutoff_red, lighting_cutoff_green, lighting_cutoff_blue)

	if(client.eye != src)
		var/atom/A = client.eye
		if(A.update_remote_sight(src)) //returns 1 if we override all other sight updates.
			return

	if(sight_mode & (BORGMESON|BORGNVMESON))
		new_sight |= SEE_TURFS
		if(sight_mode & BORGNVMESON)
			lighting_color_cutoffs = blend_cutoff_colors(lighting_color_cutoffs, list(10, 30, 10))
		else
			lighting_color_cutoffs = blend_cutoff_colors(lighting_color_cutoffs, list(5, 15, 5))

	if(sight_mode & BORGMATERIAL)
		new_sight |= SEE_OBJS
		lighting_color_cutoffs = blend_cutoff_colors(lighting_color_cutoffs, list(20, 25, 40))

	if(sight_mode & BORGXRAY)
		new_sight |= SEE_TURFS|SEE_MOBS|SEE_OBJS
		set_invis_see(SEE_INVISIBLE_LIVING)

	if(sight_mode & BORGTHERM)
		new_sight |= SEE_MOBS
		lighting_color_cutoffs = blend_cutoff_colors(lighting_color_cutoffs, list(25, 8, 5))
		set_invis_see(min(see_invisible, SEE_INVISIBLE_LIVING))

	if(see_override)
		set_invis_see(see_override)

	if(SSmapping.level_trait(z, ZTRAIT_NOXRAY))
		new_sight = null

	set_sight(new_sight)
	return ..()

/mob/living/silicon/robot/update_stat()
	if(HAS_TRAIT(src, TRAIT_GODMODE))
		return
	if(stat != DEAD)
		if(health <= -maxHealth) //die only once
			death()
			toggle_headlamp(1)
		else
			if(HAS_TRAIT(src, TRAIT_KNOCKEDOUT) || IsStun() || IsKnockdown() || IsParalyzed())
				set_stat(UNCONSCIOUS)
			else
				set_stat(CONSCIOUS)
	diag_hud_set_status()
	diag_hud_set_health()
	diag_hud_set_aishell()
	update_health_hud()
	update_icons() //Updates eye_light overlay

/mob/living/silicon/robot/revive(full_heal_flags = NONE, excess_healing = 0, force_grab_ghost = FALSE, revival_policy = POLICY_REVIVAL)
	. = ..()
	if(!.)
		return

	if(!QDELETED(builtInCamera) && !wires.is_cut(WIRE_CAMERA))
		builtInCamera.toggle_cam(src, 0)
	if(full_heal_flags & HEAL_ADMIN)
		locked = TRUE
	notify_ai(AI_NOTIFICATION_NEW_BORG)
	toggle_headlamp(FALSE, TRUE) //This will reenable borg headlamps if doomsday is currently going on still.
	return TRUE

/mob/living/silicon/robot/fully_replace_character_name(oldname, newname)
	. = ..()
	if(!.)
		return
	notify_ai(AI_NOTIFICATION_CYBORG_RENAMED, oldname, newname)
	if(!QDELETED(builtInCamera))
		builtInCamera.c_tag = real_name
		modularInterface.imprint_id(name = real_name)
	custom_name = newname

/mob/living/silicon/robot/proc/has_model()
	if(!model || model.type == /obj/item/robot_model)
		return FALSE
	return TRUE

/// Places a hat on the cyborg.
/mob/living/silicon/robot/proc/place_on_head(obj/item/new_hat)
	if(worn_hat)
		var/obj/item/removed_hat = worn_hat
		removed_hat.forceMove(drop_location())
		if(HAS_TRAIT(removed_hat, TRAIT_NODROP))
			qdel(removed_hat)
		worn_hat = null
	if(new_hat)
		worn_hat = new_hat
		new_hat.forceMove(src)
	update_icons()

/// Pins a badge to the cyborg.
/mob/living/silicon/robot/proc/pin_badge(obj/item/clothing/accessory/badge/new_badge)
	if(worn_badge)
		var/obj/item/clothing/accessory/badge/removed_badget = worn_badge
		removed_badget.forceMove(drop_location())
		if(HAS_TRAIT(removed_badget, TRAIT_NODROP))
			qdel(removed_badget)
		worn_badge = null
	if(new_badge)
		worn_badge = new_badge
		worn_badge.forceMove(src)
	update_icons()

/**
	*Checking Exited() to detect if a hat gets up and walks off.
	*Drones and pAIs might do this, after all.
*/
/mob/living/silicon/robot/Exited(atom/movable/gone, direction)
	. = ..()
	if(worn_hat == gone)
		worn_hat = null
		if(!QDELETED(src))
			update_icons()

	if(worn_badge == gone)
		worn_badge = null
		if(!QDELETED(src))
			update_icons()

	if(gone == cell)
		set_cell(null)

	if(gone == mmi)
		mmi = null

///Use this to add upgrades to robots. It'll register signals for when the upgrade is moved or deleted, if not single use.
/mob/living/silicon/robot/proc/add_to_upgrades(obj/item/borg/upgrade/new_upgrade, user)
	if(new_upgrade in upgrades)
		return FALSE
	if(ismob(user))
		var/mob/mob_user = user
		if(!mob_user.temporarilyRemoveItemFromInventory(new_upgrade)) // Calling the upgrade's dropped() proc /before/ we add action buttons.
			return FALSE
	if(!new_upgrade.action(src, user))
		to_chat(user, span_danger("Upgrade error."))
		new_upgrade.forceMove(loc) //gets lost otherwise
		return FALSE
	to_chat(user, span_notice("You apply the upgrade to [src]."))
	to_chat(src, "----------------\nNew hardware detected...Identified as \"<b>[new_upgrade]</b>\"...Setup complete.\n----------------")
	if(new_upgrade.one_use)
		logevent("Firmware [new_upgrade] run successfully.")
		qdel(new_upgrade)
		return FALSE
	upgrades += new_upgrade
	new_upgrade.forceMove(src)
	RegisterSignal(new_upgrade, COMSIG_MOVABLE_MOVED, PROC_REF(remove_from_upgrades))
	RegisterSignal(new_upgrade, COMSIG_QDELETING, PROC_REF(on_upgrade_deleted))
	logevent("Hardware [new_upgrade] installed successfully.")
	return TRUE

///Called when an upgrade is moved outside the robot. So don't call this directly, use forceMove etc.
/mob/living/silicon/robot/proc/remove_from_upgrades(obj/item/borg/upgrade/old_upgrade)
	SIGNAL_HANDLER
	if(loc == src)
		return
	old_upgrade.deactivate(src)
	upgrades -= old_upgrade
	UnregisterSignal(old_upgrade, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))

///Called when an applied upgrade is deleted.
/mob/living/silicon/robot/proc/on_upgrade_deleted(obj/item/borg/upgrade/old_upgrade)
	SIGNAL_HANDLER
	if(!QDELETED(src))
		old_upgrade.deactivate(src)
	upgrades -= old_upgrade
	UnregisterSignal(old_upgrade, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))

/**
 * make_shell: Makes an AI shell out of a cyborg unit
 *
 * Arguments:
 * * board - B.O.R.I.S. module board used for transforming the cyborg into AI shell
 */
/mob/living/silicon/robot/proc/make_shell(obj/item/borg/upgrade/ai/board)
	if(!board)
		upgrades |= new /obj/item/borg/upgrade/ai(src)
	shell = TRUE
	braintype = "AI Shell"
	name = "Empty AI Shell-[identifier]"
	real_name = name
	GLOB.available_ai_shells |= src
	if(!QDELETED(builtInCamera))
		builtInCamera.c_tag = real_name //update the camera name too
	diag_hud_set_aishell()

/**
 * revert_shell: Reverts AI shell back into a normal cyborg unit
 */
/mob/living/silicon/robot/proc/revert_shell()
	if(!shell)
		return
	undeploy()
	for(var/obj/item/borg/upgrade/ai/boris in src)
	//A player forced reset of a borg would drop the module before this is called, so this is for catching edge cases
		qdel(boris)
	shell = FALSE
	GLOB.available_ai_shells -= src
	name = "Unformatted Cyborg-[identifier]"
	real_name = name
	if(!QDELETED(builtInCamera))
		builtInCamera.c_tag = real_name
	diag_hud_set_aishell()

/**
 * deploy_init: Deploys AI unit into AI shell
 *
 * Arguments:
 * * AI - AI unit that initiated the deployment into the AI shell
 */
/mob/living/silicon/robot/proc/deploy_init(mob/living/silicon/ai/AI)
	real_name = "[AI.real_name] [designation] Shell-[identifier]"
	name = real_name
	if(!QDELETED(builtInCamera))
		builtInCamera.c_tag = real_name //update the camera name too
	mainframe = AI
	deployed = TRUE
	set_connected_ai(mainframe)
	mainframe.connected_robots |= src
	lawupdate = TRUE
	lawsync()
	if(sensors_on)
		add_sensors()
	if(radio && AI.radio) //AI keeps all channels, including Syndie if it is a Traitor
		if(AI.radio.syndie)
			radio.make_syndie()
		radio.subspace_transmission = TRUE
		radio.channels = AI.radio.channels
		for(var/chan in radio.channels)
			radio.secure_radio_connections[chan] = add_radio(radio, GLOB.radiochannels[chan])

	diag_hud_set_aishell()
	undeployment_action.Grant(src)

/datum/action/innate/undeployment
	name = "Disconnect from shell"
	desc = "Stop controlling your shell and resume normal core operations."
	button_icon = 'icons/mob/actions/actions_AI.dmi'
	button_icon_state = "ai_core"

/datum/action/innate/undeployment/Trigger(trigger_flags)
	if(!..())
		return FALSE
	var/mob/living/silicon/robot/shell_to_disconnect = owner

	shell_to_disconnect.undeploy()
	return TRUE


/mob/living/silicon/robot/proc/undeploy()
	if(!deployed || !mind || !mainframe)
		return
	remove_sensors()
	mainframe.UnregisterSignal(src, COMSIG_LIVING_DEATH)
	mainframe.redeploy_action.Grant(mainframe)
	mainframe.redeploy_action.last_used_shell = src
	mind.transfer_to(mainframe)
	deployed = FALSE
	mainframe.deployed_shell = null
	undeployment_action.Remove(src)
	if(radio) //Return radio to normal
		radio.recalculateChannels()
	if(!QDELETED(builtInCamera))
		builtInCamera.c_tag = real_name //update the camera name too
	diag_hud_set_aishell()
	mainframe.diag_hud_set_deployed()
	if(mainframe.laws)
		mainframe.laws.show_laws(mainframe) //Always remind the AI when switching
	if(mainframe.eyeobj)
		mainframe.eyeobj.setLoc(loc)
	if(mainframe.view_range_boost > 0)
		mainframe.client?.view_size.setTo(mainframe.view_range_boost) // Update the viewrange if its greater than 0
	mainframe = null

/mob/living/silicon/robot/attack_ai(mob/user)
	if(shell && (!connected_ai || connected_ai == user))
		var/mob/living/silicon/ai/AI = user
		AI.select_shell(src)

/mob/living/silicon/robot/mouse_buckle_handling(mob/living/M, mob/living/user)
	//Don't try buckling on INTENT_HARM so that silicons can search people's inventories without loading them
	if(can_buckle && isliving(user) && isliving(M) && !(M in buckled_mobs) && ((user != src) || (!(istate & ISTATE_HARM))))
		return user_buckle_mob(M, user, check_loc = FALSE)

/mob/living/silicon/robot/is_buckle_possible(mob/living/target, force, check_loc)
	if(stat || incapacitated())
		return FALSE
	if(!HAS_TRAIT(target, TRAIT_CAN_MOUNT_CYBORGS))
		target.visible_message(span_warning("[target] really can't seem to mount [src]..."))
		return FALSE
	if(!can_be_ridden)
		target.visible_message(span_boldwarning("Unfortunately, [target] just can't seem to hold onto [src]!"))
		return FALSE

	return ..()

/mob/living/silicon/robot/buckle_mob(mob/living/M, force, check_loc, buckle_mob_flags)
	buckle_mob_flags = RIDER_NEEDS_ARM // just in case
	return ..()

/mob/living/silicon/robot/post_buckle_mob(mob/living/victim_to_boot)
	if(HAS_TRAIT(src, TRAIT_GOT_DAMPENED))
		eject_riders()

/mob/living/silicon/robot/can_resist()
	if(lockcharge)
		balloon_alert(src, "locked down!")
		return FALSE
	return ..()

/mob/living/silicon/robot/execute_resist()
	. = ..()
	if(!has_buckled_mobs())
		return
	for(var/mob/unbuckle_me_now as anything in buckled_mobs)
		unbuckle_mob(unbuckle_me_now, FALSE)


/mob/living/silicon/robot/proc/TryConnectToAI()
	set_connected_ai(select_active_ai_with_fewest_borgs(z))
	if(connected_ai)
		lawsync()
		lawupdate = TRUE
		return TRUE
	picturesync()
	return FALSE

/mob/living/silicon/robot/proc/picturesync()
	if(connected_ai?.aicamera && aicamera)
		for(var/i in aicamera.stored)
			connected_ai.aicamera.stored[i] = TRUE
		for(var/i in connected_ai.aicamera.stored)
			aicamera.stored[i] = TRUE

/mob/living/silicon/robot/proc/set_connected_ai(new_ai)
	if((connected_ai == new_ai) || centcom)
		return
	. = connected_ai
	connected_ai = new_ai
	if(.)
		var/mob/living/silicon/ai/old_ai = .
		old_ai.connected_robots -= src
	lamp_doom = FALSE
	if(connected_ai)
		connected_ai.connected_robots |= src
		lamp_doom = connected_ai.doomsday_device ? TRUE : FALSE
	toggle_headlamp(FALSE, TRUE)

/mob/living/silicon/robot/get_exp_list(minutes)
	. = ..()

	var/datum/job/cyborg/cyborg_job_ref = SSjob.GetJobType(/datum/job/cyborg)

	.[cyborg_job_ref.title] = minutes

/mob/living/silicon/robot/proc/untip_roleplay()
	to_chat(src, span_notice("Your frustration has empowered you! You can now right yourself faster!"))

/mob/living/silicon/robot/get_fire_overlay(stacks, on_fire)
	var/fire_icon = "generic_fire"

	if(!GLOB.fire_appearances[fire_icon])
		var/mutable_appearance/new_fire_overlay = mutable_appearance(
			'icons/mob/effects/onfire.dmi',
			fire_icon,
			-HIGHEST_LAYER,
			appearance_flags = RESET_COLOR,
		)
		GLOB.fire_appearances[fire_icon] = new_fire_overlay

	return GLOB.fire_appearances[fire_icon]

/mob/living/silicon/robot/proc/on_dampen()
	SIGNAL_HANDLER
	eject_riders()

/mob/living/silicon/robot/proc/eject_riders()
	if(!length(buckled_mobs))
		return
	for(var/mob/living/buckled_mob as anything in buckled_mobs)
		buckled_mob.visible_message(span_warning("[buckled_mob] is knocked off of [src] by the charge in [src]'s chassis induced by the hyperkinetic dampener field!"))
		unbuckle_mob(buckled_mob) // In case the paralyze doesn't automatically unbuckle them.
		buckled_mob.Paralyze(1 SECONDS)
	do_sparks(5, 0, src)

//
// Power
//

/mob/living/silicon/robot/get_cell()
	return cell

/// Replaces the cyborg's current cell with a new cell. Will not automatically move the new cell.
/mob/living/silicon/robot/proc/set_cell(obj/item/stock_parts/power_store/cell/new_cell)
	if(cell)
		UnregisterSignal(cell, list(COMSIG_QDELETING, COMSIG_CELL_POWER_USED, COMSIG_CELL_POWER_GIVEN, COMSIG_CELL_POWER_CHANGED))
		cell = null
	if(!new_cell)
		if(!low_power_mode && !cell)
			set_low_power_mode(TRUE)
			return
		update_icons()
		return
	cell = ispath(new_cell) ? new new_cell(src) : new_cell
	RegisterSignal(cell, COMSIG_QDELETING, PROC_REF(on_cell_deleted))
	RegisterSignal(cell, COMSIG_CELL_POWER_USED, PROC_REF(on_cell_power_used))
	RegisterSignal(cell, COMSIG_CELL_POWER_GIVEN, PROC_REF(on_cell_power_given))
	RegisterSignal(cell, COMSIG_CELL_POWER_CHANGED, PROC_REF(on_cell_power_changed))
	if(low_power_mode && cell.charge())
		set_low_power_mode(FALSE)
		return
	if(!low_power_mode && !cell.charge())
		set_low_power_mode(TRUE)
		return
	update_icons()

/// Charges the cyborg with power. Repairs are optional.
/mob/living/silicon/robot/proc/charge(datum/source, amount, repairs)
	SIGNAL_HANDLER
	cell?.give(amount)
	if(repairs)
		heal_bodypart_damage(repairs, repairs)

/// Uses a certain amount of power from the cyborg.
/mob/living/silicon/robot/proc/draw_power(power_to_draw)
	cell?.use(power_to_draw)

/// Occurs when our current cell gets deleted.
/mob/living/silicon/robot/proc/on_cell_deleted(datum/source)
	SIGNAL_HANDLER
	cell = null
	if(!low_power_mode)
		set_low_power_mode(TRUE)

/// Occurs when our current cell's power is used.
/mob/living/silicon/robot/proc/on_cell_power_used(datum/source, power_used)
	SIGNAL_HANDLER
	if(QDELETED(cell) || !power_used)
		return
	if(!low_power_mode && !cell.charge())
		set_low_power_mode(TRUE)
		return
	diag_hud_set_borgcell()

/// Occurs when our current cell's power is recharged.
/mob/living/silicon/robot/proc/on_cell_power_given(datum/source, power_gained)
	SIGNAL_HANDLER
	if(QDELETED(cell) || !power_gained)
		return
	if(low_power_mode && cell.charge())
		set_low_power_mode(FALSE)
		return
	diag_hud_set_borgcell()

/// Occurs when our current cell's power is directly set to a value.
/mob/living/silicon/robot/proc/on_cell_power_changed(datum/source, power_difference)
	SIGNAL_HANDLER
	if(power_difference >= 0)
		on_cell_power_given(source, power_difference)
		return
	on_cell_power_used(source, -power_difference)

/// Sets the cyborg's low power mode status.
/mob/living/silicon/robot/proc/set_low_power_mode(new_mode)
	if(low_power_mode == new_mode)
		return
	low_power_mode = new_mode
	if(low_power_mode)
		drop_all_held_items()
		toggle_headlamp(TRUE)
	update_icons()
	diag_hud_set_borgcell()

//
// Models & Skins
//

/// Resets the model to default.
/mob/living/silicon/robot/proc/reset_model()
	SEND_SIGNAL(src, COMSIG_BORG_SAFE_DECONSTRUCT)
	logevent("Chassis model has been reset.")
	log_silicon("CYBORG: [key_name(src)] has reset their cyborg model.")
	apply_model(/obj/item/robot_model, FALSE)
	apply_skin(model.default_skin)
	var/obj/item/borg/upgrade/ai/boris_upgrade = locate() in upgrades
	if(boris_upgrade)
		boris_upgrade.forceMove(get_turf(src))
	revert_shell()
	return TRUE

/// Prompts the cyborg with what model/skin that they want and applies the changes.
/mob/living/silicon/robot/proc/prompt_full_transformation()
	var/obj/item/robot_model/chosen_robot_model = prompt_model_selection()
	if(!chosen_robot_model)
		return FALSE
	var/datum/robot_skin/chosen_robot_skin = prompt_skin_selection(chosen_robot_model)
	if(!chosen_robot_skin)
		return FALSE
	if(HAS_TRAIT(src, TRAIT_NO_TRANSFORM))
		balloon_alert(src, "can't transform right now!")
		return FALSE
	apply_model(chosen_robot_model)
	apply_skin(chosen_robot_skin)
	return TRUE

/// Prompts the cyborg with a radial wheel to pick a model that they want.
/mob/living/silicon/robot/proc/prompt_model_selection()
	initialize_cyborg_model_lists()
	var/input_model = show_radial_menu(src, src, GLOB.cyborg_base_models_icon_list, custom_check = CALLBACK(src, PROC_REF(check_menu), src), radius = 42, require_near = TRUE)
	if(!input_model)
		return FALSE
	var/obj/item/robot_model/picked_robot_model = GLOB.cyborg_model_list[input_model]
	if(!picked_robot_model)
		return FALSE
	return picked_robot_model

/// Prompts the cyborg with a radial wheel to pick a skin that they want.
/mob/living/silicon/robot/proc/prompt_skin_selection(obj/item/robot_model/robot_model_typepath)
	var/obj/item/robot_model/temporary_robot_model = new robot_model_typepath(null) // We just want one of its list.
	var/list/reskin_icons = list()
	for(var/datum/robot_skin/robot_skin as anything in temporary_robot_model.available_skins)
		reskin_icons[robot_skin] = image(icon = robot_skin::icon, icon_state = robot_skin::icon_state)
	var/datum/robot_skin/picked_robot_skin = show_radial_menu(src, src, reskin_icons, custom_check = CALLBACK(src, PROC_REF(check_menu), src), radius = 42, require_near = TRUE)
	. = picked_robot_skin
	qdel(temporary_robot_model)

// Checks if we are allowed to interact with the model/skin radial menu.
/mob/living/silicon/robot/proc/check_menu(mob/living/silicon/robot/user)
	if(!istype(user))
		return FALSE
	if(user.incapacitated())
		return FALSE
	return TRUE

/// Applies a model to the cyborg.
/mob/living/silicon/robot/proc/apply_model(obj/item/robot_model/new_robot_model, should_notify_ai = TRUE)
	// Upgrades generally don't work if there is a new model now.
	for(var/obj/item/borg/upgrade/upgrade_item in upgrades)
		if(istype(upgrade_item, /obj/item/borg/upgrade/ai))
			continue
		upgrade_item.forceMove(get_turf(src))

	REMOVE_TRAITS_IN(src, CYBORG_MODEL_TRAIT)
	if(!ispath(model))
		qdel(model)
	model = new new_robot_model(src)
	add_traits(model.traits, CYBORG_MODEL_TRAIT)

	designation = model.name
	if(hands)
		hands.icon_state = model.hud_icon_state

	radio.recalculateChannels()
	set_modularInterface_theme()
	diag_hud_set_health()
	diag_hud_set_status()
	diag_hud_set_borgcell()
	diag_hud_set_aishell()

	log_silicon("CYBORG: [key_name(src)] has transformed into the [model.name] model.")
	logevent("Chassis model has been set to [name].")
	if(should_notify_ai)
		notify_ai(AI_NOTIFICATION_NEW_MODEL)
	SSblackbox.record_feedback("tally", "cyborg_modules", 1, model) // Someone should really change this to "cyborg_models", but it is the blackbox...
	INVOKE_ASYNC(src, PROC_REF(updatename))

/// Applies a skin to the cyborg.
/mob/living/silicon/robot/proc/apply_skin(datum/robot_skin/new_skin, perform_animation = TRUE, lock_animation = TRUE)
	REMOVE_TRAITS_IN(src, CYBORG_SKIN_TRAIT)
	if(ispath(new_skin))
		new_skin = new new_skin()
	if(!ispath(skin))
		qdel(skin)
	skin = new_skin
	icon = skin.icon
	icon_state = skin.icon_state
	bubble_icon = skin.bubble_icon
	base_pixel_x = skin.base_pixel_x
	base_pixel_y = skin.base_pixel_y
	if(isnull(skin.hat_offset) && worn_hat)
		place_on_head(null)
	if(isnull(skin.badge_offset) && worn_badge)
		pin_badge(null)
	if(skin.traits)
		add_traits(skin.traits, CYBORG_SKIN_TRAIT)
	if(!perform_animation || !skin.do_transformation_animation(src, lock_animation))
		update_icons()

//
// Quirks / Unborgable
//

/// Prompts all ghosts if this cyborg doesn't want to be one.
/mob/living/silicon/robot/proc/prompt_ghosts_if_unborgable()
	if(unborgable_prompted_ghosts || !HAS_MIND_TRAIT(src, TRAIT_UNBORGABLE))
		return
	unborgable_prompted_ghosts = TRUE
	var/mob/chosen_one = SSpolling.poll_ghosts_for_target(
		check_jobban = JOB_CYBORG,
		poll_time = 25 SECONDS,
		checked_target = src,
		alert_pic = src,
		role_name_text = JOB_CYBORG,
	)
	if(chosen_one)
		to_chat(src, span_warning("Your mob has been taken over by a ghost, due to being otherwise unborgable."))
		message_admins("[key_name_admin(chosen_one)] has taken control of ([key_name_admin(src)]) to replace unborgable player.")
		log_game("[key_name(chosen_one)] has taken control of ([key_name(src)]) to replace unborgable player.")
		ghostize(can_reenter_corpse = FALSE)
		key = chosen_one.key
