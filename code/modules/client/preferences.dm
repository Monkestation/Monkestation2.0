GLOBAL_LIST_EMPTY(preferences_datums)

/datum/preferences
	var/client/parent
	/// The key of the parent client.
	var/parent_key
	/// The ckey of the parent client.
	var/parent_ckey
	/// The path to the general savefile for this datum
	var/path
	/// Whether or not we allow saving/loading. Used for guests, if they're enabled
	var/load_and_save = TRUE
	/// Ensures that we always load the last used save, QOL
	var/active_slot = 1
	/// The maximum number of slots we're allowed to contain
	var/max_save_slots = 20

	/// Bitflags for communications that are muted
	var/muted = NONE
	/// Last IP that this client has connected from
	var/last_ip
	/// Last CID that this client has connected from
	var/last_id

	/// Cached changelog size, to detect new changelogs since last join
	var/lastchangelog = ""

	/// List of ROLE_X that the client wants to be eligible for
	var/list/be_special = list() //Special role selection

	/// Custom keybindings. Map of keybind names to keyboard inputs.
	/// For example, by default would have "swap_hands" -> list("X")
	var/list/key_bindings = list()

	/// Cached list of keybindings, mapping keys to actions.
	/// For example, by default would have "X" -> list("swap_hands")
	var/list/key_bindings_by_key = list()

	var/toggles = TOGGLES_DEFAULT
	var/db_flags
	var/chat_toggles = TOGGLES_DEFAULT_CHAT
	var/ghost_form = "ghost"

	//character preferences
	var/slot_randomized //keeps track of round-to-round randomization of the character slot, prevents overwriting

	var/list/randomise = list()

	//Quirk list
	var/list/all_quirks = list()

	/// Our character's limb markings, in the same shape as /datum/dna/var/limb_markings
	var/list/limb_markings = list()

	/// Used to change which character the player will join as for this specific round
	/// not saved
	var/latejoin_overrride_character = 0

	/// Use `get_enabled_character_names()` instead
	/// not saved
	var/enabled_character_names = null

	/// Job preferences 2.0 - indexed by job title , no key or value implies never
	/// Points to either `job_preferences_character` or `job_preferences_overall`
	/// ["job title"] = priority
	var/list/job_preferences

	/// The enabled characters for `Character Filters` role selection mode
	/// [character slot number]
	var/list/enabled_characters = list()

	/// The default character for `Character Filters` role selection mode
	var/default_character = 1

	/// Job preferences for the active character
	/// ["job title"] = (int) priority
	var/alist/job_preferences_character = list()

	/// Overall job preferences for the `Character Filters` and `Simple` role selection modes
	/// ["job title"] = (int) priority
	var/alist/job_preferences_overall = list()

	/// The current window, PREFERENCE_TAB_* in [`code/__DEFINES/preferences.dm`]
	var/current_window = PREFERENCE_WINDOW_CHARACTERS
	var/starting_page = PREFERENCE_PAGE_CHARACTERS

	var/unlock_content = 0

	var/list/ignoring = list()

	var/list/exp = list()

	var/action_buttons_screen_locs = list()

	///Someone thought we were nice! We get a little heart in OOC until we join the server past the below time (we can keep it until the end of the round otherwise)
	var/hearted
	///If we have a hearted commendations, we honor it every time the player loads preferences until this time has been passed
	var/hearted_until
	///What outfit typepaths we've favorited in the SelectEquipment menu
	var/list/favorite_outfits = list()

	/// A preview of the current character
	var/atom/movable/screen/map_view/char_preview/character_preview_view

	/// A list of instantiated middleware
	var/list/datum/preference_middleware/middleware = list()

	/// The json savefile for this datum
	var/datum/json_savefile/savefile

	/// The savefile relating to character preferences, PREFERENCE_CHARACTER
	var/list/character_data

	/// A list of keys that have been updated since the last save.
	var/list/recently_updated_keys = list()

	/// A cache of preference entries to values.
	/// Used to avoid expensive READ_FILE every time a preference is retrieved.
	var/value_cache = list()

	/// If set to TRUE, will update character_profiles on the next ui_data tick.
	var/tainted_character_profiles = FALSE
	///have we finished loading
	var/loaded = FALSE

	/// Is the UI currently "locked" and can't be re-opened?
	var/locked = FALSE
	/// Timer ID of the "unlock timer"
	var/unlock_timer_id
	/// UI is waiting to open
	var/sleeping = FALSE

