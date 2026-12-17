/obj/item/radio/server

/obj/item/radio/server/can_receive(frequency,levels)
	return FALSE // The server's radio isn't for receiving, it's for outputting. For now.

/obj/machinery/telecomms/server
	//NTSL-related stuffs
	var/datum/tcomms_lua/lua_runner
	var/autoruncode = FALSE		// 1 if the code is set to run every time a signal is picked up
	var/list/memory = list()	// per-server persistent memory, exposed as server_memory in comms Luau
	var/memory_rev = 0			// bumped whenever memory changes outside the Luau state
	var/rawcode = ""	// the code to compile
	var/compiledcode = ""	//the last compiled code
	var/obj/item/radio/server/server_radio // Allows the server to talk on the radio, via broadcast()
	//End-NTSL
	COOLDOWN_DECLARE(compile_cooldown)
	COOLDOWN_DECLARE(signal_cooldown)

//NTSL-related procs
/obj/machinery/telecomms/server/Initialize(mapload)
	server_radio = new()
	return ..()

/obj/machinery/telecomms/server/Destroy()
	QDEL_NULL(lua_runner)
	QDEL_NULL(server_radio)
	memory = null
	return ..()

/obj/machinery/telecomms/server/proc/update_logs()
	if(length(log_entries) >= 400) // If so, start deleting at least, hopefully, one log entry
		log_entries.Cut(1, 2)

/obj/machinery/telecomms/server/proc/add_entry(content, input)
	var/datum/comm_log_entry/log = new
	var/identifier = num2text( rand(-1000,1000) + world.time )
	log.name = "[input] ([md5(identifier)])"
	log.input_type = input
	log.parameters["message"] = content
	log.parameters["language"] = /datum/language/common
	log_entries.Add(log)
	update_logs()

/obj/machinery/telecomms/server/proc/compile(mob/user = usr, precompiled_bytecode = null) as /list
	///Maximum amount of characters that can be in a script
	var/max_characters = 15000
	///The character count of the code being compiled
	var/code_length = length(rawcode)

	if(is_banned_from(user.ckey, JOB_NETWORK_ADMIN) || is_banned_from(user.ckey, JOB_SIGNAL_TECHNICIAN))
		to_chat(user, span_warning("You are banned from using NTSL."))
		return "Unauthorized access."
	//Check if it has any bad characters in it
	if(!reject_bad_ntsl_text(rawcode, require_pretty = FALSE, allow_newline = TRUE, allow_code = TRUE))
		rawcode = null
		return "Please use galactic common characters only."
	//Check if it is over the character limit which is 15000 due to TGUI having a hard time handling bigger scripts
	if(code_length > max_characters)
		rawcode = null
		return "Over character limit: [code_length]/[max_characters]"
	if(!COOLDOWN_FINISHED(src, compile_cooldown))
		return "Servers are recharging, please wait."
	if(!lua_runner)
		lua_runner = new(src)
	var/list/compileerrors = istext(precompiled_bytecode) ? lua_runner.load_bytecode(precompiled_bytecode) : lua_runner.compile(rawcode)
	COOLDOWN_START(src, compile_cooldown, 2 SECONDS)
	if(!length(compileerrors) && (compiledcode != rawcode))
		logger.Log(LOG_CATEGORY_NTSL, "Uploaded by [user]: [rawcode]")
		compiledcode = rawcode
	if(!length(compileerrors) && istype(user.mind?.assigned_role, /datum/job/signal_technician)) //achivement description says only Signal Technician gets the achivement
		var/freq = length(freq_listening) ? freq_listening[1] : FREQ_COMMON
		var/atom/movable/M = new()
		var/atom/movable/virtualspeaker/speaker = new(null, M, server_radio)
		speaker.name = "Poly"
		speaker.job = ""
		var/datum/signal/subspace/vocal/signal = new(src, freq, speaker, /datum/language/common, "test", list(), )
		signal.data["server"] = src
		lua_runner.run_signal(signal, dry_run = TRUE)
		if(signal.data["reject"] == TRUE)
			signal.data["name"] = ""
			signal.data["reject"] = FALSE
			lua_runner.run_signal(signal, dry_run = TRUE)
			if(signal.data["reject"] == FALSE)
				user.client.give_award(/datum/award/achievement/jobs/Poly_silent, user)
		else
			for(var/sample in signal.data["spans"])
				if(sample == SPAN_COMMAND)
					user.client.give_award(/datum/award/achievement/jobs/Poly_loud, user)
					break // Not having this break leaves us open to a potential DoS attack.
		signal.data["reject"] = TRUE //Don't pass achievement signals.
		qdel(speaker)
		qdel(M)
	return compileerrors
//end-NTSL
