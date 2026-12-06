/// The non gender specific list that we get from init_sprite_accessory_subtypes()
#define DEFAULT_SPRITE_LIST "default_sprites"
/// The male specific list that we get from init_sprite_accessory_subtypes()
#define MALE_SPRITE_LIST "male_sprites"
/// The female specific list that we get from init_sprite_accessory_subtypes()
#define FEMALE_SPRITE_LIST "female_sprites"

/// Use this to init a sprite accessory list for a feature where mobs are required to have one selected
#define INIT_ACCESSORY(sprite_accessory) init_sprite_accessory_subtypes(sprite_accessory, add_blank = FALSE)[DEFAULT_SPRITE_LIST]
/// Use this to init a sprite accessory list for a feature where mobs can opt to not have one selected
#define INIT_OPTIONAL_ACCESSORY(sprite_accessory) init_sprite_accessory_subtypes(sprite_accessory, add_blank = TRUE)[DEFAULT_SPRITE_LIST]

/// subsystem that just holds lists of sprite accessories for accession in generating said sprites.
/// A sprite accessory is something that we add to a human sprite to make them look different. This is hair, facial hair, underwear, mutant bits, etc.
SUBSYSTEM_DEF(accessories) // just 'accessories' for brevity
	name = "Sprite Accessories"
	flags = SS_NO_FIRE | SS_NO_INIT

	// HOLY SHIT COMPACT THIS INTO ASSOCIATED LISTS SO WE STOP ADDING VARIABLES
	//Hairstyles
	var/list/roundstart_hairstyles_list
	var/list/hairstyles_list //! stores /datum/sprite_accessory/hair indexed by name
	var/list/hairstyles_male_list //! stores only hair names
	var/list/hairstyles_female_list //! stores only hair names
	var/list/facial_hairstyles_list //! stores /datum/sprite_accessory/facial_hair indexed by name
	var/list/facial_hairstyles_male_list //! stores only hair names
	var/list/facial_hairstyles_female_list //! stores only hair names
	var/list/hair_gradients_list //! stores /datum/sprite_accessory/hair_gradient indexed by name
	var/list/facial_hair_gradients_list //! stores /datum/sprite_accessory/facial_hair_gradient indexed by name

	//Underwear
	var/list/underwear_list //! stores /datum/sprite_accessory/underwear indexed by name
	var/list/underwear_m //! stores only underwear name
	var/list/underwear_f //! stores only underwear name

	//Undershirts
	var/list/undershirt_list //! stores /datum/sprite_accessory/undershirt indexed by name
	var/list/undershirt_m //! stores only undershirt name
	var/list/undershirt_f //! stores only undershirt name

	//Socks
	var/list/socks_list //! stores /datum/sprite_accessory/socks indexed by name

	//All features, indexed by feature key, then name of the sprite accessory to the datum iteslf
	var/list/list/feature_list

	/// Every /datum/limb_marking, indexed by name
	var/list/limb_markings
	/// Body zone to the names of every limb marking with a sprite for it, as an assoc lookup
	var/list/limb_markings_by_zone

/datum/controller/subsystem/accessories/PreInit() // this stuff NEEDS to be set up before GLOB for preferences and stuff to work so this must go here. sorry
	setup_lists()
	init_hair_gradients()
	init_limb_markings()