/datum/preferences/Destroy(force)
	acquire_lock()
	QDEL_NULL(character_preview_view)
	QDEL_LIST(middleware)
	value_cache = null
	return ..()

/datum/preferences/New(client/parent)
	src.parent = parent
	src.parent_key = parent?.key
	src.parent_ckey = parent?.ckey

	for (var/middleware_type in subtypesof(/datum/preference_middleware))
		middleware += new middleware_type(src)

	if(IS_CLIENT_OR_MOCK(parent))
		load_and_save = !is_guest_key(parent_key)
		load_path(parent_ckey)
		if(load_and_save && !fexists(path))
			try_savefile_type_migration()
		unlock_content = !!parent.IsByondMember() || is_admin(parent)
		// monke edit: more save slots
		//if(unlock_content)
		//	max_save_slots = 8
	else
		CRASH("attempted to create a preferences datum without a client or mock!")
	load_savefile()

	// give them default keybinds and update their movement keys
	key_bindings = deep_copy_list(GLOB.default_hotkeys)
	key_bindings_by_key = get_key_bindings_by_key(key_bindings)
	randomise = get_default_randomization()

	var/loaded_preferences_successfully = load_preferences()
	if(loaded_preferences_successfully)
		if(load_character())
			loaded = TRUE

	var/needs_save = FALSE
	for(var/channel in GLOB.used_sound_channels)
		if(isnull(channel_volume["[channel]"]))
			channel_volume["[channel]"] = 50
			needs_save = TRUE
	if(needs_save)
		save_preferences()

	//If we loaded prefs, we still want to make sure they have all sound channels, now that it's done we can safely early return.
	if(loaded)
		return
	//we couldn't load character data so just randomize the character appearance + name
	randomise_appearance_prefs() //let's create a random character then - rather than a fat, bald and naked man.
	if(parent)
		apply_all_client_preferences()
		parent.set_macros()

	if(!loaded_preferences_successfully)
		if(load_preferences())
			if(load_character())
				loaded = TRUE
				return
		message_admins("[parent]'s prefs failed to load twice! Their keybindings and tokens may have been lost please check on this.")
		save_preferences()
	save_character() //let's save this new random character so it doesn't keep generating new ones.
	loaded = TRUE

/datum/preferences/ui_interact(mob/user, datum/tgui/ui)
	// There used to be code here that readded the preview view if you "rejoined"
	// I'm making the assumption that ui close will be called whenever a user logs out, or loses a window
	// If this isn't the case, kill me and restore the code, thanks

	// We need IconForge and the assets to be ready before allowing the menu to open
	if(SSearly_assets.initialized != INITIALIZATION_INNEW_REGULAR)
		return

	if(locked)
		testing("Tried to open prefs UI while it was locked ([world.time])")
		return
	else if(!loaded)
		to_chat(user, span_warning("Your preferences haven't finished loading yet, wait a moment!"))
		return

	acquire_lock()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		character_preview_view = create_character_preview_view(user)
		ui = new(user, src, "PreferencesMenu")
		ui.set_autoupdate(FALSE)
		ui.open()
		character_preview_view.display_to(user, ui.window)
	release_lock()

/datum/preferences/ui_state(mob/user)
	return GLOB.always_state

// Without this, a hacker would be able to edit other people's preferences if
// they had the ref to Topic to.
/datum/preferences/ui_status(mob/user, datum/ui_state/state)
	return user.client == parent ? UI_INTERACTIVE : UI_CLOSE

/datum/preferences/ui_data(mob/user)
	var/list/data = list()

	if (tainted_character_profiles)
		data["character_profiles"] = create_character_profiles()
		tainted_character_profiles = FALSE

	data["character_preferences"] = compile_character_preferences(user)

	data["active_slot"] = active_slot
	data["show_job_clothes"] = character_preview_view?.show_job_clothes

	for (var/datum/preference_middleware/preference_middleware as anything in middleware)
		data += preference_middleware.get_ui_data(user)

	if (current_window == PREFERENCE_WINDOW_GAME_PREFERENCES)
		var/list/channels = list()
		for(var/channel in GLOB.used_sound_channels)
			var/list/channel_info = get_channel_info(channel)
			channels += list(list(
				"num" = channel,
				"name" = channel_info[1],
				"desc" = channel_info[2],
				"volume" = channel_volume["[channel]"]
			))
		data["channels"] = channels

	return data

