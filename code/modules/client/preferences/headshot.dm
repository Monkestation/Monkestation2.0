GLOBAL_VAR(admin_approving_headshot)
GLOBAL_LIST_INIT(pending_headshots, list())
GLOBAL_LIST_INIT(headshot_submission_cooldowns, list())
#define APPROVED_HEADSHOTS_FILE "data/approved_headshots.json"
#define HEADSHOT_SUBMISSION_COOLDOWN (20 SECONDS)
GLOBAL_LIST_INIT(approved_headshots, load_approved_headshots())

/proc/load_approved_headshots()
	. = list()
	if(fexists(APPROVED_HEADSHOTS_FILE))
		var/raw_json = file2text(APPROVED_HEADSHOTS_FILE)
		if(length(raw_json))
			var/list/loaded = json_decode(raw_json)
			if(islist(loaded))
				. = loaded

/proc/cache_approved_headshot(url)
	if(GLOB.approved_headshots[url])
		return
	GLOB.approved_headshots[url] = TRUE
	rustg_file_write(json_encode(GLOB.approved_headshots), APPROVED_HEADSHOTS_FILE)

/datum/preference/text/headshot
	category = PREFERENCE_CATEGORY_SECONDARY_FEATURES
	savefile_identifier = PREFERENCE_CHARACTER
	savefile_key = "headshot"
	maximum_value_length = MAX_MESSAGE_LEN
	should_update_preview = FALSE
	can_randomize = FALSE

/datum/preference/text/headshot/apply_to_human(mob/living/carbon/human/target, value, datum/preferences/preferences)
	target.dna.features[FEATURE_HEADSHOT] = value

/datum/preference/text/headshot/is_valid(value)
	if(!..())
		return FALSE

	if(!length(value))
		return TRUE

	var/configured_pattern = CONFIG_GET(string/headshot_link_regex)
	if(!configured_pattern)
		return FALSE

	var/static/regex/compiled_link_regex
	var/static/compiled_pattern
	if(compiled_pattern != configured_pattern)
		compiled_link_regex = regex(configured_pattern, "i")
		compiled_pattern = configured_pattern

	if(!compiled_link_regex.Find(value))
		to_chat(usr, span_warning("Please enter a direct HTTPS image URL from a configured host (Default: Catbox, Imgbox, Gyazo, Lensdump), ending in JPG, PNG, JPEG, or WebP"))
		return FALSE

	if(usr)
		if(GLOB.approved_headshots[value] || GLOB.admin_approving_headshot == value)
			return TRUE

		var/client/submitting_client = usr.client
		var/submitting_slot = submitting_client?.prefs?.active_slot
		if(GLOB.pending_headshots[value])
			return FALSE
		var/next_submission = GLOB.headshot_submission_cooldowns[usr.ckey]
		if(next_submission && world.time < next_submission)
			to_chat(usr, span_warning("Please wait before submitting another headshot for approval."))
			return FALSE

		GLOB.pending_headshots[value] = list(
			"ckey" = usr.ckey,
			"slot" = submitting_slot,
		)
		GLOB.headshot_submission_cooldowns[usr.ckey] = world.time + HEADSHOT_SUBMISSION_COOLDOWN

		logger.Log(LOG_CATEGORY_HEADSHOT, "\[[time2text(world.realtime,"YYYY-MM-DD hh:mm:ss")]\] [key_name(usr)] submitted a new headshot for approval: [value]")

		message_admins("[ADMIN_LOOKUPFLW(usr)] submitted a headshot: <a href='[value]' target='_blank'>[value]</a> | <a href='byond://?src=[REF(src)];approve_headshot=[usr.ckey];slot=[submitting_slot];url=[url_encode(value)]'>\[Approve]</a>")
		to_chat(usr, span_notice("Your headshot has been submitted and is pending administrator approval."))

	return FALSE

/datum/preference/text/headshot/deserialize(input, datum/preferences/preferences)
	. = ..(input, preferences)

	if(!.)
		return

	var/configured_pattern = CONFIG_GET(string/headshot_link_regex)
	if(!configured_pattern)
		return ""

	var/static/regex/compiled_link_regex
	var/static/compiled_pattern
	if(compiled_pattern != configured_pattern)
		compiled_link_regex = regex(configured_pattern, "i")
		compiled_pattern = configured_pattern

	if(!compiled_link_regex.Find(.))
		return ""

