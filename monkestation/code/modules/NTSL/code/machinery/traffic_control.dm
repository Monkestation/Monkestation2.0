/obj/item/circuitboard/computer/comm_traffic
	name = "Telecommunications Traffic Control"
	build_path = /obj/machinery/computer/telecomms/traffic

/datum/design/board/traffic
	name = "Traffic Console"
	desc = "Allows for the construction of Traffic Control Console."
	id = "s_traffic"
	build_path = /obj/item/circuitboard/computer/comm_traffic
	category = list(
		RND_CATEGORY_MACHINE + RND_SUBCATEGORY_MACHINE_TELECOMMS
	)
	departmental_flags = DEPARTMENT_BITFLAG_ENGINEERING | DEPARTMENT_BITFLAG_SCIENCE

/obj/machinery/computer/telecomms/traffic
	name = "traffic control computer"
	desc = "A computer used to interface with the programming of communication servers."
	req_access = list(ACCESS_TCOMMS_ADMIN)
	circuit = /obj/item/circuitboard/computer/comm_traffic

	/// The servers located by the computer
	var/list/obj/machinery/telecomms/server/servers = list()
	/// The network to probe
	var/network = "NULL"
	/// The current code being used
	var/storedcode = "function process_signal(sig: Signal)\n\treturn sig\nend"
	/// The name and job on the ID used to log in
	var/user_name = ""
	/// Logs for users logging in/out or compiling code
	var/list/access_log = list()
	/// Output from compiling to the servers
	var/list/compiler_output = list()
	/// Latest compile error for inline editor diagnostics
	var/last_error
	/// In-round cached source matching `compiled_bytecode`
	var/compiled_source
	/// In-round compiled base64 bytecode shared across linked servers
	var/compiled_bytecode

	var/unlimited_range = FALSE

/obj/machinery/computer/telecomms/traffic/Initialize(mapload)
	. = ..()
	if(length(GLOB.pretty_filter_items) == 0)
		setup_pretty_filter()
	if(mapload)
		unlimited_range = TRUE
	return INITIALIZE_HINT_LATELOAD

/obj/machinery/computer/telecomms/traffic/LateInitialize(mapload_arg)
	. = ..()
	refresh_servers()
	for(var/obj/machinery/telecomms/server/new_server in servers)
		new_server.autoruncode = TRUE

/obj/machinery/computer/telecomms/traffic/Destroy()
	servers = null
	return ..()

/obj/machinery/computer/telecomms/traffic/proc/create_log(entry)
	if(!user_name)
		CRASH("[type] tried to create a log with no user_name!")
	access_log += "\[[get_timestamp()]\] [user_name] [entry]"

/obj/machinery/computer/telecomms/traffic/ui_assets(mob/user)
	return list(
		get_asset_datum(/datum/asset/json/tcomms_lua_definitions),
	)

/obj/machinery/computer/telecomms/traffic/ui_interact(mob/user, datum/tgui/ui)
	if(is_banned_from(user.ckey, list(JOB_NETWORK_ADMIN, JOB_SIGNAL_TECHNICIAN)))
		to_chat(user, span_warning("You are banned from using the NTSL console"))
		return "You are banned from using NTSL."

	. = ..()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "NTSLCoding")
		ui.open()

/proc/format_tcomms_mem_preview(value)
	if(isnull(value))
		return "nil"
	if(isnum(value))
		return "[value]"
	if(istext(value))
		return copytext_char("\"[value]\"", 1, 161)
	if(islist(value))
		return copytext_char(json_encode(deep_copy_without_cycles(value)), 1, 161)
	return copytext_char("[value]", 1, 161)

