/// Every vassal and thrall gets one arrow on their own HUD pointing back at us.
/datum/antagonist/vampire/proc/refresh_follower_arrows()
	for(var/datum/antagonist/follower as anything in vassals + thralls)
		point_arrow(follower, follower.owner.current)

/datum/antagonist/vampire/proc/point_arrow(datum/antagonist/follower, mob/living/follower_body)
	var/atom/movable/screen/arrow/vampire_master/arrow = follower_arrows[follower]
	var/datum/hud/follower_hud = follower_body?.hud_used
	if(arrow && (QDELETED(arrow) || arrow.hud != follower_hud))
		clear_arrow(follower, follower_body)
		arrow = null
	var/turf/target = get_turf(owner?.current)
	var/turf/origin = get_turf(follower_body)
	if(!follower_hud || !target || !origin)
		return
	if(!arrow)
		arrow = new(null, follower_hud)
		follower_arrows[follower] = arrow
		follower_hud.team_finder_arrows += arrow
		follower_hud.show_hud(follower_hud.hud_version, follower_body)
	arrow.aim_at(target, origin)

/datum/antagonist/vampire/proc/clear_arrow(datum/antagonist/follower, mob/living/follower_body)
	var/atom/movable/screen/arrow/vampire_master/arrow = follower_arrows[follower]
	follower_arrows -= follower
	if(!arrow)
		return
	var/datum/hud/follower_hud = follower_body?.hud_used
	if(follower_hud && !QDELETED(arrow))
		follower_hud.team_finder_arrows -= arrow
		qdel(arrow)
		follower_hud.show_hud(follower_hud.hud_version, follower_body)
	else
		qdel(arrow)
