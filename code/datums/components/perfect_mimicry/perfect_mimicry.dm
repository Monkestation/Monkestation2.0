/mob/living/proc/grant_mimicry()
	if(!src.GetComponent(/datum/component/perfect_mimicry))
		src.AddComponent(/datum/component/perfect_mimicry)
/mob/living/proc/remove_mimicry()
	var/datum/component/perfect_mimicry/mimic_component = GetComponent(/datum/component/perfect_mimicry)
	if(mimic_component)
		qdel(mimic_component)

#define MOVE_DELAY_PER_WCLASS (0.2 SECONDS)
#define BASE_MOVE_DELAY (0.2 SECONDS)

/datum/component/perfect_mimicry
	dupe_mode = COMPONENT_DUPE_UNIQUE

	COOLDOWN_DECLARE(move_cooldown)
	var/atom/movable/screen/healthdoll/living/disguise/disguise_healthdoll
	var/obj/mimicked_object
	var/spoofed_flags = 0

	// Chance of playing the distortion effect per attempt.
	var/distortion_chance = 5
	// Time between distortion attempts.
	var/distortion_interval = 5 SECONDS
	var/distortion_timer_id

	// Whether or not mimic is pixel shifting. Shamelessly taken from pixel shift datum.
	var/shifting = FALSE
	// The maximum amount the disguise can be shifted.
	var/maximum_pixel_shift = 16

	// Actions given by perfect mimicry and not blocked when disguised
	var/list/mimic_action_types = list(
		/datum/action/cooldown/mimic/mimic_object,
		/datum/action/cooldown/mimic/launch_self,
	)
	// Actions managed by this component
	var/list/managed_actions = list()
	// Actions currently being blocked while disguised.
	var/list/datum/action/blocked_actions
	// What is allowed to be mimicked. Allowing everything is extremely dangerous.
	var/static/list/allowed_objects = typecacheof(list(
		/obj/item/trash,
		/obj/item/disk/nuclear,
		/obj/item/pen,
		/obj/item/dice,
		/obj/item/reagent_containers/syringe,
		/obj/item/reagent_containers/cup/beaker,
		/obj/item/reagent_containers/cup/glass,
		/obj/item/bikehorn,
		/obj/item/soap,
		/obj/item/toy/crayon,
		/obj/item/storage/toolbox,
		/obj/item/storage/backpack,
		/obj/item/storage/medkit,
		/obj/item/storage/box,
		/obj/item/storage/briefcase,
		/obj/item/storage/pill_bottle,
		/obj/item/storage/belt/utility,
		/obj/item/storage/belt/medical,
		/obj/item/storage/belt/holster,
		/obj/item/storage/wallet,
		/obj/item/storage/basket,
		/obj/item/storage/bag/garment,
		/obj/item/crowbar,
		/obj/item/screwdriver,
		/obj/item/wrench,
		/obj/item/wirecutters,
		/obj/item/multitool,
		/obj/item/analyzer,
		/obj/item/t_scanner,
		/obj/item/boxcutter,
		/obj/item/clothing/shoes/sneakers,
		/obj/item/clothing/shoes/laceup,
		/obj/item/clothing/shoes/sandal,
		/obj/item/clothing/shoes/colorable_sandals,
		/obj/item/clothing/shoes/combat,
		/obj/item/clothing/shoes/jackboots,
		/obj/item/clothing/shoes/workboots,
		/obj/item/clothing/shoes/winterboots,
		/obj/item/clothing/shoes/russian,
		/obj/item/clothing/shoes/angel,
		/obj/item/clothing/shoes/devil,
		/obj/item/clothing/shoes/griffin,
		/obj/item/clothing/shoes/civilprotection_boots,
		/obj/item/clothing/shoes/jungleboots,
		/obj/item/clothing/shoes/discoshoes,
		/obj/item/clothing/shoes/kim,
		/obj/item/clothing/shoes/pirate,
		/obj/item/clothing/shoes/admiral,
		/obj/item/clothing/shoes/roman,
		/obj/item/clothing/shoes/singery,
		/obj/item/clothing/shoes/singerb,
		/obj/item/clothing/shoes/bronze,
		/obj/item/clothing/shoes/cookflops,
		/obj/item/clothing/shoes/jackbros,
		/obj/item/clothing/shoes/swagshoes,
		/obj/item/clothing/shoes/glow,
		/obj/item/clothing/shoes/saints,
		/obj/item/clothing/shoes/flowery,
		/obj/item/clothing/shoes/starry,
		/obj/item/clothing/shoes/kris,
		/obj/item/clothing/shoes/dio,
		/obj/item/clothing/shoes/phantom,
		/obj/item/clothing/shoes/morningstar,
		/obj/item/clothing/shoes/driscoll,
		/obj/item/clothing/shoes/cowboyboots,
		/obj/item/clothing/shoes/crueltysquad_shoes,
		/obj/item/clothing/shoes/bb_slippers,
		/obj/item/clothing/shoes/heels,
		/obj/item/clothing/shoes/ballheels,
		/obj/item/clothing/shoes/colorable_laceups,
		/obj/item/clothing/shoes/divine_archer,
		/obj/item/clothing/shoes/wraps,
		/obj/item/clothing/shoes/high_heels,
		/obj/item/clothing/shoes/fancy_heels,
		/obj/item/clothing/shoes/kimshoes,
		/obj/item/clothing/shoes/sports,
		/obj/item/clothing/shoes/bone_greaves,
		/obj/item/clothing/shoes/invicible_invisible,
		/obj/item/clothing/shoes/costume_2021/infinity_shoes,
		/obj/item/clothing/shoes/galoshes,
		/obj/item/clothing/shoes/clown_shoes,
		/obj/item/clothing/neck/scarf,
		/obj/item/clothing/neck/bowtie,
		/obj/item/clothing/neck/tie,
		/obj/item/clothing/neck/large_scarf,
		/obj/item/clothing/neck/infinity_scarf,
		/obj/item/clothing/neck/face_scarf,
		/obj/item/clothing/neck/maid,
		/obj/item/clothing/neck/maid_neck_cover,
		/obj/item/clothing/neck/kris,
		/obj/item/clothing/neck/ralsei,
		/obj/item/clothing/neck/ascot,
		/obj/item/clothing/neck/shawl,
		/obj/item/clothing/neck/mantle,
		/obj/item/clothing/neck/chaplain,
		/obj/item/clothing/neck/cloak,
		/obj/item/clothing/neck/polycloak,
		/obj/item/clothing/neck/boatcloak,
		/obj/item/clothing/neck/knightcloak,
		/obj/item/clothing/neck/hornetcloak,
		/obj/item/clothing/neck/beecloak,
		/obj/item/clothing/neck/worldchampioncape,
		/obj/item/clothing/neck/helldivercape,
		/obj/item/clothing/neck/linjacket,
		/obj/item/clothing/neck/straw_coat,
		/obj/item/clothing/neck/robe_cape,
		/obj/item/clothing/neck/wide_cape,
		/obj/item/clothing/neck/long_cape,
		/obj/item/clothing/neck/cowboylea,
		/obj/item/clothing/neck/ranger_poncho,
		/obj/item/clothing/neck/trans,
		/obj/item/clothing/neck/pan,
		/obj/item/clothing/neck/les,
		/obj/item/clothing/neck/intersex,
		/obj/item/clothing/neck/gay,
		/obj/item/clothing/neck/enby,
		/obj/item/clothing/neck/bi,
		/obj/item/clothing/neck/aro,
		/obj/item/clothing/neck/ace,
		/obj/item/clothing/neck/stethoscope,
		/obj/item/clothing/neck/petcollar,
		/obj/item/clothing/neck/beads,
		/obj/item/clothing/neck/necklace/dope,
		/obj/item/clothing/neck/fake_heretic_amulet,
		/obj/item/clothing/neck/whitebeard,
		/obj/item/clothing/neck/bell,
		/obj/item/clothing/neck/mist_cloak,
		/obj/item/clothing/neck/linen_tombstone_shroud,
		/obj/item/clothing/neck/donatorwhitefurshawl,
		/obj/item/clothing/neck/clown_king_cloak,
		/obj/item/clothing/neck/flavafloh_commissar_jacket,
		/obj/item/clothing/neck/flower_collar,
		/obj/item/clothing/mask/bandana,
		/obj/item/clothing/mask/surgical,
		/obj/item/clothing/under,
		/obj/item/flashlight,
		/obj/item/pushbroom,
		/obj/item/mop,
		/obj/item/binoculars,
		/obj/item/megaphone,
		/obj/item/geiger_counter,
		/obj/item/gps,
		/obj/item/retractor,
		/obj/item/hemostat,
		/obj/item/cautery,
		/obj/item/surgicaldrill,
		/obj/item/scalpel,
		/obj/item/circular_saw,
		/obj/item/bonesetter,
		/obj/item/surgical_drapes,
		/obj/item/blood_filter,
		/obj/item/healthanalyzer,
		/obj/item/breathing_bag,
		/obj/item/reagent_containers/cup/bottle,
		/obj/item/clothing/gloves/color,
		/obj/item/clothing/gloves/fingerless,
		/obj/item/clothing/gloves/butler,
		/obj/item/clothing/gloves/maid,
		/obj/item/clothing/gloves/latex,
		/obj/item/clothing/gloves/botanic_leather,
		/obj/item/clothing/gloves/cut,
		/obj/item/clothing/gloves/chief_engineer,
		/obj/item/clothing/gloves/kim,
		/obj/item/clothing/gloves/flowery,
		/obj/item/clothing/gloves/starry,
		/obj/item/clothing/gloves/wristlets,
		/obj/item/clothing/gloves/kris,
		/obj/item/clothing/gloves/crueltysquad_gloves,
		/obj/item/clothing/gloves/civilprotection_gloves,
		/obj/item/clothing/gloves/admiral,
		/obj/item/clothing/gloves/peculiar_watch,
		/obj/item/clothing/gloves/bracer,
		/obj/item/clothing/gloves/combat,
		/obj/item/clothing/gloves/radio,
		/obj/item/clothing/gloves/race,
		/obj/item/clothing/gloves/captain,
		/obj/item/clothing/gloves/tinkerer,
		/obj/item/clothing/gloves/atmos,
		/obj/item/clothing/gloves/frontier_colonist,
		/obj/item/clothing/gloves/divine_archer,
		/obj/item/clothing/glasses/monocle,
		/obj/item/clothing/glasses/blindfold,
		/obj/item/clothing/glasses/sunglasses,
		/obj/item/clothing/glasses/eyepatch,
		/obj/item/clothing/glasses/trickblindfold,
		/obj/item/clothing/glasses/thin,
		/obj/item/clothing/glasses/kim,
		/obj/item/clothing/glasses/biker,
		/obj/item/clothing/glasses/fake_sunglasses,
		/obj/item/clothing/glasses/cold,
		/obj/item/clothing/glasses/heat,
		/obj/item/clothing/glasses/orange,
		/obj/item/clothing/glasses/red,
		/obj/item/clothing/glasses/geist_gazers,
		/obj/item/clothing/glasses/psych,
		/obj/item/clothing/glasses/osi,
		/obj/item/clothing/glasses/phantom,
		/obj/item/clothing/glasses/ralsei,
		/obj/item/clothing/glasses/crueltysquad_glasses,
		/obj/item/clothing/glasses/nightmare_vision,
		/obj/item/clothing/glasses/rosecolored,
		/obj/item/clothing/glasses/gold_aviators,
		/obj/item/clothing/glasses/science,
		/obj/item/clothing/glasses/night,
		/obj/item/clothing/glasses/meson,
		/obj/item/clothing/glasses/material,
		/obj/item/clothing/glasses/thermal,
		/obj/item/clothing/glasses/welding,
		/obj/item/clothing/glasses/hud/health,
		/obj/item/clothing/glasses/hud/security,
		/obj/item/clothing/glasses/hud/diagnostic,
		/obj/item/clothing/glasses/hud/toggle,
		/obj/item/clothing/glasses/hud/spacecop,
		/obj/item/stamp,
		/obj/item/spess_knife,
		/obj/item/reagent_containers/medipen,
		/obj/item/toy/plush,
		/obj/item/knife/combat,
		/obj/item/knife/throwing,
		/obj/item/throwing_star,
		/obj/item/hatchet,
		/obj/item/spear,
		/obj/item/stake,
		/obj/item/card/id,
	))
	// What is blocked. Used when using the whitelist blocks a problematic subtype.
	var/static/list/blocked_objects = typecacheof(list(
		/obj/item/trash/bee,
		/obj/item/pen/edagger,
		/obj/item/pen/destroyer,
		/obj/item/pen/survival,
		/obj/item/pen/screwdriver,
		/obj/item/pen/red/security,
		/obj/item/pen/fountain/captain,
		/obj/item/dice/d20/fate,
		/obj/item/soap/omega,
		/obj/item/toy/crayon/spraycan,
		/obj/item/toy/crayon/mime,
		/obj/item/toy/crayon/rainbow,
		/obj/item/reagent_containers/cup/glass/bottle,
		/obj/item/storage/toolbox/guncase,
		/obj/item/storage/backpack/holding,
		/obj/item/storage/backpack/santabag,
		/obj/item/storage/backpack/meat,
		/obj/item/storage/backpack/duffelbag/cursed,
		/obj/item/storage/backpack/satchel/flat,
		/obj/item/storage/box/papersack,
		/obj/item/analyzer/ranged,
		/obj/item/flashlight/flare,
		/obj/item/flashlight/spotlight,
		/obj/item/flashlight/eyelight,
		/obj/item/flashlight/emp,
		/obj/item/flashlight/lamp/space_bubble,
		/obj/item/mop/advanced,
		/obj/item/gps/security,
		/obj/item/gps/visible_debug,
		/obj/item/gps/pai,
		/obj/item/retractor/augment,
		/obj/item/hemostat/augment,
		/obj/item/cautery/augment,
		/obj/item/surgicaldrill/augment,
		/obj/item/scalpel/augment,
		/obj/item/circular_saw/augment,
		/obj/item/retractor/cyborg,
		/obj/item/hemostat/cyborg,
		/obj/item/cautery/cyborg,
		/obj/item/surgicaldrill/cyborg,
		/obj/item/scalpel/cyborg,
		/obj/item/circular_saw/cyborg,
		/obj/item/bonesetter/cyborg,
		/obj/item/surgical_drapes/cyborg,
		/obj/item/healthanalyzer/cyborg,
		/obj/item/clothing/gloves/color/yellow/sprayon,
		/obj/item/clothing/gloves/color/yellow/power_gloves,
		/obj/item/clothing/gloves/color/white/cluwne,
		/obj/item/clothing/gloves/fingerless/punch_mitts,
		/obj/item/clothing/gloves/fingerless/blutigen_wraps,
		/obj/item/clothing/shoes/sneakers/orange,
		/obj/item/clothing/shoes/combat/coldres,
		/obj/item/clothing/shoes/jackboots/colonial,
		/obj/item/clothing/shoes/winterboots/ice_boots/ice_trail,
		/obj/item/clothing/shoes/clown_shoes/banana_shoes,
		/obj/item/clothing/shoes/clown_shoes/cluwne/cursed,
		/obj/item/clothing/shoes/clown_shoes/orchestra,
		/obj/item/clothing/shoes/clown_shoes/combat,
		/obj/item/clothing/glasses/eyepatch/medical/chuuni,
		/obj/item/clothing/glasses/welding/steampunk_goggles,
		/obj/item/clothing/glasses/meson/engine,
		/obj/item/clothing/glasses/sunglasses/pathology,
		/obj/item/clothing/glasses/night/pathology,
		/obj/item/clothing/glasses/thermal/chameleon,
		/obj/item/clothing/glasses/hud/security/chameleon,
		/obj/item/clothing/glasses/hud/security/sunglasses/normal/spy,
		/obj/item/clothing/glasses/hud/health/night/cultblind,
		/obj/item/clothing/glasses/trickblindfold/obsolete,
		/obj/item/clothing/glasses/sunglasses/robohand,
		/obj/item/clothing/glasses/sunglasses/oval,
		/obj/item/clothing/neck/tie/disco,
		/obj/item/clothing/neck/necklace/dope/merchant,
		/obj/item/clothing/neck/cloak/syndicate,
		/obj/item/clothing/neck/cloak/skill_reward,
		/obj/item/clothing/under/plasmaman,
		/obj/item/clothing/under/chameleon,
		/obj/item/clothing/under/costume/kilt/highlander,
		/obj/item/clothing/under/color/black/ghost,
		/obj/item/clothing/under/color/random,
		/obj/item/clothing/under/color/jumpskirt/random,
		/obj/item/clothing/under/syndicate/tacticool,
		/obj/item/clothing/under/costume/maid,
		/obj/item/clothing/under/syndicate/skirt/maid,
		/obj/item/stamp/head,
		/obj/item/stamp/qm,
		/obj/item/stamp/centcom,
		/obj/item/stamp/syndicate,
		/obj/item/reagent_containers/medipen/ancient,
		/obj/item/toy/plush/carpplushie/dehy_carp,
		/obj/item/toy/plush/ratplush,
		/obj/item/toy/plush/narplush,
		/obj/item/toy/plush/argemia,
		/obj/item/toy/plush/admin/aster,
		/obj/item/toy/plush/admin/jackary,
		/obj/item/toy/plush/admin/wolfnaster,
		/obj/item/toy/plush/lobotomy/yuri,
		/obj/item/toy/plush/shrimp,
		/obj/item/knife/combat/cyborg,
		/obj/item/spear/explosive,
		/obj/item/spear/grey_tide,
		/obj/item/card/id/departmental_budget,
		/obj/item/card/id/advanced/debug,
		/obj/item/card/id/advanced/prisoner,
	))
	// Traits applied to mob during disguise.
	var/list/applied_mob_traits = list(
		TRAIT_HANDS_BLOCKED,
		TRAIT_UI_BLOCKED,
		TRAIT_PULL_BLOCKED,
		TRAIT_NOBREATH,
		TRAIT_RESISTHIGHPRESSURE,
		TRAIT_RESISTLOWPRESSURE,
		TRAIT_NO_TELEPORT
		)