/datum/preferences/proc/open_window(starting_page, user=usr, sleep_time=0)
	if (starting_page == PREFERENCE_PAGE_CHARACTERS)
		src.current_window = PREFERENCE_WINDOW_CHARACTERS
	else
		src.current_window = PREFERENCE_WINDOW_GAME_PREFERENCES
		src.starting_page = starting_page
	if (sleeping)
		return
	if (unlock_timer_id)
		sleep_time += timeleft(unlock_timer_id)
	if (sleep_time)
		sleeping = TRUE
		sleep(sleep_time)
		sleeping = FALSE
	update_static_data(user)
	ui_interact(user)

/datum/preferences/ui_static_data(mob/user)
	var/list/data = list()

	data["character_profiles"] = create_character_profiles()

	data["character_preview_view"] = character_preview_view.assigned_map
	data["overflow_role"] = SSjob.GetJobType(SSjob.overflow_role).title
	data["window"] = current_window
	data["starting_page"] = starting_page

	data["content_unlocked"] = unlock_content

	for (var/datum/preference_middleware/preference_middleware as anything in middleware)
		data += preference_middleware.get_ui_static_data(user)

	return data

/datum/preferences/ui_assets(mob/user)
	var/list/assets = list(
		get_asset_datum(/datum/asset/spritesheet_batched/preferences),
		get_asset_datum(/datum/asset/json/preferences),
	)

	for (var/datum/preference_middleware/preference_middleware as anything in middleware)
		assets += preference_middleware.get_ui_assets()

	return assets

/datum/preferences/proc/set_channel_volume(channel, vol)
	parent.mob.update_media_volume(channel)
	SSsound_tokens.clients_needing_update[parent] = TRUE // tokens aren't in SoundQuery() with a real volume, let them redo it

	//we gotta take into account existing sounds repeating/waiting, otherwise we completely wipe looping sounds (such as whitenoise).
	for(var/sound/S in parent.SoundQuery())
		//master channel affects all others.
		if((channel != CHANNEL_MASTER_VOLUME) && (S.channel != channel))
			continue
		var/sound/new_sound = sound(
			null,
			repeat = S.repeat,
			wait = S.wait,
			channel = S.channel,
			volume = calculate_mixed_volume(parent, S.volume, S.channel),
		)
		new_sound.status = SOUND_UPDATE
		SEND_SOUND(parent.mob, new_sound)