/// Sets up all of the lists for later utilization in the round and building sprites.
/// In an ideal world we could tack everything that just needed `DEFAULT_SPRITE_LIST` into static variables on the top, but due to the initialization order
/// where this subsystem will initialize BEFORE statics, it's just not feasible since this all needs to be ready for actual subsystems to use.
/// Sorry.
/datum/controller/subsystem/accessories/proc/setup_lists()
	var/hair_lists = init_sprite_accessory_subtypes(/datum/sprite_accessory/hair, roundstart = TRUE)
	roundstart_hairstyles_list = hair_lists[DEFAULT_SPRITE_LIST]
	hairstyles_male_list = hair_lists[MALE_SPRITE_LIST]
	hairstyles_female_list = hair_lists[FEMALE_SPRITE_LIST]
	hairstyles_list = INIT_ACCESSORY(/datum/sprite_accessory/hair)

	var/facial_hair_lists = init_sprite_accessory_subtypes(/datum/sprite_accessory/facial_hair)
	facial_hairstyles_list = facial_hair_lists[DEFAULT_SPRITE_LIST]
	facial_hairstyles_male_list = facial_hair_lists[MALE_SPRITE_LIST]
	facial_hairstyles_female_list = facial_hair_lists[FEMALE_SPRITE_LIST]

	var/underwear_lists = init_sprite_accessory_subtypes(/datum/sprite_accessory/underwear)
	underwear_list = underwear_lists[DEFAULT_SPRITE_LIST]
	underwear_m = underwear_lists[MALE_SPRITE_LIST]
	underwear_f = underwear_lists[FEMALE_SPRITE_LIST]

	var/undershirt_lists = init_sprite_accessory_subtypes(/datum/sprite_accessory/undershirt)
	undershirt_list = undershirt_lists[DEFAULT_SPRITE_LIST]
	undershirt_m = undershirt_lists[MALE_SPRITE_LIST]
	undershirt_f = undershirt_lists[FEMALE_SPRITE_LIST]

	socks_list = init_sprite_accessory_subtypes(/datum/sprite_accessory/socks)[DEFAULT_SPRITE_LIST]

	feature_list = list()
	// felinids
	feature_list[FEATURE_TAIL_CAT] = INIT_OPTIONAL_ACCESSORY(/datum/sprite_accessory/tails/human)
	feature_list[FEATURE_EARS] = INIT_ACCESSORY(/datum/sprite_accessory/ears)
	// lizards
	feature_list[FEATURE_FRILLS] = INIT_ACCESSORY(/datum/sprite_accessory/frills)
	feature_list[FEATURE_HORNS] = INIT_ACCESSORY(/datum/sprite_accessory/horns)
	feature_list[FEATURE_LIZARD_MARKINGS] = INIT_ACCESSORY(/datum/sprite_accessory/lizard_markings)
	feature_list[FEATURE_SNOUT] = INIT_ACCESSORY(/datum/sprite_accessory/snouts)
	feature_list[FEATURE_SPINES] = INIT_ACCESSORY(/datum/sprite_accessory/spines)
	feature_list[FEATURE_TAIL_LIZARD] = INIT_OPTIONAL_ACCESSORY(/datum/sprite_accessory/tails/lizard)
	feature_list[FEATURE_LEGS] = INIT_ACCESSORY(/datum/sprite_accessory/legs)
	// moths
	feature_list[FEATURE_MOTH_WINGS] = INIT_ACCESSORY(/datum/sprite_accessory/moth_wings)
	feature_list[FEATURE_MOTH_ANTENNAE] = INIT_ACCESSORY(/datum/sprite_accessory/moth_antennae)
	feature_list[FEATURE_MOTH_MARKINGS] = INIT_ACCESSORY(/datum/sprite_accessory/moth_markings)
	// generic wings
	feature_list[FEATURE_WINGS] = INIT_ACCESSORY(/datum/sprite_accessory/wings)
	feature_list[FEATURE_WINGS_OPEN] = INIT_ACCESSORY(/datum/sprite_accessory/wings_open)
	// generic features
	feature_list[FEATURE_MUSH_CAP] = INIT_ACCESSORY(/datum/sprite_accessory/caps)
	feature_list[FEATURE_POD_HAIR] = INIT_ACCESSORY(/datum/sprite_accessory/pod_hair)
	feature_list[FEATURE_TAIL_FISH] = INIT_ACCESSORY(/datum/sprite_accessory/tails/fish)
	feature_list[FEATURE_TAIL_MONKEY] = INIT_ACCESSORY(/datum/sprite_accessory/tails/monkey)
	feature_list[FEATURE_TAIL_SHADEKIN] = INIT_OPTIONAL_ACCESSORY(/datum/sprite_accessory/tails/shadekin)
	feature_list[FEATURE_EARS_SHADEKIN] = INIT_ACCESSORY(/datum/sprite_accessory/ears/shadekin)
	feature_list[FEATURE_ETHEREAL_HORNS] = INIT_ACCESSORY(/datum/sprite_accessory/ethereal_horns)
	feature_list[FEATURE_ETHEREAL_TAIL] = INIT_ACCESSORY(/datum/sprite_accessory/tails/ethereal)
	feature_list[FEATURE_APID_ANTENNA] = INIT_ACCESSORY(/datum/sprite_accessory/apid_antenna)
	feature_list[FEATURE_APID_WINGS] = INIT_ACCESSORY(/datum/sprite_accessory/apid_wings)
	feature_list[FEATURE_IPC_SCREEN] = INIT_ACCESSORY(/datum/sprite_accessory/ipc_screens)
	feature_list[FEATURE_IPC_ANTENNA] = INIT_ACCESSORY(/datum/sprite_accessory/ipc_antennas)
	feature_list[FEATURE_IPC_CHASSIS] = INIT_ACCESSORY(/datum/sprite_accessory/ipc_chassis)
	feature_list[FEATURE_ANIME_TOP] = INIT_ACCESSORY(/datum/sprite_accessory/anime_head)
	feature_list[FEATURE_ANIME_MIDDLE] = INIT_ACCESSORY(/datum/sprite_accessory/anime_middle)
	feature_list[FEATURE_ANIME_BOTTOM] = INIT_ACCESSORY(/datum/sprite_accessory/anime_bottom)
	feature_list[FEATURE_ANIME_HALO] = INIT_ACCESSORY(/datum/sprite_accessory/anime_halo)
	feature_list[FEATURE_ARACHNID_APPENDAGES] = INIT_ACCESSORY(/datum/sprite_accessory/arachnid_appendages)
	feature_list[FEATURE_ARACHNID_CHELICERAE] = INIT_ACCESSORY(/datum/sprite_accessory/arachnid_chelicerae)
	feature_list[FEATURE_GOBLIN_EARS] = INIT_ACCESSORY(/datum/sprite_accessory/goblin_ears)
	feature_list[FEATURE_GOBLIN_NOSE] = INIT_ACCESSORY(/datum/sprite_accessory/goblin_nose)
	feature_list[FEATURE_FLORAN_LEAVES] = INIT_ACCESSORY(/datum/sprite_accessory/floran_leaves)
	feature_list[FEATURE_SATYR_FLUFF] = INIT_ACCESSORY(/datum/sprite_accessory/satyr_fluff)
	feature_list[FEATURE_SATYR_TAIL] = INIT_ACCESSORY(/datum/sprite_accessory/satyr_tail)
	feature_list[FEATURE_SATYR_HORNS] = INIT_ACCESSORY(/datum/sprite_accessory/satyr_horns)
	feature_list[FEATURE_ONI_TAIL] = INIT_ACCESSORY(/datum/sprite_accessory/oni_tail)
	feature_list[FEATURE_ONI_WINGS] = INIT_ACCESSORY(/datum/sprite_accessory/oni_wings)
	feature_list[FEATURE_ONI_HORNS] = INIT_ACCESSORY(/datum/sprite_accessory/oni_horns)
	feature_list[FEATURE_ARM_WINGS] = INIT_ACCESSORY(/datum/sprite_accessory/arm_wings)
	feature_list[FEATURE_ARM_WINGS_OPEN] = INIT_ACCESSORY(/datum/sprite_accessory/arm_wingsopen)
	feature_list[FEATURE_TAIL_AVIAN] = INIT_ACCESSORY(/datum/sprite_accessory/tails/avian)
	feature_list[FEATURE_EARS_AVIAN] = INIT_ACCESSORY(/datum/sprite_accessory/plumage)