/datum/component/perfect_mimicry/Initialize()
	. = ..()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/perfect_mimicry/Destroy(force)
	for(var/action_type in managed_actions)
		var/datum/action/existing_action = managed_actions[action_type]
		if(QDELETED(existing_action))
			continue
		UnregisterSignal(existing_action, COMSIG_QDELETING)
		qdel(existing_action)
	managed_actions.Cut()
	stop_mimicry()
	COOLDOWN_RESET(src, move_cooldown)
	return ..()

/datum/component/perfect_mimicry/RegisterWithParent()
	for(var/action_type in mimic_action_types)
		var/datum/action/existing_action = managed_actions[action_type]
		if(QDELETED(existing_action))
			create_mimic_action(action_type)
		else
			existing_action.Grant(parent)

/datum/component/perfect_mimicry/proc/create_mimic_action(action_type)
	if(!(action_type in mimic_action_types))
		return null
	var/datum/action/existing_action = managed_actions[action_type]
	if(!QDELETED(existing_action))
		return existing_action
	var/datum/action/new_action = new action_type(src)
	if(QDELETED(new_action))
		return null

	managed_actions[action_type] = new_action
	RegisterSignal(new_action, COMSIG_QDELETING, PROC_REF(on_mimic_action_deleted))
	new_action.Grant(parent)

	if(istype(new_action, /datum/action/cooldown/mimic)) // Update mimic status based on disguise status
		var/datum/action/cooldown/mimic/mimic_action = new_action
		mimic_action.update_disguise_state(mimicked_object)
	return new_action

