/* This comment bypasses grep checks */ /var/__byond_speedups

#define BYOND_SPEEDUPS_DLL (__byond_speedups ||= __detect_auxtools("byond_speedups"))

/var/byond_speedups_loaded = FALSE

/proc/byond_speedups_init()
	if(world.system_type != UNIX)
		return
	var/result = call_ext(BYOND_SPEEDUPS_DLL, "byond_speedups_init")()
	if(result != "SUCCESS")
		SEND_TEXT(world.log, "byond-speedups not installed: [result]")
		return
	byond_speedups_loaded = TRUE
	SEND_TEXT(world.log, "byond-speedups installed")

/proc/byond_speedups_log_stats(when)
	if(byond_speedups_loaded)
		SEND_TEXT(world.log, "byond-speedups [when]: [call_ext(BYOND_SPEEDUPS_DLL, "byond_speedups_stats")()]")

ADMIN_VERB(byond_speedups_stats, R_DEBUG, FALSE, "byond-speedups stats", "shows stats for byond-speedups. this will prolly be gibberish unless you're lucy tbh.", ADMIN_CATEGORY_DEBUG)
	if(byond_speedups_loaded)
		to_chat(user, boxed_message(call_ext(BYOND_SPEEDUPS_DLL, "byond_speedups_stats")()), type = MESSAGE_TYPE_DEBUG, confidential = TRUE)
	else
		to_chat(user, span_warning("byond-speedups isn't loaded lol"), type = MESSAGE_TYPE_DEBUG, confidential = TRUE)

#undef BYOND_SPEEDUPS_DLL
