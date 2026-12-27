#define COLOR_MARTIX_BASE list( 1.00, 0.00, 0.00, 0.00,\
								0.00, 1.00, 0.00, 0.00,\
								0.00, 0.00, 1.00, 0.00,\
								0.00, 0.00, 0.00, 1.00,\
								0.00, 0.00, 0.00, 0.00)

/atom/proc/fade_matrix(time = 1 SECONDS, matrix = COLOR_MATRIX_GRAYSCALE)
	color = COLOR_MARTIX_BASE
	animate(src, color=matrix, time=time, easing=SINE_EASING)

/atom/proc/fade_from_matrix(time = 1 SECONDS, matrix = COLOR_MATRIX_GRAYSCALE)
	color = matrix
	animate(src, color=COLOR_MARTIX_BASE, time=time, easing=SINE_EASING)

//generalized version of lavadrakes Lavaswoop
/atom/proc/fading_leap_up()
	var/matrix/M = matrix()
	var/loop_count = 15
	while(loop_count > 0)
		loop_count--
		animate(src, transform = M, pixel_z = src.pixel_z + 12, alpha = src.alpha - 17, time = 1, loop = 1, easing = LINEAR_EASING)
		M.Scale(1.2,1.2)
		sleep(0.1 SECONDS)
	alpha = 0
	return TRUE

//inverse of above
/atom/proc/fading_leap_down()
	var/matrix/M = matrix()
	var/loop_count = 12
	M.Scale(15,15)
	while(loop_count > 0)
		loop_count--
		animate(src, transform = M, pixel_z = src.pixel_z - 12, alpha = src.alpha + 17, time = 1, loop = 1, easing = LINEAR_EASING)
		M.Scale(0.8,0.8)
		sleep(0.1 SECONDS)
	animate(src, transform = M, pixel_z = 0, alpha = 255, time = 1, loop = 1, easing = LINEAR_EASING)
	M.Scale(1,1)


/// 😰😰😰😰😰😰
///
/// Thanks for the super helpful comment, dwasint.
/// This is the slipping animation.
/atom/proc/bananeer(dir=null, total_time = 0.5 SECONDS, height = 16, stun_duration = 1 SECONDS)
	animate(src) // cleanse animations as funny as a ton of stacked flips would be it would be an eye sore

	if (total_time > stun_duration)
		total_time = stun_duration

	var/turn = 90
	if(isnull(dir))
		if(dir == EAST)
			turn = 90
		else if(dir == WEST)
			turn = -90
		else
			if(prob(50))
				turn = -90

	var/matrix/fall_transform = transform
	animate(src, transform = matrix(fall_transform, turn, MATRIX_ROTATE | MATRIX_MODIFY), time = total_time * 0.5, flags = ANIMATION_PARALLEL)

	// Overshoot the landing a tad
	animate(transform = matrix(fall_transform, 1.2, 0.7, MATRIX_SCALE), time = total_time * 0.125)
	animate(transform = fall_transform, time = total_time * 0.125)

	animate(pixel_y = height, time = total_time * 0.5, flags = ANIMATION_PARALLEL)
	animate(pixel_y = -4, time = total_time * 0.5)

	if(isliving(src))
		var/mob/living/living = src
		living.Knockdown(stun_duration)

	// Have to translate the getup transformation back to normal in case shifts were messed up by stuff like gigantism
	var/matrix/getup_transform = matrix(transform, -turn, MATRIX_ROTATE)
	animate(src, transform = matrix(getup_transform, -getup_transform.get_x_shift(), -getup_transform.get_y_shift(), MATRIX_TRANSLATE), time = 0.3 SECONDS, easing = LINEAR_EASING, flags = ANIMATION_PARALLEL)

#undef COLOR_MARTIX_BASE
#undef COLOR_MATRIX_GRAYSCALE


/atom/movable/proc/mods_send_them_to_hell(size = 1)
	ADD_TRAIT(src, TRAIT_IMMOBILIZED, ADMIN_TRAIT)

	var/matrix/matrix_one = matrix()
	matrix_one.Scale(0,0)

	var/list/created_hell = list()

	var/turf/our_turf = get_turf(src)
	var/list/turfs = CORNER_BLOCK_OFFSET(our_turf, 2+size, 2+size, -1, -1)

	for(var/turf/turf as anything in turfs)
		created_hell += new /obj/effect/hell(turf)

	animate(src, transform = matrix_one, time = 2 SECONDS)
	sleep(2 SECONDS)
	for(var/obj/effect/hell as anything in created_hell) ///probably some really smart way to animate this into the center point using its offset from the center and animates but eh
		qdel(hell)
	if(isliving(src))
		var/mob/living/living = src
		living.gib(FALSE)
	else
		qdel(src)

/obj/effect/hell
	icon = 'icons/turf/floors.dmi'
	icon_state = "lava"
	name = "Portal to Hell"
	plane = WALL_PLANE

/datum/smite/portal_to_hell
	name = "Portal to Hell"

/datum/smite/portal_to_hell/effect(client/user, mob/living/target)
	. = ..()
	target.mods_send_them_to_hell(1)
