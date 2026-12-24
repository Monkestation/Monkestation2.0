
//role

///asteroid comms agent

//job datum

/datum/job/lavaland_syndicate/space //prevent admin confusion (getting bwoinked while squatting on a space ruin)
	title = ROLE_SPACE_SYNDICATE

//spawner itself

/obj/effect/mob_spawn/ghost_role/human/lavaland_syndicate/comms/space
	you_are_text = "You are a middle-ranking syndicate officer, assigned to an outdated patrol shuttle nearby your hated enemy's most advanced installation: Space Station 13."
	flavour_text = "Monitor enemy activity as best you can, and try to keep a low profile. Use the communication equipment to provide support to any field agents, and sow disinformation to throw Nanotrasen off your trail. Do not let the base fall into enemy hands!"
	important_text = "DO NOT fly near the station without explicit permission of Syndicate Command. DO NOT abandon the ship."
	spawner_job_path = /datum/job/lavaland_syndicate/space


/obj/effect/mob_spawn/ghost_role/human/lavaland_syndicate/comms_engineer
	name = "Syndicate Mechanic"
	you_are_text = "You are a Syndicate-employed mechanic, assigned to maintain an outdated patrol shuttle watching your hated enemy's most advanced installation: Space Station 13."
	flavour_text = "Follow the orders of the ship's comms agent, as they are your commanding officer. Maintain the ship to the best of your ability."
	important_text = "DO NOT fly near the station without explicit permission of Syndicate Command. DO NOT abandon the ship."
	spawner_job_path = /datum/job/lavaland_syndicate/space
	outfit = /datum/outfit/syndicate_empty/comms_engineer

/datum/outfit/syndicate_empty/comms_engineer
	name = "Syndicate Mechanic"
	suit = /obj/item/clothing/suit/hazardvest
	back = /obj/item/storage/backpack
	head = /obj/item/clothing/head/utility/hardhat
	belt = /obj/item/storage/belt/utility/syndicate
	uniform = /obj/item/clothing/under/syndicate/nova/overalls
	l_pocket = /obj/item/gun/ballistic/automatic/pistol
	r_pocket = /obj/item/flashlight/seclite

/obj/machinery/porta_turret/syndicate/commsagent
	name = "'Strike' turret"
	desc = "An outdated ballistic machine-gun auto-turret used primarily by the Gorlex Marauders in past years. Well-known for their reliability, especially since many warships fitted with them date back to the first burning colonies that the Marauders emerged from, though lethality is a bit less in most cases."
	lethal_projectile_sound = 'sound/items/weapons/gun/smg/shot.ogg'
	lethal_projectile = /obj/projectile/bullet/c10mm/ap
	stun_projectile_sound = 'sound/items/weapons/gun/smg/shot.ogg'
	stun_projectile = /obj/projectile/bullet/c10mm/hp
	shot_delay = 3

/obj/machinery/computer/shuttle/commsagent
	name = "syndicate recon ship console"
	desc = "The helm terminal for the Syndicate reconnaisance ship."
	circuit = /obj/item/circuitboard/computer/commsagent_shuttle
	icon_screen = "syndishuttle"
	icon_keyboard = "syndie_key"
	light_color = COLOR_SOFT_RED
	req_access = list(ACCESS_SYNDICATE)
	shuttleId = "commsagent"
	possible_destinations = "commsagent_start;syndicate_depot;commsagent_custom;whiteship_z4"

/obj/machinery/computer/camera_advanced/shuttle_docker/commsagent
	name = "syndicate recon ship navigation computer"
	desc = "Used to designate a precise transit location for the recon cruiser."
	icon_screen = "syndishuttle"
	icon_keyboard = "syndie_key"
	shuttleId = "commsagent"
	shuttlePortId = "commsagent_custom"
	jump_to_ports = list("commsagent_start" = 1, "syndicate_depot" = 1, "whiteship_z4" = 1,  "whiteship_away" = 1, "whiteship_waystation" = 1)
	view_range = 5.5
	x_offset = -7
	y_offset = -1
	whitelist_turfs = list(/turf/open/space, /turf/open/floor/plating, /turf/open/lava, /turf/closed/mineral, /turf/open/openspace, /turf/open/misc)
	see_hidden = TRUE
	circuit = /obj/item/circuitboard/computer/commsagent_navigation