/datum/component/perfect_mimicry/proc/on_mimic_action_deleted(datum/source)
	SIGNAL_HANDLER

	if(QDELETED(src))
		return

	var/datum/action/old_action = source
	if(managed_actions[old_action.type] != old_action)
		return

	var/remaining_cooldown = 0
	if(mimicked_object && istype(old_action, /datum/action/cooldown/mimic/mimic_object))
		var/datum/action/cooldown/mimic/mimic_object/mimic_action = old_action
		remaining_cooldown = mimic_action.cooldown_after_use
	else if(istype(old_action, /datum/action/cooldown))
		var/datum/action/cooldown/cooldown_action = old_action
		remaining_cooldown = max(0, cooldown_action.next_use_time - world.time)

	UnregisterSignal(source, COMSIG_QDELETING)
	managed_actions -= old_action.type
	addtimer(CALLBACK(src, PROC_REF(restore_mimic_action), old_action.type, remaining_cooldown), 1)

/datum/component/perfect_mimicry/proc/restore_mimic_action(action_type, remaining_cooldown = 0)
	if(QDELETED(src) || QDELETED(parent))
		return
	var/datum/action/existing_action = managed_actions[action_type]
	if(!QDELETED(existing_action))
		return

	var/datum/action/new_action = create_mimic_action(action_type)
	if(remaining_cooldown > 0 && istype(new_action, /datum/action/cooldown))
		var/datum/action/cooldown/cooldown_action = new_action
		cooldown_action.StartCooldown(remaining_cooldown)

