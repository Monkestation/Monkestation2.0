/obj/effect/distortion/mimic_distortion
	icon = 'icons/effects/mimic_displacement.dmi'
	icon_state = "distortion.1"
	size = 5

	var/atom/movable/displacement_target
	var/duration = 0.6 SECONDS
	var/frame_count = 6
	var/deletion_timer_id

/obj/effect/distortion/mimic_distortion/Initialize(mapload, atom/movable/target, displacement_size = 5)
	. = ..()

	if(QDELETED(target))
		return INITIALIZE_HINT_QDEL

	displacement_target = target
	size = displacement_size

	displacement_target.vis_contents += src
	displacement_target.add_filter(
		"mimic_displacement",
		5,
		displacement_map_filter(
			render_source = render_target,
			size = size,
		),
	)
	RegisterSignal(displacement_target, COMSIG_QDELETING, PROC_REF(on_target_deleted))

	for(var/i in 2 to frame_count)
		animate(src, time = 1, icon_state = "distortion.[i]", flags = ANIMATION_CONTINUE)

	deletion_timer_id = QDEL_IN_STOPPABLE(src, duration)

/obj/effect/distortion/mimic_distortion/Destroy()
	deltimer(deletion_timer_id)

	if(displacement_target)
		UnregisterSignal(displacement_target, COMSIG_QDELETING)

		if(!QDELETED(displacement_target))
			displacement_target.remove_filter("mimic_displacement")
			displacement_target.vis_contents -= src

	displacement_target = null
	return ..()

/obj/effect/distortion/mimic_distortion/proc/on_target_deleted(datum/source)
	SIGNAL_HANDLER

	qdel(src)