/datum/preference/text/headshot/Topic(href, href_list)
	. = ..()
	if(.)
		return

	if(href_list["approve_headshot"])
		approve_headshot(href_list["approve_headshot"], text2num(href_list["slot"]), url_decode(href_list["url"]))

/datum/preference/text/headshot/proc/approve_headshot(target_ckey, target_slot, approved_url)
	if(!check_rights(R_ADMIN))
		return FALSE

	var/list/submission = GLOB.pending_headshots[approved_url]
	if(!submission || submission["ckey"] != target_ckey || submission["slot"] != target_slot)
		return FALSE

	var/client/target_client = GLOB.directory[target_ckey]
	if(!target_client || !target_client.prefs)
		to_chat(usr, span_warning("Could not find active client preferences for ckey: [target_ckey]"))
		return FALSE
	if(!target_slot || target_slot < 1 || target_slot > target_client.prefs.max_save_slots)
		return FALSE

	if(target_slot == target_client.prefs.active_slot)
		target_client.prefs.save_character()

	var/save_key = "character[target_slot]"
	var/list/target_data = target_client.prefs.savefile.get_entry(save_key)
	if(!target_data)
		target_data = list()
		target_client.prefs.savefile.set_entry(save_key, target_data)

	GLOB.admin_approving_headshot = approved_url
	var/write_success = write(target_data, approved_url)
	GLOB.admin_approving_headshot = null
	if(!write_success)
		to_chat(usr, span_warning("Could not save the approved headshot to character slot [target_slot]"))
		return FALSE

	target_client.prefs.savefile.save()
	if(target_slot == target_client.prefs.active_slot)
		target_client.prefs.value_cache[type] = approved_url
		target_client.prefs.recently_updated_keys -= type

	GLOB.pending_headshots -= approved_url
	cache_approved_headshot(approved_url)

	to_chat(target_client, span_notice("Your headshot has been approved by an administrator!"))
	message_admins("[key_name_admin(usr)] approved the headshot for [target_ckey]: [approved_url]")
	logger.Log(LOG_CATEGORY_HEADSHOT, "\[[time2text(world.realtime,"YYYY-MM-DD hh:mm:ss")]\] [key_name(usr)] approved headshot for [target_ckey] to: [approved_url]")
	return TRUE

ADMIN_VERB(pending_headshots_panel, R_ADMIN, FALSE, "Pending Headshots", "Review submitted headshots awaiting approval", ADMIN_CATEGORY_MAIN)
	var/datum/pending_headshots_panel/panel = new()
	panel.ui_interact(user.mob)

/datum/pending_headshots_panel/ui_state(mob/user)
	return ADMIN_STATE(R_ADMIN)

/datum/pending_headshots_panel/ui_close(mob/user)
	qdel(src)

/datum/pending_headshots_panel/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PendingHeadshots")
		ui.open()

/datum/pending_headshots_panel/ui_data(mob/user)
	. = list()
	.["headshots"] = list()
	for(var/pending_url in GLOB.pending_headshots)
		var/list/submission = GLOB.pending_headshots[pending_url]
		.["headshots"] += list(list(
			"url" = pending_url,
			"ckey" = submission["ckey"],
			"slot" = submission["slot"],
		))

/datum/pending_headshots_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(!check_rights(R_ADMIN))
		return

	if(action == "approve")
		var/approved_url = params["url"]
		var/list/submission = GLOB.pending_headshots[approved_url]
		if(!submission)
			return FALSE
		var/datum/preference/text/headshot/headshot_preference = GLOB.preference_entries[/datum/preference/text/headshot]
		return headshot_preference.approve_headshot(submission["ckey"], submission["slot"], approved_url)

/datum/preference/toggle/see_headshots
	category = PREFERENCE_CATEGORY_GAME_PREFERENCES
	savefile_key = "see_headshots"
	savefile_identifier = PREFERENCE_PLAYER
	default_value = TRUE

#undef APPROVED_HEADSHOTS_FILE
#undef HEADSHOT_SUBMISSION_COOLDOWN
