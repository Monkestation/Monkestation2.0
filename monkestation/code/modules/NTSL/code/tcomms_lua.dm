GLOBAL_LIST_INIT(allowed_custom_spans, list(
	SPAN_ROBOT,
	SPAN_YELL,
	SPAN_ITALICS,
	SPAN_SANS,
	SPAN_COMMAND,
	SPAN_CLOWN,
))

GLOBAL_LIST_INIT(allowed_translations, list(
	/datum/language/common,
	/datum/language/machine,
	/datum/language/draconic,
	/datum/language/uncommon,
	/datum/language/ashtongue,
))

GLOBAL_LIST_INIT(tcomms_languages_by_name, list(
	"common" = /datum/language/common,
	"monkey" = /datum/language/monkey,
	"robot" = /datum/language/machine,
	"draconic" = /datum/language/draconic,
	"beachtongue" = /datum/language/beachbum,
	"sylvan" = /datum/language/sylvan,
	"voltaic" = /datum/language/voltaic,
	"calcic" = /datum/language/calcic,
	"moffic" = /datum/language/moffic,
	"ash" = /datum/language/ashtongue,
	"yangyu" = /datum/language/yangyu,
	"uncommon" = /datum/language/uncommon,
	"goblin" = /datum/language/goblin,
	"nekomimetic" = /datum/language/nekomimetic,
	"slime" = /datum/language/slime,
))

GLOBAL_LIST_INIT(tcomms_languages_by_type, list(
	/datum/language/common = "common",
	/datum/language/monkey = "monkey",
	/datum/language/machine = "robot",
	/datum/language/draconic = "draconic",
	/datum/language/beachbum = "beachtongue",
	/datum/language/sylvan = "sylvan",
	/datum/language/voltaic = "voltaic",
	/datum/language/calcic = "calcic",
	/datum/language/moffic = "moffic",
	/datum/language/ashtongue = "ash",
	/datum/language/yangyu = "yangyu",
	/datum/language/uncommon = "uncommon",
	/datum/language/goblin = "goblin",
	/datum/language/nekomimetic = "nekomimetic",
	/datum/language/slime = "slime",
))

#ifndef DISABLE_DREAMLUAU
// alist so numeric state handle 0 works directly as a key without BYOND 1-based indexing issues
GLOBAL_ALIST_EMPTY(tcomms_lua_states)
// Shared compiler-only state and precompiled bootstrap bytecode (in-round only)
GLOBAL_VAR(tcomms_lua_compiler_state)
GLOBAL_VAR(tcomms_bootstrap_bytecode)
#endif

// Shared persistent memory per telecomms network name, plus revision counters for dirty sync.
GLOBAL_LIST_EMPTY(tcomms_network_memory)
GLOBAL_LIST_EMPTY(tcomms_network_memory_rev)

/// Returns the shared memory list for `network`, creating it if needed.
/proc/get_tcomms_network_memory(network)
	if(!istext(network) || !length(network))
		return list()
	if(!islist(GLOB.tcomms_network_memory[network]))
		GLOB.tcomms_network_memory[network] = list()
	return GLOB.tcomms_network_memory[network]

/// Returns the current revision counter for `network`'s shared memory.
/proc/get_tcomms_network_memory_rev(network)
	if(!istext(network) || !length(network))
		return 0
	return GLOB.tcomms_network_memory_rev[network] || 0

/// Bumps the revision counter for `network`'s shared memory so linked servers reload it.
/proc/bump_tcomms_network_memory_rev(network)
	if(!istext(network) || !length(network))
		return 0
	var/next_rev = (GLOB.tcomms_network_memory_rev[network] || 0) + 1
	GLOB.tcomms_network_memory_rev[network] = next_rev
	return next_rev

