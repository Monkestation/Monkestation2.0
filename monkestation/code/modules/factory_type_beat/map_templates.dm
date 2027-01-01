
/datum/map_template/ruin/icemoon/underground/vent
	name = "Icemoon Ore Vent"
	id = "ore_vent_i"
	description = "A vent that spews out ore. Seems to be a natural phenomenon." //Make this a subtype that only spawns medium and large vents. Some smalls will go to the top level.
	suffix = "icemoon_underground_ore_vent.dmm"
	allow_duplicates = TRUE
	cost = 0
	mineral_cost = 1
	always_place = TRUE

/datum/map_template/ruin/icemoon/ruin/vent
	name = "Surface Icemoon Ore Vent"
	id = "ore_vent_i"
	description = "A vent that spews out ore. Seems to be a natural phenomenon. Smaller than the underground ones."
	suffix = "icemoon_surface_ore_vent.dmm"
	allow_duplicates = TRUE
	cost = 0
	mineral_cost = 1
	always_place = TRUE

/datum/map_template/ruin/lavaland/vent
	name = "Ore Vent"
	id = "ore_vent"
	description = "A vent that spews out ore. Seems to be a natural phenomenon."
	suffix = "lavaland_surface_ore_vent.dmm"
	allow_duplicates = TRUE
	cost = 0
	mineral_cost = 1
	always_place = TRUE

/datum/map_template/ruin/lavaland/boss_vent
	name = "Lava-Ruin Rite Location"
	id = "lava_r_boss_vent"
	description = "A temple paved with stones, to disturb it is to fight the fears within."
	suffix = "lavaland_surface_boss_vent.dmm" // 11x11
	allow_duplicates = FALSE
	cost = 0
	mineral_cost = 1

/datum/map_template/ruin/lavaland/elite_vent
	name = "Lava-Ruin Lava Well"
	id = "lava_r_elite_vent"
	description = "A well of rich mineral water hidden below a small lake of lava. Nice that it was paved at least."
	suffix = "lavaland_surface_elite_vent.dmm" // 5x5
	allow_duplicates = FALSE
	cost = 0
	mineral_cost = 1

/datum/map_template/ruin/icemoon/underground/boss_vent
	name = "Ice-Ruin Frozen Rite Location"
	id = "ice_r_boss_vent"
	description = "They believed sacrifices could give more rewards. They were not prepared for the felling of their hubris."
	suffix = "icemoon_underground_boss_vent.dmm"
	allow_duplicates = FALSE
	cost = 0
	mineral_cost = 1

/datum/map_template/ruin/icemoon/underground/elite_vent
	name = "Ice-Ruin Frozen Well Location"
	id = "ice_r_elite_vent"
	description = "Jimmy never fell in the well. But it wasn't Jimmy that walked away."
	suffix = "icemoon_underground_elite_vent.dmm"
	allow_duplicates = FALSE
	cost = 0
	mineral_cost = 1
