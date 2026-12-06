/// The colors of vox markings. The marking sprites are dark, these colors get added to them.
/datum/color_palette/vox
	var/body_markings
	var/tail_markings

/datum/color_palette/vox/New()
	. = ..()
	// For vox made without preferences, like random spawns
	body_markings = "#[random_color()]"
	tail_markings = "#[random_color()]"

/datum/color_palette/vox/apply_prefs(datum/preferences/incoming)
	body_markings = incoming.read_preference(/datum/preference/color/vox_body_markings_color)
	tail_markings = incoming.read_preference(/datum/preference/color/vox_tail_markings_color)