/// Registers reusable dreamluau constants and host API templates for telecomms servers.
/proc/register_tcomms_lua_api()
#ifndef DISABLE_DREAMLUAU
	DREAMLUAU_DEFINE_CONSTANTS("channels", list(
		"common" = FREQ_COMMON,
		"science" = FREQ_SCIENCE,
		"command" = FREQ_COMMAND,
		"medical" = FREQ_MEDICAL,
		"engineering" = FREQ_ENGINEERING,
		"security" = FREQ_SECURITY,
		"supply" = FREQ_SUPPLY,
		"service" = FREQ_SERVICE,
		"entertainment" = FREQ_ENTERTAINMENT,
		"centcom" = FREQ_CENTCOM,
		"aiprivate" = FREQ_AI_PRIVATE,
		"radio" = FREQ_RADIO,
		"uncommon" = FREQ_UNCOMMON,
	))
	DREAMLUAU_DEFINE_CONSTANTS("filters", list(
		"robot" = SPAN_ROBOT,
		"loud" = SPAN_YELL,
		"emphasis" = SPAN_ITALICS,
		"wacky" = SPAN_SANS,
		"commanding" = SPAN_COMMAND,
	))
	DREAMLUAU_DEFINE_CONSTANTS("languages", list(
		"common" = "common",
		"monkey" = "monkey",
		"robot" = "robot",
		"draconic" = "draconic",
		"beachtongue" = "beachtongue",
		"sylvan" = "sylvan",
		"voltaic" = "voltaic",
		"calcic" = "calcic",
		"moffic" = "moffic",
		"ash" = "ash",
		"yangyu" = "yangyu",
		"uncommon" = "uncommon",
		"goblin" = "goblin",
		"nekomimetic" = "nekomimetic",
		"slime" = "slime",
	))
	DREAMLUAU_DEFINE_API("tcomms", list(
		"broadcast" = "/proc/tcomms_lua_broadcast",
		"remote_signal" = "/proc/tcomms_lua_remote_signal",
		"timestamp" = "/proc/tcomms_lua_timestamp",
		"round_time" = "/proc/tcomms_lua_round_time",
	))
#endif