/obj/machinery/computer/telecomms/traffic/ui_data(mob/user)
	var/list/data = list()
	var/list/server_data = list()
	var/list/runtime_log = list()
	for(var/obj/machinery/telecomms/server/server in servers)
		var/list/stats = server.lua_runner?.get_stats()
		var/list/mem_entries = list()
		for(var/mem_key, value in server.memory)
			mem_entries += list(list(
				"key" = "[mem_key]",
				"value" = format_tcomms_mem_preview(value),
			))
		server_data += list(list(
			"server" = REF(server),
			"server_id" = server.id,
			"server_name" = server.name,
			"run_code" = server.autoruncode,
			"ready" = !!server.lua_runner?.ready,
			"memory_bytes" = stats ? stats["memory_bytes"] : 0,
			"total_steps" = stats ? stats["total_steps"] : 0,
			"max_steps" = stats ? stats["max_steps"] : 0,
			"error_count" = stats ? stats["error_count"] : 0,
			"memory" = mem_entries,
		))
		if(server.lua_runner && length(server.lua_runner.runtime_log))
			for(var/entry in server.lua_runner.runtime_log)
				runtime_log += "\[[server.id]\] [entry]"
	var/list/shared_entries = list()
	var/list/net_mem = get_tcomms_network_memory(network)
	for(var/mem_key, value in net_mem)
		shared_entries += list(list(
			"key" = "[mem_key]",
			"value" = format_tcomms_mem_preview(value),
		))
	data["shared_memory"] = shared_entries
	data["server_data"] = server_data
	data["runtime_log"] = runtime_log
	data["stored_code"] = storedcode
	data["last_error"] = last_error
	data["network"] = network
	data["user_name"] = user_name
	data["access_log"] = access_log.Copy()
	data["compiler_output"] = compiler_output.Copy()
	data["emagged"] = ((obj_flags & EMAGGED) > 0)

	data["admin_view"] = FALSE
	if(user.client.holder) // enables an admin-only button in case of severe grief
		data["admin_view"] = TRUE

	return data

/obj/machinery/computer/telecomms/traffic/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	var/mob/living/user = ui.user

	if(action == "admin_reset") // something to note, this will runtime when clicked on by an admin ghost. But still works.
		if(!user.client.holder)
			message_admins("[key_name_admin(user)] has attempted to call \"admin_reset\" on a traffic console, this should not be possible as a non-admin and could have been an attempted javascript injection.")
			return
		network = "tcommsat"
		refresh_servers()
		storedcode = initial(storedcode)
		for(var/obj/machinery/telecomms/server/server as anything in servers)
			server.rawcode = storedcode
		compiler_output.Cut()
		compiler_output = compile_all(user)
		var/message = "[key_name_admin(user)] has completelly cleared the NTSL console of code and re-compiled as an admin, this should only be done in severe rule infractions."
		message_admins(message)
		logger.Log(LOG_CATEGORY_NTSL, "[key_name(src)] [message] [loc_name(src)]")
		access_log += "\[[get_timestamp()]\] ERR !NTSL REMOTELLY CLEARED BY NANOTRASEN STAFF!"
		return TRUE

	if(.)
		return

	playsound(src, SFX_TERMINAL_TYPE, 15, FALSE)
	switch(action)
		if("refresh_servers")
			refresh_servers()
			return TRUE
		if("toggle_code_execution")
			if(!user_name)
				return
			var/obj/machinery/telecomms/server/selected_server = locate(params["selected_server"]) in servers
			if(!selected_server)
				return
			selected_server.autoruncode = !selected_server.autoruncode
			return TRUE
		if("save_code")
			if(istext(params["saved_code"]))
				storedcode = params["saved_code"]
				compiler_output += "Code saved"
			return TRUE
		if("compile_code")
			if(!user_name)
				message_admins("[key_name_admin(user)] attempted compiling NTSL without being logged in.") // tell admins that someone tried a javascript injection
				return
			for(var/obj/machinery/telecomms/server/server as anything in servers)
				if(istext(storedcode))
					server.rawcode = storedcode
			compiler_output.Cut()
			compiler_output = compile_all(user)
			return TRUE
		if("save_and_compile")
			if(!user_name)
				message_admins("[key_name_admin(user)] attempted compiling NTSL without being logged in.")
				return
			if(istext(params["saved_code"]))
				storedcode = params["saved_code"]
			for(var/obj/machinery/telecomms/server/server as anything in servers)
				if(istext(storedcode))
					server.rawcode = storedcode
			compiler_output.Cut()
			compiler_output = compile_all(user)
			return TRUE
		if("clear_runtime_log")
			if(!user_name)
				return
			for(var/obj/machinery/telecomms/server/server as anything in servers)
				server.lua_runner?.runtime_log.Cut()
			return TRUE
		if("delete_shared_mem_key")
			if(!user_name)
				return
			var/mem_key = params["key"]
			if(!istext(mem_key))
				return
			var/list/net_mem = get_tcomms_network_memory(network)
			net_mem -= mem_key
			bump_tcomms_network_memory_rev(network)
			return TRUE
		if("clear_shared_mem")
			if(!user_name)
				return
			var/list/net_mem = get_tcomms_network_memory(network)
			net_mem.Cut()
			bump_tcomms_network_memory_rev(network)
			return TRUE
		if("delete_mem_key")
			if(!user_name)
				return
			var/obj/machinery/telecomms/server/selected_server = locate(params["selected_server"]) in servers
			var/mem_key = params["key"]
			if(!selected_server || !istext(mem_key))
				return
			selected_server.memory -= mem_key
			selected_server.memory_rev += 1
			return TRUE
		if("clear_server_mem")
			if(!user_name)
				return
			var/obj/machinery/telecomms/server/selected_server = locate(params["selected_server"]) in servers
			if(!selected_server)
				return
			selected_server.memory.Cut()
			selected_server.memory_rev += 1
			return TRUE
		if("set_network")
			if(!user_name)
				return
			network = params["new_network"]
			return TRUE
		if("log_in")
			if(HAS_SILICON_ACCESS(user))
				user_name = "System Administrator"
			else if(allowed(user))
				var/obj/item/card/id/user_id = user.get_idcard(TRUE)
				if(user_id)
					user_name = "[user_id?.registered_name] ([user_id?.assignment])"
				else
					user_name = "[user.name] (UNKNOWN)"
			if(!user_name)
				balloon_alert(user, "no access!")
				return TRUE
			create_log("has logged in.")
			return TRUE
		if("log_out")
			if(obj_flags & EMAGGED)
				return TRUE
			create_log("has logged out.")
			user_name = null
			return TRUE
		if("clear_logs")
			if(!user_name)
				message_admins("[key_name_admin(user)] attempted clearing NTSL logs without being logged in.")
				return
			access_log.Cut()
			create_log("cleared access logs.")
			return TRUE

