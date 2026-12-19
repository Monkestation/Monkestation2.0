/datum/biome/ocean_sand
	open_turf_type = /turf/open/floor/plating/ocean/dark
	flora_types = list(/obj/effect/spawner/ocean_curio, /obj/structure/flora/rock, /obj/structure/flora/rock/pile, /obj/structure/flora/ocean/glowweed, /obj/structure/flora/ocean/seaweed, /obj/structure/flora/ocean/longseaweed)
	flora_density = 10

/datum/biome/ocean_sand_flora
	open_turf_type = /turf/open/floor/plating/ocean/dark
	flora_types = list(/obj/effect/spawner/ocean_curio, /obj/structure/flora/rock/pile, /obj/structure/flora/ocean/glowweed, /obj/structure/flora/ocean/seaweed, /obj/structure/flora/ocean/longseaweed, /obj/structure/flora/ocean/coral)
	flora_density = 25
	fauna_density = 0.1
	fauna_types = list(/mob/living/basic/aquatic/fish, /mob/living/basic/aquatic/fish/gupper, /mob/living/basic/aquatic/fish/cod)

/datum/biome/ocean_redsand
	open_turf_type = /turf/open/floor/plating/ocean/dark/ironsand
	flora_types = list(/obj/effect/spawner/ocean_curio, /obj/structure/flora/rock/pile, /obj/structure/flora/ocean/glowweed, /obj/structure/flora/ocean/seaweed, /obj/structure/flora/ocean/longseaweed, /obj/structure/flora/ocean/coral)
	flora_density = 40
	fauna_density = 0.1
	fauna_types = list(/mob/living/basic/aquatic/fish, /mob/living/basic/aquatic/fish/gupper, /mob/living/basic/aquatic/fish/cod)

/datum/biome/ocean_rocklight
	open_turf_type = /turf/open/floor/plating/ocean/dark/rock
	flora_types = list(/obj/effect/spawner/ocean_curio/rock, /obj/structure/flora/rock, /obj/structure/flora/rock/pile)
	flora_density = 3

/datum/biome/ocean_rockmed
	open_turf_type = /turf/open/floor/plating/ocean/dark/rock/medium
	flora_types = list(/obj/effect/spawner/ocean_curio/rock, /obj/structure/flora/rock, /obj/structure/flora/rock/pile)
	flora_density = 5

/datum/biome/ocean_rockheavy
	open_turf_type = /turf/open/floor/plating/ocean/dark/rock/heavy
	flora_types = list(/obj/effect/spawner/ocean_curio/rock, /obj/structure/flora/rock, /obj/structure/flora/rock/pile)
	flora_density = 7

/datum/biome/ocean_wall
	open_turf_type = /turf/closed/mineral/random/stationside/ocean
	closed_turf_type = /turf/closed/mineral/random/stationside/ocean
	flora_density = 0


///this is the above area
/datum/biome/ocean_sand/above
	open_turf_type = /turf/open/floor/plating/ocean
	flora_types = list(/obj/effect/spawner/ocean_curio, /obj/structure/flora/rock, /obj/structure/flora/rock/pile, /obj/structure/flora/ocean/glowweed, /obj/structure/flora/ocean/seaweed, /obj/structure/flora/ocean/longseaweed)
	flora_density = 10

/datum/biome/ocean_sand_flora/above
	open_turf_type = /turf/open/floor/plating/ocean
	flora_types = list(/obj/effect/spawner/ocean_curio, /obj/structure/flora/rock/pile, /obj/structure/flora/ocean/glowweed, /obj/structure/flora/ocean/seaweed, /obj/structure/flora/ocean/longseaweed, /obj/structure/flora/ocean/coral)
	flora_density = 25
	fauna_density = 1.5
	fauna_types = list(/mob/living/basic/aquatic/fish, /mob/living/basic/aquatic/fish/gupper, /mob/living/basic/aquatic/fish/cod)

/datum/biome/ocean_redsand/above
	open_turf_type = /turf/open/floor/plating/ocean/ironsand
	flora_types = list(/obj/effect/spawner/ocean_curio, /obj/structure/flora/rock/pile, /obj/structure/flora/ocean/glowweed, /obj/structure/flora/ocean/seaweed, /obj/structure/flora/ocean/longseaweed, /obj/structure/flora/ocean/coral)
	flora_density = 40
	fauna_density = 1.5
	fauna_types = list(/mob/living/basic/aquatic/fish, /mob/living/basic/aquatic/fish/gupper, /mob/living/basic/aquatic/fish/cod)

/datum/biome/ocean_rocklight/above
	open_turf_type = /turf/open/floor/plating/ocean/rock
	flora_types = list(/obj/effect/spawner/ocean_curio/rock, /obj/structure/flora/rock, /obj/structure/flora/rock/pile)
	flora_density = 3

/datum/biome/ocean_rockmed/above
	open_turf_type = /turf/open/floor/plating/ocean/rock/medium
	flora_types = list(/obj/effect/spawner/ocean_curio/rock, /obj/structure/flora/rock, /obj/structure/flora/rock/pile)
	flora_density = 5

/datum/biome/ocean_rockheavy/above
	open_turf_type = /turf/open/floor/plating/ocean/rock/heavy
	flora_types = list(/obj/effect/spawner/ocean_curio/rock, /obj/structure/flora/rock, /obj/structure/flora/rock/pile)
	flora_density = 7

/datum/biome/ocean_wall/above
	open_turf_type = /turf/closed/mineral/random/stationside/ocean/above
	closed_turf_type = /turf/closed/mineral/random/stationside/ocean/above
	flora_density = 0