#ifndef DISABLE_DREAMLUAU
/proc/ensure_tcomms_lua_compiler()
	if(!SSlua.initialized || !DREAMLUAU_EXISTS)
		return "Scripting engine unavailable (dreamluau not loaded)."
	if(isnum(GLOB.tcomms_lua_compiler_state) && istext(GLOB.tcomms_bootstrap_bytecode))
		return null

	var/cid = DREAMLUAU_NEW_STATE(TRUE)
	if(!isnum(cid))
		return istext(cid) ? cid : "Failed to create Luau compiler state."

	// O0 avoids Luau's GETIMPORT caching of mutable global table fields like memory.foo in sandboxed states
	DREAMLUAU_SET_STATE_OPTIMIZATION_LEVEL(cid, 0)
	DREAMLUAU_LOAD_CONSTANTS(cid, "channels")
	DREAMLUAU_LOAD_CONSTANTS(cid, "filters")
	DREAMLUAU_LOAD_CONSTANTS(cid, "languages")
	DREAMLUAU_LOAD_CONSTANTS(cid, "time")

	// here be network dragons. i'm sorry.
	var/bootstrap = "local __tcomms_max_mem_keys = [TCOMMS_LUA_MAX_MEM_VARS]\n" + @{"
memory = {}
server_memory = {}
local __tcomms_shared_hash = '{}'
local __tcomms_server_hash = '{}'

local function __tcomms_hash(v, depth, seen)
	local t = type(v)
	if t == 'string' or t == 'number' or t == 'boolean' then
		return t .. ':' .. tostring(v)
	end
	if t ~= 'table' or depth > 6 or seen[v] then
		return ''
	end
	seen[v] = true
	local parts = {}
	for k, val in pairs(v) do
		local kt = type(k)
		if kt == 'string' or kt == 'number' then
			local h = __tcomms_hash(val, depth + 1, seen)
			if h ~= '' then
				table.insert(parts, kt .. ':' .. tostring(k) .. '=' .. h)
			end
		end
	end
	seen[v] = nil
	table.sort(parts)
	return '{' .. table.concat(parts, ',') .. '}'
end

local function __tcomms_clean_mem(v, depth, seen)
	local t = type(v)
	if t == 'string' or t == 'number' or t == 'boolean' then
		return v
	end
	if t ~= 'table' or depth > 6 or seen[v] then
		return nil
	end
	seen[v] = true
	local out = {}
	local count = 0
	for k, val in pairs(v) do
		if depth == 0 and count >= __tcomms_max_mem_keys then
			break
		end
		local kt = type(k)
		if kt == 'string' or kt == 'number' then
			local cleaned = __tcomms_clean_mem(val, depth + 1, seen)
			if cleaned ~= nil then
				out[k] = cleaned
				count += 1
			end
		end
	end
	seen[v] = nil
	return out
end

function __tcomms_has_entrypoint()
	return type(process_signal) == 'function'
end

function __tcomms_init_memory(shared_mem, server_mem)
	memory = if type(shared_mem) == 'table' then shared_mem else {}
	server_memory = if type(server_mem) == 'table' then server_mem else {}
	__tcomms_shared_hash = __tcomms_hash(memory, 0, {})
	__tcomms_server_hash = __tcomms_hash(server_memory, 0, {})
end

function __tcomms_flush_memory()
	if type(memory) ~= 'table' then
		memory = {}
	end
	if type(server_memory) ~= 'table' then
		server_memory = {}
	end
	local next_shared = __tcomms_hash(memory, 0, {})
	local next_server = __tcomms_hash(server_memory, 0, {})
	local shared_changed = next_shared ~= __tcomms_shared_hash
	local server_changed = next_server ~= __tcomms_server_hash
	local out = {
		shared_changed = shared_changed,
		server_changed = server_changed,
	}
	if shared_changed then
		memory = __tcomms_clean_mem(memory, 0, {})
		__tcomms_shared_hash = __tcomms_hash(memory, 0, {})
		out.shared = memory
	end
	if server_changed then
		server_memory = __tcomms_clean_mem(server_memory, 0, {})
		__tcomms_server_hash = __tcomms_hash(server_memory, 0, {})
		out.server = server_memory
	end
	return out
end

function __tcomms_run_signal(sig, new_shared, new_server)
	if new_shared ~= nil then
		memory = if type(new_shared) == 'table' then new_shared else {}
		__tcomms_shared_hash = __tcomms_hash(memory, 0, {})
	end
	if new_server ~= nil then
		server_memory = if type(new_server) == 'table' then new_server else {}
		__tcomms_server_hash = __tcomms_hash(server_memory, 0, {})
	end
	sig.pass = is_true(sig.pass)
	local res = process_signal(sig)
	local out_sig
	if res == false then
		out_sig = false
	elseif type(res) == 'table' then
		out_sig = res
	else
		out_sig = sig
	end
	local mem_sync = __tcomms_flush_memory()
	mem_sync.result = out_sig
	return mem_sync
end
"}
	var/boot_bc
	try
		boot_bc = DREAMLUAU_COMPILE(cid, bootstrap)
	catch(var/exception/e)
		DREAMLUAU_KILL_STATE(cid)
		return e.name
	if(!istext(boot_bc))
		DREAMLUAU_KILL_STATE(cid)
		return "Failed to compile telecomms bootstrap bytecode."

	GLOB.tcomms_lua_compiler_state = cid
	GLOB.tcomms_bootstrap_bytecode = boot_bc
	return null
#endif

/// Compiles telecomms Luau source to in-round base64 bytecode without executing it.
/// Returns `list("bytecode" = ...)` on success or `list("error" = ...)` on failure.
/proc/compile_tcomms_lua_bytecode(code)
#ifdef DISABLE_DREAMLUAU
	return list("error" = "Scripting engine is disabled at compile time.")
#else
	var/init_err = ensure_tcomms_lua_compiler()
	if(init_err)
		return list("error" = init_err)
	try
		var/bytecode = DREAMLUAU_COMPILE(GLOB.tcomms_lua_compiler_state, code)
		if(!istext(bytecode))
			return list("error" = "Failed to compile Luau bytecode.")
		return list("bytecode" = bytecode)
	catch(var/exception/e)
		return list("error" = e.name)
#endif

/// Manages an isolated dreamluau state for a single telecomms server.
/datum/tcomms_lua
	/// Owning telecomms server.
	var/obj/machinery/telecomms/server/holder
	/// Handle returned by dreamluau, or null when no state is allocated.
	var/state_id
	/// Whether a valid script with process_signal() is loaded and ready to process radio traffic.
	var/ready = FALSE
	/// Blocks side-effect APIs (broadcast, remote_signal) during achievement dry-runs.
	var/dry_run = FALSE
	/// Number of broadcast() calls made during the active signal invocation.
	var/broadcasts_this_signal = 0
	/// Ring buffer of recent print(), warn(), and runtime error lines from this server.
	var/list/runtime_log = list()
	/// Last compile error message, used for inline editor diagnostics.
	var/last_error
	/// In-round precompiled bytecode currently loaded into this server's state.
	var/compiled_bytecode
	/// Network name whose shared memory is currently synced into this Luau state.
	var/synced_network
	/// Last revision of GLOB.tcomms_network_memory[synced_network] synced into this state.
	var/synced_shared_rev = -1
	/// Last revision of holder.memory synced into this state.
	var/synced_server_rev = -1

/datum/tcomms_lua/New(obj/machinery/telecomms/server/server)
	holder = server

/datum/tcomms_lua/Destroy(force)
	destroy_state()
	holder = null
	return ..()

/datum/tcomms_lua/proc/destroy_state()
#ifndef DISABLE_DREAMLUAU
	if(isnum(state_id))
		GLOB.tcomms_lua_states -= state_id
		DREAMLUAU_KILL_STATE(state_id)
		state_id = null
#endif
	compiled_bytecode = null
	synced_network = null
	synced_shared_rev = -1
	synced_server_rev = -1
	ready = FALSE

/datum/tcomms_lua/proc/apply_memory_sync(list/mem_sync)
	if(!islist(mem_sync) || QDELETED(holder))
		return
	if(mem_sync["shared_changed"] && islist(mem_sync["shared"]))
		var/net = holder.network
		if(istext(net) && length(net))
			GLOB.tcomms_network_memory[net] = mem_sync["shared"]
			synced_network = net
			synced_shared_rev = bump_tcomms_network_memory_rev(net)
	if(mem_sync["server_changed"] && islist(mem_sync["server"]))
		holder.memory = mem_sync["server"]
		holder.memory_rev += 1
		synced_server_rev = holder.memory_rev

/datum/tcomms_lua/proc/append_log(prefix, message)
	var/line = copytext_char("[message]", 1, 301)
	runtime_log += "\[[gameTimestamp()]\] [prefix][line]"
	if(length(runtime_log) > TCOMMS_LUA_MAX_RUNTIME_LOGS)
		runtime_log.Cut(1, length(runtime_log) - TCOMMS_LUA_MAX_RUNTIME_LOGS + 1)

/datum/tcomms_lua/proc/handle_print(list/arguments, is_warn = FALSE)
	var/list/parts = list()
	for(var/arg in arguments)
		parts += "[isnull(arg) ? "nil" : arg]"
	append_log(is_warn ? "\[WARN\] " : "", jointext(parts, "\t"))

/datum/tcomms_lua/proc/clean_field(new_val, orig_decoded, orig_encoded, field_name, max_len, allow_num = FALSE)
	if(allow_num && isnum(new_val))
		new_val = "[new_val]"
	if(!istext(new_val))
		return orig_encoded
	if(new_val == orig_decoded)
		return orig_encoded
	new_val = copytext_char(new_val, 1, max_len + 1)
	if(isnotpretty(new_val))
		var/log_message = "A telecomms Luau script tripped the pretty filter on [holder?.id || "server"], setting [field_name] from \"[orig_decoded]\" to \"[new_val]\"!"
		message_admins(log_message)
		logger.Log(LOG_CATEGORY_NTSL, "[key_name(holder)] [log_message] [loc_name(holder)]")
		append_log("\[FILTER\] ", "Blocked disallowed text in [field_name].")
		return orig_encoded
	return sanitize(new_val)

/// Loads precompiled in-round `bytecode` into a fresh isolated Luau state. Returns a list of error strings (empty on success).
/datum/tcomms_lua/proc/load_bytecode(bytecode)
#ifdef DISABLE_DREAMLUAU
	last_error = "Scripting engine is disabled at compile time."
	return list(last_error)
#else
	var/init_err = ensure_tcomms_lua_compiler()
	if(init_err)
		last_error = init_err
		return list(last_error)

	destroy_state()
	last_error = null
	runtime_log.Cut()

	var/new_id = DREAMLUAU_NEW_STATE(TRUE)
	if(!isnum(new_id))
		last_error = istext(new_id) ? new_id : "Failed to create isolated Luau state."
		return list(last_error)

	state_id = new_id
	GLOB.tcomms_lua_states[state_id] = src

	DREAMLUAU_SET_STATE_PREEMPTIVE(state_id, FALSE)
	DREAMLUAU_SET_STATE_MEMORY_LIMIT(state_id, TCOMMS_LUA_MEMORY_LIMIT)
	DREAMLUAU_SET_STATE_OPTIMIZATION_LEVEL(state_id, 0)
	DREAMLUAU_SET_STATE_EXECUTION_LIMIT_MILLIS(state_id, TCOMMS_LUA_COMPILE_LIMIT_MS)

	DREAMLUAU_LOAD_API(state_id, "tcomms")
	DREAMLUAU_LOAD_CONSTANTS(state_id, "channels")
	DREAMLUAU_LOAD_CONSTANTS(state_id, "filters")
	DREAMLUAU_LOAD_CONSTANTS(state_id, "languages")
	DREAMLUAU_LOAD_CONSTANTS(state_id, "time")

	DREAMLUAU_SET_GLOBAL(state_id, "SERVER_ID", holder?.id || "")

	var/boot_result = DREAMLUAU_LOAD_BYTECODE(state_id, GLOB.tcomms_bootstrap_bytecode, "__tcomms_bootstrap")
	if(!islist(boot_result) || boot_result["status"] != "finished")
		last_error = islist(boot_result) ? (boot_result["message"] || "Bootstrap load failed.") : "[boot_result]"
		destroy_state()
		return list(last_error)

	var/net = holder?.network
	var/list/init_shared = get_tcomms_network_memory(net)
	var/list/init_server = islist(holder?.memory) ? holder.memory : list()
	DREAMLUAU_CALL_FUNCTION(state_id, list("__tcomms_init_memory"), list(init_shared, init_server))
	synced_network = net
	synced_shared_rev = get_tcomms_network_memory_rev(net)
	synced_server_rev = holder ? holder.memory_rev : 0

	var/result
	try
		result = DREAMLUAU_LOAD_BYTECODE(state_id, bytecode, "tcomms")
	catch(var/exception/e)
		last_error = e.name
		destroy_state()
		return list(last_error)
	if(!islist(result))
		last_error = istext(result) ? result : "Script failed to load."
		destroy_state()
		return list(last_error)

	switch(result["status"])
		if("finished")
			var/entry_check = DREAMLUAU_CALL_FUNCTION(state_id, list("__tcomms_has_entrypoint"), list())
			var/has_entry = islist(entry_check) && length(entry_check["return_values"]) && entry_check["return_values"][1]
			if(!has_entry)
				last_error = "Script must define a global function named process_signal(sig)."
				destroy_state()
				return list(last_error)
			var/flush_res = DREAMLUAU_CALL_FUNCTION(state_id, list("__tcomms_flush_memory"), list())
			if(islist(flush_res) && flush_res["status"] == "finished" && length(flush_res["return_values"]))
				apply_memory_sync(flush_res["return_values"][1])
		if("sleep", "yield")
			last_error = "Top-level telecomms script cannot sleep or yield."
			destroy_state()
			return list(last_error)
		else
			last_error = result["message"] || "Script error during load."
			destroy_state()
			return list(last_error)

	DREAMLUAU_SET_STATE_EXECUTION_LIMIT_MILLIS(state_id, TCOMMS_LUA_EXEC_LIMIT_MS)
	compiled_bytecode = bytecode
	ready = TRUE
	return list()
#endif

/// Compiles and loads `code` into a fresh isolated Luau state. Returns a list of error strings (empty on success).
/datum/tcomms_lua/proc/compile(code)
	var/list/compiled = compile_tcomms_lua_bytecode(code)
	if(compiled["error"])
		last_error = compiled["error"]
		destroy_state()
		return list(last_error)
	return load_bytecode(compiled["bytecode"])

/// Runs process_signal(sig) against an incoming vocal signal and applies sanitized changes back.
/datum/tcomms_lua/proc/run_signal(datum/signal/subspace/vocal/signal, dry_run = FALSE)
#ifndef DISABLE_DREAMLUAU
	if(!ready || !isnum(state_id) || QDELETED(holder))
		return

	broadcasts_this_signal = 0
	src.dry_run = dry_run

	var/orig_content_enc = signal.data["message"]
	var/orig_content = html_decode(orig_content_enc)
	var/orig_source_enc = signal.data["name"]
	var/orig_source = html_decode(orig_source_enc)
	var/orig_job_enc = signal.data["job"]
	var/orig_job = html_decode(orig_job_enc)
	var/orig_say_enc = signal.virt.verb_say
	var/orig_say = html_decode(orig_say_enc)
	var/orig_ask_enc = signal.virt.verb_ask
	var/orig_ask = html_decode(orig_ask_enc)
	var/orig_yell_enc = signal.virt.verb_yell
	var/orig_yell = html_decode(orig_yell_enc)
	var/orig_exclaim_enc = signal.virt.verb_exclaim
	var/orig_exclaim = html_decode(orig_exclaim_enc)

	var/old_lang = signal.language
	var/old_lang_name = GLOB.tcomms_languages_by_type[old_lang] || "common"

	var/list/spans_list = signal.data["spans"]
	var/list/sig_table = list(
		"content" = orig_content,
		"freq" = signal.frequency,
		"source" = orig_source,
		"job" = orig_job,
		"pass" = !signal.data["reject"],
		"filters" = islist(spans_list) ? spans_list.Copy() : list(),
		"language" = old_lang_name,
		"sector" = islist(signal.levels) ? signal.levels.Copy() : list(),
		"say" = orig_say,
		"ask" = orig_ask,
		"yell" = orig_yell,
		"exclaim" = orig_exclaim,
	)

	var/net = holder.network
	var/cur_shared_rev = get_tcomms_network_memory_rev(net)
	var/new_shared
	if(synced_network != net || synced_shared_rev != cur_shared_rev)
		new_shared = get_tcomms_network_memory(net)
		synced_network = net
		synced_shared_rev = cur_shared_rev

	var/new_server
	if(synced_server_rev != holder.memory_rev)
		new_server = islist(holder.memory) ? holder.memory : list()
		synced_server_rev = holder.memory_rev

	var/result = DREAMLUAU_CALL_FUNCTION(state_id, list("__tcomms_run_signal"), list(sig_table, new_shared, new_server))
	src.dry_run = FALSE
	DREAMLUAU_STEP_GARBAGE(state_id)

	if(!islist(result))
		var/err = istext(result) ? result : "Unknown Luau execution failure."
		append_log("\[ERROR\] ", err)
		holder.add_entry(err, "Execution Error")
		return

	switch(result["status"])
		if("finished")
			var/list/ret_vals = result["return_values"]
			var/list/envelope = length(ret_vals) ? ret_vals[1] : null
			if(!islist(envelope))
				return
			if(dry_run)
				if(envelope["shared_changed"])
					synced_shared_rev = -1
				if(envelope["server_changed"])
					synced_server_rev = -1
			else
				apply_memory_sync(envelope)
			var/ret = envelope["result"]
			if(ret == FALSE)
				signal.data["reject"] = TRUE
				return
			if(!islist(ret))
				return

			var/msg = clean_field(ret["content"], orig_content, orig_content_enc, "content", MAX_BROADCAST_LEN, allow_num = TRUE)
			if(!msg)
				signal.data["reject"] = TRUE
				return
			signal.data["message"] = msg

			if(isnum(ret["freq"]))
				var/freq = ret["freq"]
				if(findtext(num2text(freq), "."))
					freq *= 10
				signal.frequency = sanitize_frequency(freq, free = TRUE)

			var/set_source = clean_field(ret["source"], orig_source, orig_source_enc, "source", MAX_NAME_LEN)
			if(set_source != orig_source_enc)
				signal.data["realname"] = orig_source_enc
				signal.virt.name = set_source
			signal.data["name"] = set_source

			var/set_job = clean_field(ret["job"], orig_job, orig_job_enc, "job", MAX_NAME_LEN)
			signal.data["job"] = set_job
			signal.virt.job = set_job

			if("pass" in ret)
				signal.data["reject"] = !ret["pass"]

			signal.virt.verb_say = clean_field(ret["say"], orig_say, orig_say_enc, "say", 32)
			signal.virt.verb_ask = clean_field(ret["ask"], orig_ask, orig_ask_enc, "ask", 32)
			signal.virt.verb_yell = clean_field(ret["yell"], orig_yell, orig_yell_enc, "yell", 32)
			signal.virt.verb_exclaim = clean_field(ret["exclaim"], orig_exclaim, orig_exclaim_enc, "exclaim", 32)

			if(islist(ret["sector"]))
				var/list/valid_levels = list()
				for(var/lvl in ret["sector"])
					if(isnum(lvl))
						valid_levels += round(lvl)
				if(length(valid_levels))
					signal.levels = valid_levels

			if(islist(ret["filters"]))
				var/list/set_spans = ret["filters"]
				signal.data["spans"] = set_spans & GLOB.allowed_custom_spans
			else
				signal.data["spans"] = list()

			var/new_lang = istext(ret["language"]) ? GLOB.tcomms_languages_by_name[ret["language"]] : null
			if(new_lang && new_lang != old_lang && (old_lang in GLOB.allowed_translations))
				signal.language = new_lang
				var/datum/language/lang_instance = GLOB.language_datum_instances[new_lang]
				signal.data["language"] = lang_instance ? lang_instance.name : new_lang
		if("sleep")
			DREAMLUAU_KILL_SLEEPING_THREAD(state_id, 1)
			append_log("\[ERROR\] ", "process_signal() attempted to sleep.")
			holder.add_entry("process_signal() attempted to sleep.", "Execution Error")
		if("yield")
			if(isnum(result["index"]))
				DREAMLUAU_KILL_YIELDED_THREAD(state_id, result["index"])
			append_log("\[ERROR\] ", "process_signal() attempted to yield.")
			holder.add_entry("process_signal() attempted to yield.", "Execution Error")
		else
			var/msg = result["message"] || "Runtime error."
			append_log("\[ERROR\] ", msg)
			holder.add_entry(msg, "Execution Error")
#endif

/datum/tcomms_lua/proc/get_stats()
#ifndef DISABLE_DREAMLUAU
	if(!isnum(state_id))
		return null
	var/stats = DREAMLUAU_GET_STATE_STATS(state_id)
	return islist(stats) ? stats : null
#else
	return null
#endif

#ifndef DISABLE_DREAMLUAU
/proc/tcomms_clean_broadcast_text(raw_val, default_val, field_name, max_len, datum/tcomms_lua/runner, allow_num = FALSE)
	if(allow_num && isnum(raw_val))
		raw_val = "[raw_val]"
	if(!istext(raw_val) || !length(raw_val))
		return default_val
	raw_val = copytext_char(raw_val, 1, max_len + 1)
	if(isnotpretty(raw_val))
		var/log_message = "A telecomms Luau broadcast tripped the pretty filter on [runner.holder?.id || "server"] ([field_name]): \"[raw_val]\""
		message_admins(log_message)
		logger.Log(LOG_CATEGORY_NTSL, "[key_name(runner.holder)] [log_message] [loc_name(runner.holder)]")
		runner.append_log("\[FILTER\] ", "Blocked broadcast with disallowed text in [field_name].")
		return null
	return sanitize(raw_val)

/proc/tcomms_lua_broadcast(state_id, list/arguments)
	var/datum/tcomms_lua/runner = GLOB.tcomms_lua_states[state_id]
	if(!runner || QDELETED(runner.holder) || runner.dry_run)
		return 0
	if(runner.broadcasts_this_signal >= TCOMMS_LUA_MAX_BROADCASTS_PER_SIGNAL)
		return 0

	var/list/sig = LAZYACCESS(arguments, 1)
	if(!islist(sig))
		return 0

	var/obj/machinery/telecomms/server/server = runner.holder
	var/obj/item/radio/server/hradio = server.server_radio
	if(!hradio)
		return 0

	runner.broadcasts_this_signal++

	var/message = tcomms_clean_broadcast_text(sig["content"], "*beep*", "content", MAX_BROADCAST_LEN, runner, allow_num = TRUE)
	if(isnull(message))
		return 0
	var/source = tcomms_clean_broadcast_text(sig["source"], sanitize(uppertext(server.id)), "source", MAX_NAME_LEN, runner)
	if(isnull(source))
		return 0
	var/job = tcomms_clean_broadcast_text(sig["job"], "Unknown", "job", MAX_NAME_LEN, runner)
	if(isnull(job))
		return 0
	var/verb_say = tcomms_clean_broadcast_text(sig["say"], "says", "say", 32, runner)
	if(isnull(verb_say))
		return 0
	var/verb_ask = tcomms_clean_broadcast_text(sig["ask"], "asks", "ask", 32, runner)
	if(isnull(verb_ask))
		return 0
	var/verb_yell = tcomms_clean_broadcast_text(sig["yell"], "yells", "yell", 32, runner)
	if(isnull(verb_yell))
		return 0
	var/verb_exclaim = tcomms_clean_broadcast_text(sig["exclaim"], "exclaims", "exclaim", 32, runner)
	if(isnull(verb_exclaim))
		return 0

	var/freq = sig["freq"]
	if(istext(freq))
		freq = text2num(freq)
	if(!isnum(freq))
		freq = FREQ_COMMON
	if(findtext(num2text(freq), "."))
		freq *= 10
	freq = sanitize_frequency(freq, free = TRUE)

	var/language = (istext(sig["language"]) && GLOB.tcomms_languages_by_name[sig["language"]]) || /datum/language/common
	var/list/spans = islist(sig["filters"]) ? (sig["filters"] & GLOB.allowed_custom_spans) : list()

	var/atom/movable/virtualspeaker/virt = new
	virt.name = source
	virt.job = job
	virt.verb_say = verb_say
	virt.verb_ask = verb_ask
	virt.verb_exclaim = verb_exclaim
	virt.verb_yell = verb_yell

	var/datum/signal/subspace/vocal/newsign = new(hradio, freq, virt, language, message, spans, list(), list(server.z))
	newsign.data["mob"] = virt
	newsign.data["mobtype"] = /mob/living/carbon/human
	newsign.data["name"] = source
	newsign.data["realname"] = source
	newsign.data["uuid"] = source
	newsign.data["job"] = job
	newsign.data["compression"] = 0
	newsign.data["message"] = message
	newsign.data["spans"] = spans
	newsign.frequency = freq
	newsign.data["radio"] = hradio
	newsign.data["vmessage"] = message
	newsign.data["vname"] = source
	newsign.data["vmask"] = 0

	var/pass = server.relay_information(newsign, /obj/machinery/telecomms/hub)
	if(!pass)
		pass = server.relay_information(newsign, /obj/machinery/telecomms/broadcaster)
	return pass

/proc/tcomms_lua_remote_signal(state_id, list/arguments)
	SHOULD_NOT_SLEEP(TRUE)
	var/datum/tcomms_lua/runner = GLOB.tcomms_lua_states[state_id]
	if(!runner || QDELETED(runner.holder) || runner.dry_run)
		return

	var/obj/machinery/telecomms/server/server = runner.holder
	if(!COOLDOWN_FINISHED(server, signal_cooldown))
		return

	var/freq = LAZYACCESS(arguments, 1)
	var/code = LAZYACCESS(arguments, 2)
	if(isnull(freq))
		freq = FREQ_COMMON
	if(isnull(code))
		code = 30
	if(!isnum(freq) || !isnum(code))
		return

	COOLDOWN_START(server, signal_cooldown, 2 SECONDS)

	if(findtext(num2text(freq), "."))
		freq *= 10
	freq = sanitize_frequency(freq)
	code = clamp(round(code), 0, 100)

	var/datum/radio_frequency/connection = SSradio.return_frequency(freq)
	var/datum/signal/signal = new
	signal.source = server
	signal.data["code"] = code
	signal.data["message"] = "ACTIVATE"
	INVOKE_ASYNC(connection, TYPE_PROC_REF(/datum/radio_frequency, post_signal), server, signal)

	message_admins("Telecomms server \"[server.id]\" sent a signal command, triggered by comms Luau: [format_frequency(freq)]/[code]")

/proc/tcomms_lua_timestamp(state_id, list/arguments)
	SHOULD_NOT_SLEEP(TRUE)
	return gameTimestamp()

/proc/tcomms_lua_round_time(state_id, list/arguments)
	SHOULD_NOT_SLEEP(TRUE)
	return world.time
#endif

/datum/asset/json/tcomms_lua_definitions
	name = "tcomms_lua_definitions"

/datum/asset/json/tcomms_lua_definitions/generate()
	return list(
		"definitions" = list(
			file2text("lua/luau.d.luau"),
			file2text("lua/tcomms/tcomms.d.luau"),
		),
		"modules" = list(),
	)