/// Register action restrictions when entering disguise.
/datum/component/perfect_mimicry/proc/block_actions()
	var/mob/living/mimic = parent

	// Cancel any previously selected ability, except our own Mimic action.
	var/datum/action/cooldown/selected_action = mimic.click_intercept
	if(selected_action && managed_actions[selected_action.type] != selected_action)
		selected_action.unset_click_ability(mimic, refund_cooldown = FALSE)

	RegisterSignal(mimic, COMSIG_MOB_GRANTED_ACTION, PROC_REF(on_action_granted))
	RegisterSignal(mimic, COMSIG_MOB_REMOVED_ACTION, PROC_REF(on_action_removed))

	for(var/datum/action/action as anything in mimic.actions)
		on_action_granted(mimic, action)

/// Remove action restrictions when leaving disguise.
/datum/component/perfect_mimicry/proc/unblock_actions()
	var/mob/living/mimic = parent

	UnregisterSignal(mimic, list(
		COMSIG_MOB_GRANTED_ACTION,
		COMSIG_MOB_REMOVED_ACTION
	))

	for(var/datum/action/action as anything in blocked_actions)
		UnregisterSignal(action, COMSIG_ACTION_TRIGGER)

	LAZYNULL(blocked_actions)

/// Register a newly granted action for blocking.
/datum/component/perfect_mimicry/proc/on_action_granted(datum/source, datum/action/action)
	SIGNAL_HANDLER

	if(!mimicked_object || QDELETED(action))
		return
	if(action.owner != parent)
		return

	// Never block actions maintained by this component.
	if(managed_actions[action.type] == action)
		return

	if(action in blocked_actions)
		return

	RegisterSignal(action, COMSIG_ACTION_TRIGGER, PROC_REF(on_action_triggered))
	LAZYADD(blocked_actions, action)

