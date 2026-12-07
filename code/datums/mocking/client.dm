/// This should match the interface of /client wherever necessary.
/datum/client_interface
	/// Player preferences datum for the client
	var/datum/preferences/prefs

	/// These persist between logins/logouts during the same round.
	var/datum/persistent_client/persistent_client

	/// The view of the client, similar to /client/var/view.
	var/view = "15x15"

	/// View data of the client, similar to /client/var/view_size.
	var/datum/view_data/view_size

	/// Objects on the screen of the client
	var/list/screen = list()

	/// The mob the client controls
	var/mob/mob

	/// The ckey for this mock interface
	var/ckey = "mockclient"

	/// The key for this mock interface
	var/key = "mockclient"

	/// Mock ban cache to avoid runtimes when testing bans
	var/ban_cache = null
	var/ban_cache_start = 0

	// Mock BYOND version will always be the same as the server's BYOND version.
	var/byond_version
	var/byond_build

	/// client prefs
	var/fps
	var/hotkeys
	var/tgui_say
	var/typing_indicators
	var/window_scaling
	var/datum/interaction_mode/imode
	var/context_menu_requires_shift = FALSE

	var/fully_created = FALSE

	var/static/mock_client_uid = 0

/datum/client_interface/New(key)
	..()

	byond_version = world.byond_version
	byond_build = world.byond_build

	if(!key)
		key = "[src::key]_[mock_client_uid++]"
	src.key = key
	ckey = ckey(key)

#ifdef UNIT_TESTS // otherwise this shit can leak into production servers which is drather dbad
	GLOB.directory[ckey] = src

	if(GLOB.persistent_clients_by_ckey[ckey])
		persistent_client = GLOB.persistent_clients_by_ckey[ckey]
	else
		persistent_client = new(ckey)
	persistent_client.set_client(src)
#endif

	fully_created = TRUE

/datum/client_interface/Destroy(force)
	GLOB.directory -= ckey
	if(persistent_client?.client == src)
		persistent_client.set_client(null)
	persistent_client = null
	return ..()

/datum/client_interface/proc/IsByondMember()
	return FALSE

/datum/client_interface/proc/set_macros()
	return

/datum/client_interface/proc/update_ambience_pref()
	return

/datum/client_interface/proc/get_award_status(achievement_type, mob/user, value = 1)
	return FALSE

/datum/client_interface/proc/set_right_click_menu_mode()
	return

/datum/client_interface/proc/is_afk(duration)
	return FALSE

/datum/client_interface/proc/check_drag_proximity(atom/dragging, atom/over, src_location, over_location, src_control, over_control, params)
	return FALSE

/datum/client_interface/proc/update_parallax_prefs()
	return

/datum/client_interface/proc/punish_log(whom, punishment)
	var/msg = "[key_name_admin(src)] punished [key_name_admin(whom)] with [punishment]."
	message_admins(msg)
	admin_ticket_log(whom, "[key_name(src)] punished [key_name(whom)] with [punishment]")
	log_admin("[key_name(src)] punished [key_name(whom)] with [punishment].")

/datum/client_interface/proc/get_exp_living(pure_numeric = FALSE)
	if(!prefs?.exp?[EXP_TYPE_LIVING])
		return pure_numeric ? 0 : "No data"
	var/exp_living = text2num(prefs.exp[EXP_TYPE_LIVING])
	return pure_numeric ? exp_living : get_exp_format(exp_living)

/datum/client_interface/proc/operator""()
	return "[key]"
