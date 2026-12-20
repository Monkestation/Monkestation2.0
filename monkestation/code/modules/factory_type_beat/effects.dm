/obj/effect/decal/cleanable/rubble
	name = "rubble"
	desc = "A pile of rubble."
	icon = 'monkestation/code/modules/factory_type_beat/icons/debris.dmi'
	icon_state = "rubble"
	mergeable_decal = FALSE
	beauty = -10
	plane = GAME_PLANE
	layer = GIB_LAYER
	clean_type = CLEAN_TYPE_HARD_DECAL
	is_mopped = FALSE

/obj/effect/decal/cleanable/rubble/Initialize(mapload)
	. = ..()
	flick("rubble_bounce", src)
	icon_state = "rubble"
	update_appearance(UPDATE_ICON_STATE)

/obj/effect/temp_visual/dust_cloud
	name = "dust"
	desc = "We're all like... dust... in the wind."
	icon_state = "light_dust_cloud"
	layer = ABOVE_MOB_LAYER
	plane = GAME_PLANE
	pixel_x = -4
	pixel_z = -4
	base_pixel_z = -4
	base_pixel_x = -4
	duration = 1 SECONDS