/// Stop tracking actions that are removed from the mob.
/datum/component/perfect_mimicry/proc/on_action_removed(datum/source, datum/action/action)
	SIGNAL_HANDLER

	if(!(action in blocked_actions))
		return

	UnregisterSignal(action, COMSIG_ACTION_TRIGGER)
	LAZYREMOVE(blocked_actions, action)

/// Prevent other actions from activating while disguised.
/datum/component/perfect_mimicry/proc/on_action_triggered(datum/source, datum/action/action)
	SIGNAL_HANDLER

	if(!mimicked_object)
		return

	var/mob/living/mimic = parent
	mimic.balloon_alert(mimic, "can't use abilities while disguised!")
	return COMPONENT_ACTION_BLOCK_TRIGGER

/// Notify managed mimic type actions of a disguise state change.
/datum/component/perfect_mimicry/proc/update_mimic_actions()
	for(var/action_type in managed_actions)
		var/datum/action/cooldown/mimic/mimic_action = managed_actions[action_type]
		if(QDELETED(mimic_action) || !istype(mimic_action))
			continue

		mimic_action.update_disguise_state(mimicked_object)

/// Called when the current disguise is deleted externally.
/datum/component/perfect_mimicry/proc/on_object_qdel(datum/source, force)
	SIGNAL_HANDLER
	if(source != mimicked_object)
		return
	if(!stop_mimicry())
		return
	var/datum/action/cooldown/mimic/mimic_object/mimic_ability = managed_actions[/datum/action/cooldown/mimic/mimic_object]
	if(QDELETED(mimic_ability))
		return
	mimic_ability.StartCooldown(mimic_ability.cooldown_after_use)

/datum/component/perfect_mimicry/proc/on_dropped(obj/item/source, mob/dropper)
	SIGNAL_HANDLER
	if(source != mimicked_object)
		return

	var/mob/living/mimic = parent
	mimic.reset_perspective(get_turf(mimicked_object))
	addtimer(CALLBACK(src, PROC_REF(restore_mimic_perspective)), 1)

/// Fix for keeping camera on the mimic disguise for clients < 516.1684
/datum/component/perfect_mimicry/proc/restore_mimic_perspective()
	if(QDELETED(src) || QDELETED(mimicked_object))
		return

	var/mob/living/mimic = parent
	if(QDELETED(mimic) || !mimic.client || mimic.loc != mimicked_object)
		return

	mimic.reset_perspective()

/datum/component/perfect_mimicry/proc/override_examine_flags(datum/source, mob/user)
	SIGNAL_HANDLER
	return spoofed_flags | EXAMINE_RESISTANCE_OVERRIDE

/datum/component/perfect_mimicry/proc/stop_mob_shifting()
	SIGNAL_HANDLER

	return COMSIG_KB_ACTIVATED // Stops the normal pixel shifting from activating