/obj/machinery/computer/telecomms/traffic/proc/refresh_servers()
	servers.Cut()
	for(var/obj/machinery/telecomms/server/new_server as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/telecomms/server))
		if(new_server.network != network)
			continue
		if(!unlimited_range && get_dist(src, new_server) > 15)
			continue
		servers += new_server

/obj/machinery/computer/telecomms/traffic/proc/compile_all(mob/user)
	if(is_banned_from(user.ckey, JOB_NETWORK_ADMIN) || is_banned_from(user.ckey, JOB_SIGNAL_TECHNICIAN))
		return list("You are banned from using NTSL.")
	if(!length(servers))
		last_error = null
		return list("No servers detected.")
	if(!reject_bad_ntsl_text(storedcode, require_pretty = FALSE, allow_newline = TRUE, allow_code = TRUE))
		last_error = "Please use galactic common characters only."
		return list(last_error)
	if(length(storedcode) > 15000)
		last_error = "Over character limit: [length(storedcode)]/15000"
		return list(last_error)
	if(storedcode != compiled_source || !istext(compiled_bytecode))
		var/list/compiled = compile_tcomms_lua_bytecode(storedcode)
		if(compiled["error"])
			compiled_source = null
			compiled_bytecode = null
			last_error = compiled["error"]
			return splittext(last_error, "\n")
		compiled_source = storedcode
		compiled_bytecode = compiled["bytecode"]
	for(var/obj/machinery/telecomms/server/server as anything in servers)
		var/compile_errors = server.compile(user, compiled_bytecode)
		if(!compile_errors)
			last_error = "A fatal error has occurred. Please contact your local network administrator."
			return list(last_error)
		if(istext(compile_errors))
			var/list/split_errors = splittext(compile_errors, "\n")
			last_error = compile_errors
			return split_errors
		if(islist(compile_errors) && length(compile_errors))
			last_error = compile_errors[1]
			return compile_errors
	last_error = null
	create_log("compiled to all linked servers on [network].")
	return list("Compiling finished.")

/obj/machinery/computer/telecomms/traffic/emag_act(mob/user, obj/item/card/emag/emag_card)
	if(obj_flags & EMAGGED)
		return FALSE
	obj_flags |= EMAGGED
	user_name = "System Administrator"
	create_log("has logged in.")
	playsound(src.loc, 'sound/effects/sparks4.ogg', 75, 1)
	to_chat(user, span_notice("You bypass the console's security protocols."))
