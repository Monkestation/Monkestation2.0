/// Component attached to a living mob currently riding along a powered Candela network
/datum/component/candela_zipline_rider
	dupe_mode = COMPONENT_DUPE_UNIQUE
	/// Node we departed from for the current segment
	var/datum/component/candela_node/from_node
	/// Node we are currently traveling toward
	var/datum/component/candela_node/to_node
	/// Network we are riding on
	var/datum/mining_beacon_network/network
	/// Ordered turfs along the current segment (from_node -> to_node)
	var/list/turf/segment_turfs
	/// Next index into segment_turfs to step onto
	var/segment_index = 1
	/// Cached tile coordinates for perpendicular beam alignment
	var/from_x = 0
	var/from_y = 0
	var/to_x = 0
	var/to_y = 0
	var/seg_len_sq = 1
	/// Last movement direction pressed by the rider for steering at junctions
	var/desired_dir = NONE
	/// Active SSmovement loop driving our steps with lag-adjusted gliding
	var/datum/move_loop/candela_zipline/move_loop
	/// Expected current turf so external teleports dismount cleanly
	var/turf/expected_turf
	/// Hand-occupying grip item for carbon riders (dropping it dismounts)
	var/obj/item/candela_zipline_grip/grip
	/// Movables currently being towed behind us in a pull/conga chain (movable -> TRUE)
	var/list/atom/movable/conga_followers = list()
	/// Last beam-center pixel_x/y per rider/follower so each trailer mirrors the exact turn ahead of it
	var/list/last_perp_x = list()
	var/list/last_perp_y = list()

/datum/component/candela_zipline_rider/Initialize(datum/component/candela_node/start_node, datum/component/candela_node/target_node)
	if(!isliving(parent) || QDELETED(start_node) || QDELETED(target_node) || !start_node.network)
		return COMPONENT_INCOMPATIBLE

	network = start_node.network
	if(!(network.powered & CANDELA_NETWORK_POWERED))
		return COMPONENT_INCOMPATIBLE

	var/mob/living/rider = parent
	if(iscarbon(rider))
		grip = new(rider)
		if(!rider.put_in_hands(grip))
			QDEL_NULL(grip)
			rider.balloon_alert(rider, "need a free hand!")
			return COMPONENT_INCOMPATIBLE
		RegisterSignals(grip, list(COMSIG_ITEM_DROPPED, COMSIG_QDELETING), PROC_REF(on_grip_lost))

	rider.buckled?.unbuckle_mob(rider, force = TRUE)

	var/turf/start_turf = get_turf(start_node.parent)
	if(!start_turf)
		return COMPONENT_INCOMPATIBLE

	rider.add_traits(list(TRAIT_MOVE_FLYING, TRAIT_NO_FLOATING_ANIM), REF(src))
	rider.add_shared_particles(/particles/candela_zipline)
	var/start_off_x = clamp(round(start_node.connection_pixel_x || 0, 1), -24, 24)
	var/start_off_y = clamp(round((start_node.connection_pixel_y || 0) - 6, 1), -24, 36)
	if(rider.loc != start_turf)
		var/turf/old_rider_turf = get_turf(rider)
		var/list/atom/movable/init_chain = collect_pull_chain(rider, old_rider_turf.z)
		var/init_delay = get_base_step_delay()
		move_with_buckled(rider, start_turf, get_dir(old_rider_turf, start_turf), start_off_x, start_off_y, init_delay, SSmovement.visual_delay)
		advance_conga_chain(init_chain, old_rider_turf, start_off_x, start_off_y, init_delay, SSmovement.visual_delay)
	else
		rider.set_glide_size(DELAY_TO_GLIDE_SIZE(get_base_step_delay() * SSmovement.visual_delay))
		animate(rider, pixel_w = rider.base_pixel_w + start_off_x, pixel_z = rider.base_pixel_z + start_off_y, time = 0.15 SECONDS, easing = SINE_EASING|EASE_OUT)
	expected_turf = start_turf
	last_perp_x[rider] = start_off_x
	last_perp_y[rider] = start_off_y

	playsound(rider, 'sound/effects/sparks4.ogg', 35, TRUE)
	rider.balloon_alert(rider, "riding zipline!")

	if(!begin_segment(start_node, target_node))
		return COMPONENT_INCOMPATIBLE

	move_loop = GLOB.move_manager.add_to_loop(
		rider,
		SSmovement,
		/datum/move_loop/candela_zipline,
		MOVEMENT_ABOVE_SPACE_PRIORITY,
		MOVEMENT_LOOP_START_FAST | MOVEMENT_LOOP_IGNORE_GLIDE,
		src,
		get_base_step_delay(),
		INFINITY,
	)
	if(!move_loop)
		return COMPONENT_INCOMPATIBLE