/datum/preferences/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if (.)
		return

	switch (action)
		if ("try_fix_preview")
			ui.close()
			INVOKE_ASYNC(src, PROC_REF(open_window), PREFERENCE_PAGE_CHARACTERS, usr, 0.1 SECONDS)
			return FALSE

		if ("open_character")
			if (locked || current_window == PREFERENCE_WINDOW_CHARACTERS)
				return FALSE
			acquire_lock()
			release_lock() // Prevents this function from being used again for 0.5s
			current_window = PREFERENCE_WINDOW_CHARACTERS
			update_static_data(usr)
			return TRUE

		if ("open_game")
			if (locked || current_window == PREFERENCE_WINDOW_GAME_PREFERENCES)
				return FALSE
			acquire_lock()
			release_lock() // Prevents this function from being used again for 0.5s
			current_window = PREFERENCE_WINDOW_GAME_PREFERENCES
			update_static_data(usr)
			return TRUE

		if ("volume")
			var/channel = text2num(params["channel"])
			var/volume = text2num(params["volume"])
			if(isnull(channel))
				return FALSE
			channel_volume["[channel]"] = volume
			save_preferences()
			var/static/list/instrument_channels = list(
				CHANNEL_INSTRUMENTS,
				CHANNEL_INSTRUMENTS_ROBOT,
			)
			if(!(channel in GLOB.proxy_sound_channels)) //if its a proxy we are just wasting time
				set_channel_volume(channel, volume)

			else if((channel in instrument_channels))
				var/datum/song/holder_song = new
				for(var/used_channel in holder_song.channels_playing)
					set_channel_volume(used_channel, volume)
			return TRUE

		if ("set_character_enabled")
			set_character_enabled(sanitize_integer(params["slot"], 1, max_save_slots, default_character), params["enabled"] != FALSE)
			return TRUE
		if ("change_slot")
			// Save existing character
			save_character()
			// SAFETY: `switch_to_slot` performs sanitization on the slot number
			switch_to_slot(params["slot"])
			return TRUE
		if ("remove_current_slot")
			remove_current_slot()
			return TRUE
		if ("rotate")
			character_preview_view.dir = turn(character_preview_view.dir, -90)

			return TRUE
		if ("refresh_preview")
			// pages make their map control whenever they mount, which can be after the view was already sent, and byond then draws it tiny
			if(!(WEAKREF(parent) in character_preview_view.viewers_to_huds))
				return FALSE
			character_preview_view.hide_from_client(parent)
			character_preview_view.display_to_client(parent)
			return FALSE
		if ("toggle_preview_clothes")
			character_preview_view.show_job_clothes = !character_preview_view.show_job_clothes
			character_preview_view.update_body()
			return TRUE
		if ("set_preference")
			var/requested_preference_key = params["preference"]
			var/value = params["value"]

			for (var/datum/preference_middleware/preference_middleware as anything in middleware)
				if (preference_middleware.pre_set_preference(usr, requested_preference_key, value))
					return TRUE

			var/datum/preference/requested_preference = GLOB.preference_entries_by_key[requested_preference_key]
			if (isnull(requested_preference))
				return FALSE

			// SAFETY: `update_preference` performs validation checks
			if (!update_preference(requested_preference, value))
				return FALSE

			if (istype(requested_preference, /datum/preference/name))
				tainted_character_profiles = TRUE
				enabled_character_names = null

			for(var/datum/preference_middleware/preference_middleware as anything in middleware)
				preference_middleware.post_set_preference(ui.user, requested_preference_key, value)
			return TRUE

		if ("open_store")
			if(parent.open_store_ui)
				parent.open_store_ui.ui_interact(usr)
			else
				var/datum/store_manager/tgui = new(usr)
				tgui.ui_interact(usr)
			return TRUE

		if ("set_color_preference")
			var/requested_preference_key = params["preference"]

			var/datum/preference/requested_preference = GLOB.preference_entries_by_key[requested_preference_key]
			if (isnull(requested_preference))
				return FALSE

			if (!istype(requested_preference, /datum/preference/color))
				return FALSE

			var/default_value = read_preference(requested_preference.type)

			// Yielding
			var/new_color = tgui_color_picker(
				usr,
				"Select new color",
				null,
				default_value || COLOR_WHITE,
			)

			if (!new_color && !requested_preference.allows_nulls)
				return FALSE

			if (!update_preference(requested_preference, new_color))
				return FALSE

			return TRUE

	for (var/datum/preference_middleware/preference_middleware as anything in middleware)
		var/delegation = preference_middleware.action_delegations[action]
		if (!isnull(delegation))
			return call(preference_middleware, delegation)(params, usr)

	return FALSE

/datum/preferences/ui_close(mob/user)
	testing("Closing preferences UI ([world.time])")
	acquire_lock()
	save_character()
	save_preferences()
	QDEL_NULL(character_preview_view)
	release_lock()

/datum/preferences/Topic(href, list/href_list)
	. = ..()
	if (.)
		return

	if (href_list["open_keybindings"])
		open_window(PREFERENCE_PAGE_KEYBINDINGS)
		return TRUE

/datum/preferences/proc/acquire_lock()
	locked = TRUE
	if(unlock_timer_id)
		deltimer(unlock_timer_id)
		unlock_timer_id = null
	testing("Preferences UI locked ([world.time])")

/datum/preferences/proc/release_lock(after = 0.5 SECONDS)
	if(locked && !QDELETED(src))
		unlock_timer_id = addtimer(CALLBACK(src, PROC_REF(finish_unlock)), after, TIMER_UNIQUE | TIMER_OVERRIDE | TIMER_STOPPABLE)
		testing("About to unlock preferences UI ([world.time])")

