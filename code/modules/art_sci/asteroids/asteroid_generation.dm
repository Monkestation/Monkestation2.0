/turf/open/misc/asteroid/airless/tospace
	explodable = TRUE
	baseturfs = /turf/baseturf_bottom
	turf_type = /turf/open/misc/asteroid/airless/tospace
/// Breaks down to an asteroid floor that breaks down to space
/turf/closed/mineral/random/asteroid/tospace
	baseturfs = /turf/open/misc/asteroid/airless/tospace
	mineral_chance = 13

/turf/closed/mineral/random/asteroid/tospace/highchance
	mineral_chance = 40

/turf/closed/mineral/random/asteroid/tospace/mediumchance
	mineral_chance = 25

/turf/closed/mineral/random/asteroid/tospace/lowchance
	mineral_chance = 15

/turf/closed/mineral/random/asteroid/tospace/mineral_chances()
	return list(
		/obj/item/stack/ore/diamond = 5,
		/obj/item/stack/ore/gold = 7,
		/obj/item/stack/ore/iron = 12,
		/obj/item/stack/ore/plasma = 5,
		/obj/item/stack/ore/bluespace_crystal = 2,
		/obj/item/stack/ore/silver = 10,
		/obj/item/stack/ore/titanium = 13,
		/obj/item/stack/ore/uranium = 10,
		/turf/closed/mineral/artifact = 15,
		/turf/closed/mineral/mineral_sample = 15,
	)
/// Mapping Stuff
/turf/closed/mineral/asteroid/tospace
	baseturfs = /turf/open/misc/asteroid/airless/tospace
	base_icon_state = "smoothrocks"
	name = "rock"
	icon = MAP_SWITCH('icons/turf/smoothrocks.dmi', 'icons/turf/mining.dmi')
	icon_state = "rock"
	layer = EDGED_TURF_LAYER
	transform = MAP_SWITCH(TRANSLATE_MATRIX(-4, -4), matrix())
	smoothing_groups = SMOOTH_GROUP_CLOSED_TURFS + SMOOTH_GROUP_MINERAL_WALLS
	canSmoothWith = SMOOTH_GROUP_MINERAL_WALLS

/turf/closed/mineral/asteroid/tospace/uranium
	mineral_type = /obj/item/stack/ore/uranium
	scan_state = "rock_uranium"

/turf/closed/mineral/asteroid/tospace/diamond
	mineral_type = /obj/item/stack/ore/diamond
	scan_state = "rock_diamond"

/turf/closed/mineral/asteroid/tospace/gold
	mineral_type = /obj/item/stack/ore/gold
	scan_state = "rock_gold"

/turf/closed/mineral/asteroid/tospace/silver
	mineral_type = /obj/item/stack/ore/silver
	scan_state = "rock_silver"

/turf/closed/mineral/asteroid/tospace/titanium
	mineral_type = /obj/item/stack/ore/titanium
	scan_state = "rock_titanium"

/turf/closed/mineral/asteroid/tospace/plasma
	mineral_type = /obj/item/stack/ore/plasma
	scan_state = "rock_plasma"

/turf/closed/mineral/asteroid/tospace/bananium
	mineral_type = /obj/item/stack/ore/bananium
	mineral_amt = 3
	scan_state = "rock_bananium"

/turf/closed/mineral/asteroid/tospace/bscrystal
	mineral_type = /obj/item/stack/ore/bluespace_crystal
	mineral_amt = 1
	scan_state = "rock_bscrystal"

/obj/effect/forcefield/asteroid_magnet
	name = "magnetic field"
	desc = "This looks dangerous."
	icon = 'goon/icons/obj/effects.dmi'
	icon_state = "forcefield"

	initial_duration = 0
	opacity = TRUE


/proc/button_element(trg, text, action, class, style)
	return "<a href='byond://?src=\ref[trg];[action]'[class ? "class='[class]'" : ""][style ? "style='[style]'" : ""]>[text]</a>"

/proc/color_button_element(trg, color, action)
	return "<a href='byond://?src=\ref[trg];[action]' class='box' style='background-color: [color]'></a>"

/// Inline script for an animated ellipsis
/proc/ellipsis(number_of_dots = 3, millisecond_delay = 500)
	var/static/unique_id = 0
	unique_id++
	return {"<span id='[unique_id]' style='display: inline-block'></span>
			<script>
			var count = 0;
			document.addEventListener("DOMContentLoaded", function() {
				setInterval(function(){
					count++;
					document.getElementById('[unique_id]').innerHTML = new Array(count % [number_of_dots + 2]).join('.');
				}, [millisecond_delay]);
			});
			</script>
	"}
/// Cleanup our currently loaded mining template
/proc/CleanupAsteroidMagnet(turf/center, size)
	var/list/turfs_to_destroy = ReserveTurfsForAsteroidGeneration(center, size, baseturf_only = FALSE)
	for(var/turf/turf as anything in turfs_to_destroy)
		CHECK_TICK

		for(var/atom/movable/AM as anything in turf)
			CHECK_TICK
			if(isdead(AM) || iseyemob(AM) || iseffect(AM) || iseminence(AM) || ismob(AM))
				continue
			qdel(AM)
		turf.ScrapeAway(3)

/// Sanitizes a block of turfs to prevent writing over undesired locations
/proc/ReserveTurfsForAsteroidGeneration(turf/center, size, baseturf_only = TRUE)
	. = list()

	var/list/turfs = RANGE_TURFS(size, center)
	for(var/turf/turf as anything in turfs)
		if(baseturf_only && !islevelbaseturf(turf))
			continue
		if(!(istype(get_area(turf.loc), /area/station/cargo/mining/asteroid_magnet)))
			continue
		. += turf
		CHECK_TICK