/datum/component/candela_zipline_rider/RegisterWithParent()
	RegisterSignal(parent, COMSIG_MOB_CLIENT_PRE_MOVE, PROC_REF(on_client_pre_move))
	RegisterSignal(parent, COMSIG_LIVING_RESIST, PROC_REF(on_resist))
	RegisterSignal(parent, COMSIG_MOB_STATCHANGE, PROC_REF(on_statchange))

/datum/component/candela_zipline_rider/UnregisterFromParent()
	UnregisterSignal(parent, list(
		COMSIG_MOB_CLIENT_PRE_MOVE,
		COMSIG_LIVING_RESIST,
		COMSIG_MOB_STATCHANGE,
	))

/datum/component/candela_zipline_rider/Destroy(force)
	QDEL_NULL(move_loop)
	if(grip)
		UnregisterSignal(grip, list(COMSIG_ITEM_DROPPED, COMSIG_QDELETING))
		QDEL_NULL(grip)
	for(var/atom/movable/follower as anything in conga_followers.Copy())
		release_follower(follower)
	conga_followers = null
	last_perp_x = null
	last_perp_y = null
	if(isliving(parent))
		var/mob/living/rider = parent
		rider.remove_shared_particles(/particles/candela_zipline)
		rider.remove_traits(list(TRAIT_MOVE_FLYING, TRAIT_NO_FLOATING_ANIM), REF(src))
		animate(rider, pixel_w = rider.base_pixel_w, pixel_z = rider.base_pixel_z, time = 0.15 SECONDS, easing = SINE_EASING|EASE_IN)
		rider.set_glide_size(initial(rider.glide_size))
	from_node = null
	to_node = null
	network = null
	segment_turfs = null
	expected_turf = null
	return ..()

/datum/component/candela_zipline_rider/proc/get_base_step_delay()
	if(network?.powered & CANDELA_NETWORK_BOOSTED)
		return max(1.0, world.tick_lag * 2)
	return max(1.5, world.tick_lag * 3)

/// Prepare tile path and beam line math for one node-to-node hop
/datum/component/candela_zipline_rider/proc/begin_segment(datum/component/candela_node/start_node, datum/component/candela_node/target_node)
	if(QDELETED(start_node) || QDELETED(target_node))
		return FALSE
	var/turf/start_turf = get_turf(start_node.parent)
	var/turf/target_turf = get_turf(target_node.parent)
	if(!start_turf || !target_turf || start_turf.z != target_turf.z)
		return FALSE

	from_node = start_node
	to_node = target_node
	from_x = start_turf.x
	from_y = start_turf.y
	to_x = target_turf.x
	to_y = target_turf.y
	var/dx = to_x - from_x
	var/dy = to_y - from_y
	seg_len_sq = max(dx * dx + dy * dy, 1)

	segment_turfs = get_line(start_turf, target_turf)
	if(!length(segment_turfs))
		return FALSE
	// Skip the starting tile since we are already on it
	segment_index = (segment_turfs[1] == start_turf) ? 2 : 1
	return TRUE

/// Intercept player movement keys for junction steering without letting normal walking fight the zipline
/datum/component/candela_zipline_rider/proc/on_client_pre_move(mob/living/source, list/move_args)
	SIGNAL_HANDLER
	var/dir_pressed = move_args[MOVE_ARG_DIRECTION]
	if(dir_pressed)
		desired_dir = dir_pressed
	return COMSIG_MOB_CLIENT_BLOCK_PRE_MOVE

/datum/component/candela_zipline_rider/proc/on_resist(mob/living/source)
	SIGNAL_HANDLER
	source.balloon_alert(source, "dismounted!")
	qdel(src)