/datum/preferences/proc/finish_unlock()
	locked = FALSE
	unlock_timer_id = null
	testing("Preferences UI unlocked ([world.time])")

/datum/preferences/proc/create_character_preview_view(mob/user)
	character_preview_view = new(null, src)
	character_preview_view.generate_view("character_preview_[REF(character_preview_view)]")
	character_preview_view.update_body()

	return character_preview_view

/datum/preferences/proc/compile_character_preferences(mob/user)
	var/list/preferences = list()

	for (var/datum/preference/preference as anything in get_preferences_in_priority_order())
		if (!preference.is_accessible(src))
			continue

		LAZYINITLIST(preferences[preference.category])

		var/value = read_preference(preference.type)
		var/data = preference.compile_ui_data(user, value)

		preferences[preference.category][preference.savefile_key] = data

	for (var/datum/preference_middleware/preference_middleware as anything in middleware)
		var/list/append_character_preferences = preference_middleware.get_character_preferences(user)
		if (isnull(append_character_preferences))
			continue

		for (var/category in append_character_preferences)
			if (category in preferences)
				preferences[category] += append_character_preferences[category]
			else
				preferences[category] = append_character_preferences[category]

	return preferences

/// Applies all PREFERENCE_PLAYER preferences
/datum/preferences/proc/apply_all_client_preferences()
	for (var/datum/preference/preference as anything in get_preferences_in_priority_order())
		if (preference.savefile_identifier != PREFERENCE_PLAYER)
			continue

		value_cache -= preference.type
		if(QDELETED(parent))
			return
		preference.apply_to_client(parent, read_preference(preference.type))

/// A preview of a character for use in the preferences menu
/atom/movable/screen/map_view/char_preview
	name = "character_preview"
	icon = 'icons/hud/screen_gen64x32.dmi'
	bound_height = 64

	/// The body that is displayed
	var/mob/living/carbon/human/dummy/extra_tall/body
	/// The preferences this refers to
	var/datum/preferences/preferences
	/// Whether we show current job clothes and loadout, or just the body
	var/show_job_clothes = TRUE

/atom/movable/screen/map_view/char_preview/Initialize(mapload, datum/preferences/preferences)
	. = ..()
	src.preferences = preferences

/atom/movable/screen/map_view/char_preview/Destroy()
	QDEL_NULL(body)
	if(preferences?.character_preview_view == src)
		preferences.character_preview_view = null
	preferences = null
	return ..()

/// Updates the currently displayed body
/atom/movable/screen/map_view/char_preview/proc/update_body()
	if(QDELETED(src))
		return
	if (isnull(body))
		create_body()
	else
		body.wipe_state()

	appearance = preferences.render_new_preview_appearance(body, show_job_clothes)

/atom/movable/screen/map_view/char_preview/proc/create_body()
	if(QDELETED(src))
		return
	QDEL_NULL(body)
	body = new


/datum/preferences/proc/get_character_name(slot)
	// It won't be updated in the savefile yet, so just read the name directly
	if (slot == active_slot)
		return read_preference(/datum/preference/name/real_name)

	var/tree_key = "character[slot]"
	var/save_data = savefile.get_entry(tree_key)
	return save_data?["real_name"]

/datum/preferences/proc/create_character_profiles()
	var/list/profiles = list()

	for (var/index in 1 to max_save_slots)
		var/name = get_character_name(index)
		if (isnull(name))
			profiles += null
			continue

		profiles += name

	return profiles

/datum/preferences/proc/set_job_preference_level(datum/job/job, level, job_prefs_type)
	if (!job)
		return FALSE

	var/list/job_prefs
	if (job_prefs_type == JOB_PREFS_OVERALL)
		job_prefs = job_preferences_overall
	if (job_prefs_type == JOB_PREFS_CHARACTER)
		job_prefs = job_preferences_character

	if (level == JP_HIGH)
		var/datum/job/overflow_role = SSjob.overflow_role
		var/overflow_role_title = initial(overflow_role.title)

		for(var/other_job in job_prefs)
			if(job_prefs[other_job] == JP_HIGH)
				// Overflow role needs to go to NEVER, not medium!
				if(other_job == overflow_role_title)
					job_prefs[other_job] = null
				else
					job_prefs[other_job] = JP_MEDIUM

	if(level == null)
		job_prefs -= job.title
	else
		job_prefs[job.title] = level

	return TRUE