/datum/component/perfect_mimicry/proc/item_pixel_shift_down()
	SIGNAL_HANDLER

	shifting = TRUE
	return COMSIG_KB_ACTIVATED

/datum/component/perfect_mimicry/proc/item_pixel_shift_up()
	SIGNAL_HANDLER

	shifting = FALSE

/// Handles mimic moving while disguised or pixel shifting the disguise.
/datum/component/perfect_mimicry/proc/on_user_move(obj/moved_source, mob/user_moving, direction)
	SIGNAL_HANDLER

	if(!isturf(moved_source.loc) || moved_source.throwing)
		return COMSIG_BLOCK_RELAYMOVE
	if(shifting)
		if(QDELETED(src))
			return COMSIG_BLOCK_RELAYMOVE
		switch(direction)
			if(NORTH)
				if(moved_source.pixel_y < maximum_pixel_shift + moved_source.base_pixel_y)
					moved_source.pixel_y++
			if(EAST)
				if(moved_source.pixel_x < maximum_pixel_shift + moved_source.base_pixel_x)
					moved_source.pixel_x++
			if(SOUTH)
				if(moved_source.pixel_y > -maximum_pixel_shift + moved_source.base_pixel_y)
					moved_source.pixel_y--
			if(WEST)
				if(moved_source.pixel_x > -maximum_pixel_shift + moved_source.base_pixel_x)
					moved_source.pixel_x--
		return COMSIG_BLOCK_RELAYMOVE

	if(!COOLDOWN_FINISHED(src, move_cooldown))
		return COMSIG_BLOCK_RELAYMOVE
	var/turf/next = get_step(moved_source, direction)
	var/turf/current = get_turf(moved_source)
	if(!istype(next) || !istype(current))
		return COMSIG_BLOCK_RELAYMOVE

	step(moved_source, direction)
	var/last_move_diagonal = ((direction & (direction - 1)) && (moved_source.loc == next))
	if(isitem(moved_source))
		var/obj/item/disguise = moved_source
		COOLDOWN_START(src, move_cooldown, (BASE_MOVE_DELAY + (disguise.w_class * MOVE_DELAY_PER_WCLASS)) *  (last_move_diagonal ? 2 : 1))
	else
		COOLDOWN_START(src, move_cooldown, ((last_move_diagonal ? 1 : 0.5)) SECONDS)

	if(QDELETED(src))
		return COMSIG_BLOCK_RELAYMOVE
	return TRUE

/// Can attack mimic disguises when in harm state
/datum/component/perfect_mimicry/proc/on_item_interaction(obj/attacked_source, mob/living/user, obj/item/tool, list/modifiers)
	SIGNAL_HANDLER

	if(user?.istate & (ISTATE_HARM))
		return ITEM_INTERACT_SKIP_TO_ATTACK
	return NONE

/// Ensures special items like clothing are destroyed when their integrity reaches 0
/datum/component/perfect_mimicry/proc/on_object_destruction(obj/source, damage_flag)
	SIGNAL_HANDLER

	if(source != mimicked_object || QDELETED(source))
		return

	if(istype(source, /obj/item/clothing))
		var/obj/item/clothing/clothing = source
		if(clothing.damaged_clothes == CLOTHING_SHREDDED)
			QDEL_IN(clothing, 1) // To allow trait clean up code like glasses.

/datum/component/perfect_mimicry/proc/transfer_damage(datum/source, damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armour_penetration)
	SIGNAL_HANDLER
	if(!damage_amount)
		return
	if(isliving(parent))
		var/mob/living/living_owner = parent
		living_owner.apply_damage(damage_amount, damage_type, null, 0, FALSE, TRUE, 0, 0, NONE, attack_dir)

/// Prey reference and maybe stun effect later. Or special revealing alternatives.
/datum/component/perfect_mimicry/proc/on_hit_projectile(obj/source, obj/projectile/projectile)
	SIGNAL_HANDLER

	if(source != mimicked_object)
		return
	if(!istype(projectile, /obj/projectile/bullet/foam_dart))
		return

	var/obj/projectile/bullet/foam_dart/dart = projectile
	if(!istype(dart.fired_from, /obj/item/gun/ballistic/shotgun/toy/crossbow))
		return

	var/obj/item/gun/ballistic/shotgun/toy/crossbow/crossbow = dart.fired_from
	if(crossbow.name == initial(crossbow.name))
		crossbow.name = "huntress boltcaster"
		crossbow.desc = "An ordinary toy crossbow that fires harmless foam darts. Yet somehow, they have a peculiar way of revealing the truth."

	addtimer(CALLBACK(src, PROC_REF(on_object_qdel), source), 1)

/datum/component/perfect_mimicry/proc/handle_emote(mob/living/source, key, params, type_override, intentional)
	SIGNAL_HANDLER

	if(key != "me")
		return
	if(QDELETED(mimicked_object))
		return COMPONENT_CANT_EMOTE
	if(!params)
		return COMPONENT_CANT_EMOTE
	if(source.client)
		source.log_message(params, LOG_EMOTE)

	mimicked_object.manual_emote(params, log_emote = FALSE)
	return COMPONENT_CANT_EMOTE