/datum/component/candela_zipline_rider/proc/on_statchange(mob/living/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(new_stat != CONSCIOUS)
		qdel(src)

/datum/component/candela_zipline_rider/proc/on_grip_lost(datum/source)
	SIGNAL_HANDLER
	grip = null
	qdel(src)

/// Advance one tile along the current segment, auto-chaining at straight beacons and steering at junctions
/datum/component/candela_zipline_rider/proc/step_zipline(datum/move_loop/candela_zipline/loop)
	var/mob/living/rider = parent
	if(QDELETED(rider) || rider.stat != CONSCIOUS || QDELETED(to_node) || QDELETED(from_node))
		qdel(src)
		return MOVELOOP_FAILURE

	network = to_node.network
	if(!network || !(network.powered & CANDELA_NETWORK_POWERED))
		rider.balloon_alert(rider, "network unpowered!")
		qdel(src)
		return MOVELOOP_FAILURE

	if(expected_turf && get_dist(rider, expected_turf) > 2)
		qdel(src)
		return MOVELOOP_FAILURE

	// If we reached the end of this segment, pick the next connected node or dismount at dead ends
	if(segment_index > length(segment_turfs))
		var/datum/component/candela_node/next_node = pick_next_node(to_node, from_node)
		if(!next_node || !begin_segment(to_node, next_node))
			qdel(src)
			return MOVELOOP_FAILURE
		playsound(rider, 'sound/machines/click.ogg', 25, TRUE)

	var/turf/next_turf = segment_turfs[segment_index]
	segment_index++

	if(!next_turf)
		dismount_blocked(rider)
		return MOVELOOP_FAILURE

	var/turf/leader_old_turf = get_turf(rider)
	var/start_wx = from_x * ICON_SIZE_X + (from_node.connection_pixel_x || 0)
	var/start_wy = from_y * ICON_SIZE_Y + (from_node.connection_pixel_y || 0)
	var/end_wx = to_x * ICON_SIZE_X + (to_node.connection_pixel_x || 0)
	var/end_wy = to_y * ICON_SIZE_Y + (to_node.connection_pixel_y || 0)
	var/wdx = end_wx - start_wx
	var/wdy = end_wy - start_wy
	var/wlen_sq = max(wdx * wdx + wdy * wdy, 1)

	if(next_turf.density)
		// Never sidestep around normal walls; stay lenient with mineral rocks that get_line can graze
		if(isclosedturf(next_turf) && !ismineralturf(next_turf))
			dismount_blocked(rider)
			return MOVELOOP_FAILURE
		var/turf/upcoming_turf = (segment_index <= length(segment_turfs)) ? segment_turfs[segment_index] : null
		var/turf/sidestep_turf
		var/best_dist_sq = INFINITY
		for(var/dir in GLOB.cardinals)
			var/turf/candidate = get_step(next_turf, dir)
			if(!candidate || candidate.density || candidate == leader_old_turf)
				continue
			if(get_dist(leader_old_turf, candidate) > 1)
				continue
			if(upcoming_turf && get_dist(candidate, upcoming_turf) > 1)
				continue
			var/cand_wx = candidate.x * ICON_SIZE_X
			var/cand_wy = candidate.y * ICON_SIZE_Y
			var/cand_proj = CLAMP01(((cand_wx - start_wx) * wdx + (cand_wy - start_wy) * wdy) / wlen_sq)
			var/ddx = cand_wx - (start_wx + cand_proj * wdx)
			var/ddy = cand_wy - (start_wy + cand_proj * wdy)
			var/dist_sq = ddx * ddx + ddy * ddy
			if(dist_sq < best_dist_sq)
				best_dist_sq = dist_sq
				sidestep_turf = candidate
		if(!sidestep_turf)
			dismount_blocked(rider)
			return MOVELOOP_FAILURE
		next_turf = sidestep_turf

	// Prevent diagonal squeezes through normal wall corners (lenient with mineral rock corners)
	var/step_dx = next_turf.x - leader_old_turf.x
	var/step_dy = next_turf.y - leader_old_turf.y
	if(step_dx && step_dy)
		var/turf/corner_a = locate(leader_old_turf.x + step_dx, leader_old_turf.y, leader_old_turf.z)
		var/turf/corner_b = locate(leader_old_turf.x, leader_old_turf.y + step_dy, leader_old_turf.z)
		var/a_closed = corner_a && isclosedturf(corner_a)
		var/b_closed = corner_b && isclosedturf(corner_b)
		if(a_closed && b_closed && (!ismineralturf(corner_a) || !ismineralturf(corner_b)))
			dismount_blocked(rider)
			return MOVELOOP_FAILURE

	var/step_dir = get_dir(rider.loc, next_turf)
	var/is_diag = NSCOMPONENT(step_dir) && EWCOMPONENT(step_dir)
	var/base_delay = get_base_step_delay()
	var/step_delay = is_diag ? max(round(base_delay * sqrt(2), world.tick_lag), world.tick_lag * 2) : base_delay
	loop.set_delay(step_delay)

	var/visual_delay = loop.controller ? max(loop.controller.visual_delay, 1) : 1
	var/leader_old_px = last_perp_x[rider] || 0
	var/leader_old_py = last_perp_y[rider] || 0

	// Capture the live pull/conga chain before moving, since Moved() breaks pulls at dist > 1
	var/list/atom/movable/pull_chain = collect_pull_chain(rider, leader_old_turf.z)

	var/tile_wx = next_turf.x * ICON_SIZE_X
	var/tile_wy = next_turf.y * ICON_SIZE_Y
	var/proj = CLAMP01(((tile_wx - start_wx) * wdx + (tile_wy - start_wy) * wdy) / wlen_sq)
	var/beam_wx = start_wx + proj * wdx
	var/beam_wy = start_wy + proj * wdy
	var/off_x = clamp(round(beam_wx - tile_wx, 1), -24, 24)
	var/off_y = clamp(round(beam_wy - tile_wy, 1) - 6, -24, 36)

	move_with_buckled(rider, next_turf, step_dir, off_x, off_y, step_delay, visual_delay)
	expected_turf = next_turf
	last_perp_x[rider] = off_x
	last_perp_y[rider] = off_y

	advance_conga_chain(pull_chain, leader_old_turf, leader_old_px, leader_old_py, step_delay, visual_delay)

	// If we just landed on a dead-end node, dismount on arrival after the glide finishes
	if(segment_index > length(segment_turfs) && !pick_next_node(to_node, from_node, peek = TRUE))
		addtimer(CALLBACK(src, PROC_REF(finish_arrival)), step_delay * visual_delay)
		return MOVELOOP_FAILURE

	return MOVELOOP_SUCCESS

/datum/component/candela_zipline_rider/proc/finish_arrival()
	qdel(src)

/// Dismount due to a blocked path, shifting the rider to a nearby safe turf if they would otherwise drop onto a hazard like lava
/datum/component/candela_zipline_rider/proc/dismount_blocked(mob/living/rider)
	// Strip our flying trait first so can_cross_safely checks real ground safety (while keeping any genuine immunity)
	REMOVE_TRAIT(rider, TRAIT_MOVE_FLYING, REF(src))
	var/turf/cur_turf = get_turf(rider)
	if(cur_turf && !cur_turf.can_cross_safely(rider))
		for(var/turf/candidate in spiral_range_turfs(3, cur_turf, orange = TRUE))
			if(!candidate || candidate.density || candidate.is_blocked_turf(exclude_mobs = TRUE))
				continue
			if(!candidate.can_cross_safely(rider) || !candela_line_clear(cur_turf, candidate))
				continue
			move_with_buckled(rider, candidate, get_dir(cur_turf, candidate), 0, 0, get_base_step_delay(), SSmovement.visual_delay)
			break
	rider.balloon_alert(rider, "path blocked!")
	qdel(src)

/// Move any pulled movables (including multi-hop conga lines) into the exact turf and beam offset vacated ahead of them
/datum/component/candela_zipline_rider/proc/advance_conga_chain(list/atom/movable/pull_chain, turf/target_turf, target_px, target_py, step_delay, visual_delay)
	var/list/atom/movable/active_chain = list()
	var/atom/movable/holder = parent
	for(var/atom/movable/follower as anything in pull_chain)
		if(QDELETED(follower) || follower.anchored || follower.z != target_turf.z)
			break
		if(get_dist(follower, target_turf) > 2)
			holder.stop_pulling()
			break
		active_chain += follower
		if(!conga_followers[follower])
			attach_follower(follower)

		var/turf/next_target = get_turf(follower)
		var/next_px = last_perp_x[follower] || 0
		var/next_py = last_perp_y[follower] || 0

		var/follow_dir = get_dir(follower.loc, target_turf)
		move_with_buckled(follower, target_turf, follow_dir, target_px, target_py, step_delay, visual_delay)
		last_perp_x[follower] = target_px
		last_perp_y[follower] = target_py

		target_turf = next_target
		target_px = next_px
		target_py = next_py
		holder = follower

	for(var/atom/movable/old_follower as anything in conga_followers - active_chain)
		release_follower(old_follower)

/// Collect the ordered chain of movables being pulled behind holder on z_level
/datum/component/candela_zipline_rider/proc/collect_pull_chain(atom/movable/holder, z_level)
	var/list/atom/movable/pull_chain = list()
	var/atom/movable/cur_holder = holder
	var/atom/movable/cur_follower = cur_holder.pulling
	while(cur_follower && !QDELETED(cur_follower) && !(cur_follower in pull_chain) && cur_follower != holder)
		if(cur_follower.pulledby != cur_holder || cur_follower.anchored || cur_follower.z != z_level)
			break
		pull_chain += cur_follower
		cur_holder = cur_follower
		cur_follower = cur_holder.pulling
	return pull_chain

/// Move a rider or follower onto dest along with any mobs buckled to them, keeping glide and beam alignment synced
/datum/component/candela_zipline_rider/proc/move_with_buckled(atom/movable/mover, turf/dest, step_dir, perp_px, perp_py, step_delay, visual_delay)
	var/turf/old_loc = get_turf(mover)
	var/list/mob/living/buckled_list = length(mover.buckled_mobs) ? mover.buckled_mobs.Copy() : null
	var/glide = DELAY_TO_GLIDE_SIZE(step_delay * visual_delay)
	mover.set_glide_size(glide)
	if(step_dir)
		mover.setDir(step_dir)

	// Place buckled passengers on dest and pass forced = FALSE to Moved() so carried/buckled mobs stay buckled
	if(buckled_list)
		for(var/mob/living/passenger as anything in buckled_list)
			if(QDELETED(passenger))
				continue
			passenger.set_glide_size(glide)
			if(step_dir)
				passenger.setDir(step_dir)
			passenger.loc = dest
		mover.loc = dest
		mover.Moved(old_loc, step_dir, FALSE)
		animate(mover, pixel_w = mover.base_pixel_w + perp_px, pixel_z = mover.base_pixel_z + perp_py, time = step_delay * visual_delay)
		for(var/mob/living/passenger as anything in buckled_list)
			if(QDELETED(passenger))
				continue
			passenger.Moved(old_loc, step_dir, FALSE)
			animate(passenger, pixel_w = passenger.base_pixel_w + perp_px, pixel_z = passenger.base_pixel_z + perp_py, time = step_delay * visual_delay)
		return

	// /mob/living/forceMove() calls stop_pulling(), and doMove() breaks pulledby unless it's cleared during the move
	var/atom/movable/saved_pulledby = (mover in conga_followers) ? mover.pulledby : null
	if(saved_pulledby)
		mover.pulledby = null
	mover.doMove(dest)
	if(saved_pulledby && !QDELETED(mover) && !QDELETED(saved_pulledby) && saved_pulledby.pulling == mover)
		mover.pulledby = saved_pulledby
	animate(mover, pixel_w = mover.base_pixel_w + perp_px, pixel_z = mover.base_pixel_z + perp_py, time = step_delay * visual_delay)

/datum/component/candela_zipline_rider/proc/attach_follower(atom/movable/follower)
	conga_followers[follower] = TRUE
	follower.add_traits(list(TRAIT_MOVE_FLYING, TRAIT_NO_FLOATING_ANIM), REF(src))
	follower.add_shared_particles(/particles/candela_zipline)
	RegisterSignal(follower, COMSIG_QDELETING, PROC_REF(on_follower_deleted))

/datum/component/candela_zipline_rider/proc/release_follower(atom/movable/follower)
	conga_followers -= follower
	last_perp_x -= follower
	last_perp_y -= follower
	if(QDELETED(follower))
		return
	UnregisterSignal(follower, COMSIG_QDELETING)
	follower.remove_shared_particles(/particles/candela_zipline)
	follower.remove_traits(list(TRAIT_MOVE_FLYING, TRAIT_NO_FLOATING_ANIM), REF(src))
	animate(follower, pixel_w = follower.base_pixel_w, pixel_z = follower.base_pixel_z, time = 0.15 SECONDS, easing = SINE_EASING|EASE_IN, flags = ANIMATION_PARALLEL)
	follower.set_glide_size(initial(follower.glide_size))

/datum/component/candela_zipline_rider/proc/on_follower_deleted(atom/movable/source)
	SIGNAL_HANDLER
	conga_followers -= source
	last_perp_x -= source
	last_perp_y -= source

/// Pick the next node when arriving at current_node: auto-chain on 1 onward node, steer by WASD or momentum at junctions
/datum/component/candela_zipline_rider/proc/pick_next_node(datum/component/candela_node/current_node, datum/component/candela_node/came_from, peek = FALSE)
	if(!network || !current_node)
		return null

	var/turf/cur_turf = get_turf(current_node.parent)
	if(!cur_turf)
		return null

	var/list/datum/component/candela_node/candidates = list()
	var/list/current_linked_nodes = network.linked_nodes[current_node] // sorry, prevents an inaccurate dreamchecker error
	for(var/datum/component/candela_node/neighbor as anything in current_linked_nodes)
		if(neighbor == came_from || QDELETED(neighbor) || !current_node.has_beam_to(neighbor))
			continue
		var/turf/neighbor_turf = get_turf(neighbor.parent)
		if(!neighbor_turf || neighbor_turf.z != cur_turf.z)
			continue
		candidates += neighbor

	if(!length(candidates))
		return null
	if(length(candidates) == 1)
		if(!peek)
			desired_dir = NONE
		return candidates[1]

	// Junction: prefer rider's pressed direction, otherwise preserve current travel vector
	var/pref_dx = 0
	var/pref_dy = 0
	if(desired_dir)
		if(desired_dir & EAST)
			pref_dx = 1
		else if(desired_dir & WEST)
			pref_dx = -1
		if(desired_dir & NORTH)
			pref_dy = 1
		else if(desired_dir & SOUTH)
			pref_dy = -1
		if(!peek)
			desired_dir = NONE
	else
		pref_dx = to_x - from_x
		pref_dy = to_y - from_y

	var/pref_len = sqrt(pref_dx * pref_dx + pref_dy * pref_dy)
	if(pref_len > 0)
		pref_dx /= pref_len
		pref_dy /= pref_len

	var/datum/component/candela_node/best = candidates[1]
	var/best_score = -2
	for(var/datum/component/candela_node/candidate as anything in candidates)
		var/turf/cand_turf = get_turf(candidate.parent)
		var/cdx = cand_turf.x - cur_turf.x
		var/cdy = cand_turf.y - cur_turf.y
		var/clen = sqrt(cdx * cdx + cdy * cdy)
		if(clen <= 0)
			continue
		var/score = (cdx / clen) * pref_dx + (cdy / clen) * pref_dy
		if(score > best_score)
			best_score = score
			best = candidate

	return best

/datum/move_loop/candela_zipline

/datum/move_loop/candela_zipline/move()
	var/datum/component/candela_zipline_rider/rider_comp = extra_info
	if(QDELETED(rider_comp))
		qdel(src)
		return MOVELOOP_FAILURE
	return rider_comp.step_zipline(src)

/obj/item/candela_zipline_grip
	name = "candela beam grip"
	desc = "You are holding onto a powered Candela navigation beam. Drop this to let go."
	icon = 'icons/obj/weapons/hand.dmi'
	icon_state = "offhand"
	w_class = WEIGHT_CLASS_HUGE
	item_flags = ABSTRACT | DROPDEL | NOBLUDGEON
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF

/particles/candela_zipline
	icon = 'icons/effects/particles/generic_particles.dmi'
	icon_state = "spark"
	width = 192
	height = 192
	count = 160
	spawning = 6
	lifespan = 1.6 SECONDS
	fade = 0.6 SECONDS
	color = 0
	color_change = 0.15
	gradient = list("#FFFFFF", LIGHT_COLOR_MINING, "#1C5FA8")
	position = generator(GEN_BOX, list(-3, 14, 0), list(3, 20, 0), UNIFORM_RAND)
	velocity = generator(GEN_VECTOR, list(-6, -2), list(6, 5), UNIFORM_RAND)
	gravity = list(0, -1.8)
	friction = 0.05
	spin = generator(GEN_NUM, -25, 25, NORMAL_RAND)
	scale = generator(GEN_VECTOR, list(0.5, 0.5), list(1.0, 1.0), NORMAL_RAND)