/// This proc just initializes all /datum/sprite_accessory/hair_gradient into an list indexed by gradient-style name
/datum/controller/subsystem/accessories/proc/init_hair_gradients()
	hair_gradients_list = list()
	facial_hair_gradients_list = list()
	for(var/path in subtypesof(/datum/sprite_accessory/gradient))
		var/datum/sprite_accessory/gradient/gradient = new path
		if(gradient.gradient_category & GRADIENT_APPLIES_TO_HAIR)
			hair_gradients_list[gradient.name] = gradient
		if(gradient.gradient_category & GRADIENT_APPLIES_TO_FACIAL_HAIR)
			facial_hair_gradients_list[gradient.name] = gradient

/datum/controller/subsystem/accessories/proc/init_limb_markings()
	limb_markings = list()
	// icon_exists() reads a GLOB cache, and GLOB doesn't exist yet this early
	var/list/states_by_icon = list()
	for(var/datum/limb_marking/marking_type as anything in subtypesof(/datum/limb_marking))
		if(isnull(initial(marking_type.name)))
			continue
		var/datum/limb_marking/marking = new marking_type
		var/list/states = states_by_icon["[marking.icon]"]
		if(isnull(states))
			states = list()
			for(var/state in icon_states(marking.icon))
				states[state] = TRUE
			states_by_icon["[marking.icon]"] = states
		marking.icon_states = states
		limb_markings[marking.name] = marking

	limb_markings_by_zone = list()
	for(var/zone in BODY_ZONES_ALL)
		var/list/names = list()
		for(var/marking_name, marking in limb_markings)
			var/datum/limb_marking/zone_marking = marking
			if(zone_marking.fits_zone(zone))
				names[marking_name] = TRUE
		limb_markings_by_zone[zone] = names