/datum/component/perfect_mimicry/proc/handle_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER

	if(QDELETED(mimicked_object)) // Return early and prevent speech. Object cleanup should be happening.
		speech_args[SPEECH_MESSAGE] = ""
		return

	mimicked_object.say(speech_args[SPEECH_MESSAGE], speech_args[SPEECH_BUBBLE_TYPE], \
	speech_args[SPEECH_SPANS], speech_args[SPEECH_SANITIZE], speech_args[SPEECH_LANGUAGE], \
	speech_args[SPEECH_IGNORE_SPAM], speech_args[SPEECH_FORCED], speech_args[SPEECH_FILTERPROOF], \
	speech_args[SPEECH_RANGE], speech_args[SPEECH_SAYMODE], sanitize = FALSE)

	speech_args[SPEECH_MESSAGE] = ""

/datum/component/perfect_mimicry/proc/on_stat_change(mob/living/victim, new_stat)
	SIGNAL_HANDLER

	if(victim != parent)
		return
	if(new_stat < SOFT_CRIT)
		return
	if(!stop_mimicry())
		return
	var/datum/action/cooldown/mimic/mimic_object/mimic_ability = managed_actions[/datum/action/cooldown/mimic/mimic_object]
	if(QDELETED(mimic_ability))
		return
	mimic_ability.StartCooldown(mimic_ability.cooldown_after_use)

/datum/component/perfect_mimicry/proc/on_disguise_integrity_changed(obj/source, old_value, new_value)
	SIGNAL_HANDLER

	if(!disguise_healthdoll || source != mimicked_object)
		return

	disguise_healthdoll.update_disguise_integrity(source.get_integrity_percentage())

/datum/component/perfect_mimicry/proc/show_disguise_healthdoll()
	var/mob/living/mimic = parent
	var/datum/hud/mimic_hud = mimic.hud_used
	if(!mimic_hud?.healthdoll || disguise_healthdoll)
		return

	disguise_healthdoll = new(null, mimic_hud)
	disguise_healthdoll.set_disguise_icon(mimicked_object)
	disguise_healthdoll.update_disguise_integrity(mimicked_object.get_integrity_percentage())
	if(ishuman(mimic))
		disguise_healthdoll.screen_loc = "EAST-2:28,CENTER-2:17"
	else
		disguise_healthdoll.screen_loc = "EAST-2:28,CENTER-1:15"
	mimic_hud.infodisplay += disguise_healthdoll

	if(mimic_hud.hud_version != HUD_STYLE_NOHUD && mimic.client)
		mimic.client.screen += disguise_healthdoll

/datum/component/perfect_mimicry/proc/hide_disguise_healthdoll()
	if(!disguise_healthdoll)
		return

	var/mob/living/mimic = parent
	if(mimic.hud_used)
		mimic.hud_used.infodisplay -= disguise_healthdoll
	if(mimic.client)
		mimic.client.screen -= disguise_healthdoll

	QDEL_NULL(disguise_healthdoll)

/datum/component/perfect_mimicry/proc/is_allowed_object(atom/mimic_target)
	if(!isitem(mimic_target))
		return FALSE
	if(!mimic_target.uses_integrity)
		return FALSE
	if(mimic_target.flags_1 & HOLOGRAM_1)
		return FALSE
	var/obj/item/item_to_mimic = mimic_target
	if(item_to_mimic.item_flags & ABSTRACT)
		return FALSE
	if(is_type_in_typecache(item_to_mimic, blocked_objects))
		return FALSE
	if(!is_type_in_typecache(item_to_mimic, allowed_objects))
		return FALSE
	return TRUE

/datum/component/perfect_mimicry/proc/can_start_mimicry(atom/mimic_target)
	var/mob/living/mimic = parent

	if(!istype(mimic) || QDELETED(mimic))
		return FALSE
	if(mimic_target == mimic)
		to_chat(mimic, span_notice("You cannot mimic yourself."))
		return FALSE
	if(!isobj(mimic_target) || QDELETED(mimic_target))
		return FALSE
	if(get_dist(mimic, mimic_target) > 3)
		to_chat(mimic, span_notice("[mimic_target.name] is too far away."))
		return FALSE
	if(!is_allowed_object(mimic_target))
		to_chat(mimic, span_notice("[mimic_target.name] is too complex to mimic."))
		return FALSE
	if(mimic.movement_type & VENTCRAWLING)
		to_chat(mimic, span_notice("You cannot mimic objects while ventcrawling."))
		return FALSE
	return TRUE

/datum/component/perfect_mimicry/proc/can_launch_self(atom/launch_target)
	var/mob/living/mimic = parent
	if(QDELETED(mimicked_object))
		return FALSE
	if(mimicked_object.throwing || mimicked_object.anchored)
		to_chat(mimic, span_notice("You cannot launch yourself when you are already thrown or anchored."))
		return FALSE
	if(QDELETED(launch_target) || istype(launch_target, /atom/movable/screen))
		return FALSE

	var/turf/target_turf = get_turf(launch_target)
	var/turf/source_turf = get_turf(mimicked_object)
	if(!target_turf || !source_turf || target_turf.z != source_turf.z)
		return FALSE

	if(isturf(mimicked_object.loc))
		return TRUE

	if(ismob(mimicked_object.loc))
		var/mob/holder = mimicked_object.loc
		if(!isturf(holder.loc))
			return FALSE

		if(holder.get_held_index_of_item(mimicked_object))
			return TRUE

		if(isitem(mimicked_object))
			var/obj/item/disguise = mimicked_object
			var/datum/embedding/embed = disguise.get_embed()
			if(embed?.owner == holder)
				return TRUE
	return FALSE