/datum/preferences/proc/GetHighestJobPreference()
	for(var/job in job_preferences)
		if(job_preferences[job] == JP_HIGH)
			return job

/datum/preferences/proc/get_enabled_character_names()
	if (!isnull(enabled_character_names))
		return enabled_character_names

	if (latejoin_overrride_character != 0)
		return get_character_name(latejoin_overrride_character) + " (via override)"

	var/mode = read_preference(/datum/preference/choiced/character_role_select_mode)
	if (mode == CHARACTER_ROLE_MODE_SIMPLE || mode == CHARACTER_ROLE_MODE_PER_CHAR)
		return read_preference(/datum/preference/name/real_name)

	enabled_character_names = ""

	for (var/i in 1 to length(enabled_characters))
		var/name = get_character_name(enabled_characters[i])

		if (!isnull(name))
			if (i == 1)
				enabled_character_names = name
			else if (i == length(enabled_characters))
				enabled_character_names += " or [name]"
			else
				enabled_character_names += ", [name]"

	enabled_character_names += " (default: [get_character_name(default_character)])"

	return enabled_character_names

/datum/preferences/proc/set_character_enabled(slot, enable)
	enabled_character_names = null
	enabled_characters.RemoveAll(slot)
	if (enable)
		if (isnull(savefile.get_entry("character[slot]")))
			return FALSE
		enabled_characters.Add(slot)
		sort_list(enabled_characters)
	return TRUE

/datum/preferences/proc/pick_character_for_job(datum/job/job)
	if (latejoin_overrride_character != 0)
		if (latejoin_overrride_character != active_slot)
			save_character()
			switch_to_slot(latejoin_overrride_character)
		return

	var/mode = read_preference(/datum/preference/choiced/character_role_select_mode)
	if (mode == CHARACTER_ROLE_MODE_SIMPLE || mode == CHARACTER_ROLE_MODE_PER_CHAR)
		return

	var/chosen = default_character
	for (var/character_slot in shuffle(enabled_characters))
		// It won't be updated in the savefile yet, so just read the name directly
		if (character_slot == active_slot)
			if (!isnull(job_preferences_character[job.title]))
				return

		var/tree_key = "character[character_slot]"
		var/save_data = savefile.get_entry(tree_key)
		var/job_prefs = save_data?["job_preferences"]
		if (islist(job_prefs) && !isnull(job_prefs[job.title]))
			chosen = character_slot
			break

	save_character()
	switch_to_slot(chosen)

/datum/preferences/proc/GetQuirkBalance()
	var/bal = CONFIG_GET(number/default_quirk_points)
	for(var/V in all_quirks)
		var/datum/quirk/T = SSquirks.quirks[V]
		bal -= initial(T.value)
	return bal

/datum/preferences/proc/GetPositiveQuirkCount()
	. = 0
	for(var/q in all_quirks)
		if(SSquirks.quirk_points[q] > 0)
			.++

/datum/preferences/proc/validate_quirks()
	var/datum/species/species_type = read_preference(/datum/preference/choiced/species)
	var/list/quirks_removed
	for(var/quirk_name in all_quirks)
		var/quirk_path = SSquirks.quirks[quirk_name]
		var/datum/quirk/quirk_prototype = SSquirks.quirk_prototypes[quirk_path]
		if(!quirk_prototype.is_species_appropriate(species_type))
			all_quirks -= quirk_name
			LAZYADD(quirks_removed, quirk_name)
	var/list/feedback
	if(LAZYLEN(quirks_removed))
		LAZYADD(feedback, "The following quirks are incompatible with your species:")
		LAZYADD(feedback, quirks_removed)
	if(GetQuirkBalance() < 0)
		LAZYADD(feedback, "Your quirks have been reset.")
		all_quirks = list()
	if(LAZYLEN(feedback))
		to_chat(parent, boxed_message(span_greentext(feedback.Join("\n"))))