/// This reads the applicable sprite accessory datum's subtypes and adds it to the subsystem's list of sprite accessories.
/// The boolean `add_blank` argument just adds a "None" option to the list of sprite accessories, like if a felinid doesn't want a tail or something, typically good for gated-off things.
/datum/controller/subsystem/accessories/proc/init_sprite_accessory_subtypes(prototype, add_blank = FALSE, roundstart = FALSE)//Roundstart argument builds a specific list for roundstart parts where some parts may be locked
	RETURN_TYPE(/list)
	var/returnable_list = list(
		DEFAULT_SPRITE_LIST = list(),
		MALE_SPRITE_LIST = list(),
		FEMALE_SPRITE_LIST = list(),
	)

	for(var/path in subtypesof(prototype))
		if(roundstart)
			var/datum/sprite_accessory/accessory_path = path
			if(initial(accessory_path.locked))
				continue

		var/datum/sprite_accessory/accessory = new path

		if(accessory.icon_state)
			returnable_list[DEFAULT_SPRITE_LIST][accessory.name] = accessory
		else
			returnable_list[DEFAULT_SPRITE_LIST] += accessory.name

		switch(accessory.gender)
			if(MALE)
				returnable_list[MALE_SPRITE_LIST] += accessory.name
			if(FEMALE)
				returnable_list[FEMALE_SPRITE_LIST] += accessory.name
			else
				returnable_list[MALE_SPRITE_LIST] += accessory.name
				returnable_list[FEMALE_SPRITE_LIST] += accessory.name

	if(add_blank)
		returnable_list[DEFAULT_SPRITE_LIST][SPRITE_ACCESSORY_NONE] = new /datum/sprite_accessory/blank

	return returnable_list

#undef INIT_ACCESSORY
#undef INIT_OPTIONAL_ACCESSORY

#undef DEFAULT_SPRITE_LIST
#undef MALE_SPRITE_LIST
#undef FEMALE_SPRITE_LIST