/datum/component/perfect_mimicry/proc/start_mimicry(obj/mimic_target)
	if(!QDELETED(mimicked_object))
		return FALSE
	var/obj/new_object = create_disguise(mimic_target)
	if(QDELETED(new_object))
		return FALSE
	mimicked_object = new_object
	RegisterSignal(mimicked_object, COMSIG_QDELETING, PROC_REF(on_object_qdel))
	var/mob/living/mimic = parent
	mimic.forceMove(mimicked_object)
	if(length(applied_mob_traits))
		mimic.add_traits(applied_mob_traits, REF(src))
	block_actions()
	show_disguise_healthdoll()
	mimic.flags_2 |= IGNORE_STORAGE_INVENTORY_2
	RegisterSignal(mimic, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	RegisterSignal(mimic, COMSIG_MOB_PRE_EMOTED,PROC_REF(handle_emote))
	RegisterSignal(mimic, COMSIG_MOB_STATCHANGE, PROC_REF(on_stat_change))
	RegisterSignals(mimic, list(COMSIG_KB_LIVING_PIXEL_SHIFT_DOWN, COMSIG_KB_LIVING_PIXEL_TILT_DOWN), PROC_REF(stop_mob_shifting))
	RegisterSignal(mimic, COMSIG_KB_LIVING_ITEM_PIXEL_SHIFT_DOWN, PROC_REF(item_pixel_shift_down))
	RegisterSignal(mimic, COMSIG_KB_LIVING_ITEM_PIXEL_SHIFT_UP, PROC_REF(item_pixel_shift_up))
	RegisterSignal(mimicked_object, COMSIG_ATOM_INTEGRITY_CHANGED, PROC_REF(on_disguise_integrity_changed))
	RegisterSignal(mimicked_object, COMSIG_ATOM_DESTRUCTION, PROC_REF(on_object_destruction))
	RegisterSignal(mimicked_object, COMSIG_ATOM_RELAYMOVE, PROC_REF(on_user_move))
	update_mimic_actions()
	schedule_distortion()
	return TRUE

/datum/component/perfect_mimicry/proc/stop_mimicry()
	if(distortion_timer_id)
		deltimer(distortion_timer_id)
		distortion_timer_id = null
	if(!mimicked_object)
		return FALSE
	unblock_actions()
	hide_disguise_healthdoll()
	UnregisterSignal(mimicked_object, list(
		COMSIG_QDELETING,
		COMSIG_ITEM_DROPPED,
		COMSIG_ATOM_EXAMINE_RESISTANCE_FLAGS,
		COMSIG_ATOM_RELAYMOVE,
		COMSIG_ATOM_ITEM_INTERACTION,
		COMSIG_ATOM_TAKE_DAMAGE,
		COMSIG_PROJECTILE_PREHIT,
		COMSIG_ATOM_INTEGRITY_CHANGED,
		COMSIG_ATOM_DESTRUCTION
		))
	var/mob/living/mimic = parent
	mimic.forceMove(mimicked_object.drop_location())
	mimicked_object.transfer_observers_to(mimic)
	mimic.flags_2 &= ~IGNORE_STORAGE_INVENTORY_2
	UnregisterSignal(mimic, list(
		COMSIG_MOB_SAY,
		COMSIG_MOB_PRE_EMOTED,
		COMSIG_MOB_STATCHANGE,
		COMSIG_KB_LIVING_PIXEL_SHIFT_DOWN,
		COMSIG_KB_LIVING_PIXEL_TILT_DOWN,
		COMSIG_KB_LIVING_ITEM_PIXEL_SHIFT_DOWN,
		COMSIG_KB_LIVING_ITEM_PIXEL_SHIFT_UP
		))
	shifting = FALSE
	if(length(applied_mob_traits))
		mimic.remove_traits(applied_mob_traits, REF(src))
	cleanup_disguise()
	if(QDELETED(mimicked_object))
		mimicked_object = null
	else
		QDEL_NULL(mimicked_object)
	spoofed_flags = 0
	update_mimic_actions()
	return TRUE

/datum/component/perfect_mimicry/proc/schedule_distortion()
	if(distortion_timer_id || QDELETED(mimicked_object))
		return

	distortion_timer_id = addtimer(CALLBACK(src, PROC_REF(try_distortion)), distortion_interval, TIMER_STOPPABLE,)

/datum/component/perfect_mimicry/proc/try_distortion()
	distortion_timer_id = null
	if(QDELETED(src) || QDELETED(mimicked_object))
		return

	schedule_distortion()
	if(!isturf(mimicked_object.loc))
		return
	if(!prob(distortion_chance))
		return
	if(mimicked_object.get_filter("mimic_displacement"))
		return

	new /obj/effect/distortion/mimic_distortion(null, mimicked_object)

#undef MOVE_DELAY_PER_WCLASS
#undef BASE_MOVE_DELAY