/// Sanitizes the preferences, applies the randomization prefs, and then applies the preference to the human mob.
/datum/preferences/proc/safe_transfer_prefs_to(mob/living/carbon/human/character, icon_updates = TRUE, is_antag = FALSE)
	apply_character_randomization_prefs(is_antag)
	apply_prefs_to(character, icon_updates)

/// Applies the given preferences to a human mob.
/datum/preferences/proc/apply_prefs_to(mob/living/carbon/human/character, icon_updates = TRUE)
	character.dna.features = list()
	character.dna.apply_color_palettes(src)

	var/species_type = read_preference(/datum/preference/choiced/species)
	var/datum/species/species = new species_type
	for (var/datum/preference/preference as anything in get_preferences_in_priority_order())
		if (preference.savefile_identifier != PREFERENCE_CHARACTER)
			continue
		if(preference.relevant_inherent_trait && !(preference.relevant_inherent_trait in species.inherent_traits))
			continue
		preference.apply_to_human(character, read_preference(preference.type))

	character.dna.real_name = character.real_name
	character.dna.limb_markings = deep_copy_list(limb_markings)

	if(icon_updates)
		character.icon_render_keys = list()
		character.update_body(is_creating = TRUE)


/// Returns whether the parent mob should have the random hardcore settings enabled. Assumes it has a mind.
/datum/preferences/proc/should_be_random_hardcore(datum/job/job, datum/mind/mind)
	if(!read_preference(/datum/preference/toggle/random_hardcore))
		return FALSE
	if(job.departments_bitflags & DEPARTMENT_BITFLAG_COMMAND) //No command staff
		return FALSE
	for(var/datum/antagonist/antag as anything in mind.antag_datums)
		if(antag.get_team()) //No team antags
			return FALSE
	return TRUE

/// Inverts the key_bindings list such that it can be used for key_bindings_by_key
/datum/preferences/proc/get_key_bindings_by_key(list/key_bindings)
	var/list/output = list()

	for (var/action in key_bindings)
		for (var/key in key_bindings[action])
			LAZYADD(output[key], action)

	return output

/// Returns the default `randomise` variable ouptut
/datum/preferences/proc/get_default_randomization()
	var/list/default_randomization = list()

	for (var/preference_key in GLOB.preference_entries_by_key)
		var/datum/preference/preference = GLOB.preference_entries_by_key[preference_key]
		if (preference.is_randomizable() && preference.randomize_by_default)
			default_randomization[preference_key] = RANDOM_ENABLED

	return default_randomization

/datum/preferences/proc/pick_character_tgui_list(current_slot_num, title)
	var/list/characters = create_character_profiles()
	var/list/options = list()
	var/current_slot

	for(var/i = 1 to length(characters))
		var/name = characters[i]
		if (isnull(name))
			continue

		if(current_slot_num == i)
			current_slot = name

		options[name] = i

	if(!length(options))
		to_chat(parent, span_warning("You have no characters."))
		return

	var/choice = tgui_input_list(parent, "Select a character slot", title, options, current_slot)

	if(!choice)
		return

	to_chat(parent, span_notice("Selected character '[choice]'"))
	return options[choice]

GAME_VERB_DESC(/client, change_character_slot, "Change Character Slot", "Changes the active character slot. This is no different than clicking the preferred character slot in the Character Setup menu.", "OOC")

	if (prefs.read_preference(/datum/preference/choiced/character_role_select_mode) != CHARACTER_ROLE_MODE_SIMPLE)
		return prefs.tmp_change_character_slot()

	var/choice = prefs.pick_character_tgui_list(prefs.active_slot, "Change Character Slot")
	if(choice)
		prefs.save_character()
		prefs.switch_to_slot(choice)

/datum/preferences/proc/tmp_change_character_slot()
	var/choice = pick_character_tgui_list(latejoin_overrride_character, "Set Override Character")
	if(choice)
		latejoin_overrride_character = choice
		enabled_character_names = null

/datum/preferences/proc/set_default_character()
	var/choice = pick_character_tgui_list(latejoin_overrride_character, "Change Default Character")
	if(choice)
		default_character = choice
		enabled_character_names = null
