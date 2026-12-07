// Cranking feature on the laser musket and smoothbore disabler, could possibly be used on more than guns
/datum/component/gun_crank
	/// Our cell to charge
	var/obj/item/stock_parts/power_store/cell/charging_cell
	/// Whether we spin our gun to reload (and therefore need the relevant trait)
	var/spin_to_win = FALSE
	/// How much charge we give our cell on each crank
	var/charge_amount
	/// How long is the cooldown time between each charge
	var/cooldown_time
	/// The sound used when charging, renember to adjust the cooldown time to keep it sensible
	var/charge_sound
	/// How long is the cooldown between charging sounds
	var/charge_sound_cooldown_time
	/// Are we currently charging
	var/is_charging = FALSE
	/// Should you be able to move while charging, use IGNORE_USER_LOC_CHANGE if you want to move and crank
	var/charge_move = NONE
	COOLDOWN_DECLARE(charge_sound_cooldown)

/datum/component/gun_crank/Initialize(charging_cell, spin_to_win = FALSE, charge_amount = STANDARD_CELL_CHARGE, cooldown_time = 2 SECONDS, charge_sound = 'sound/items/weapons/laser_crank.ogg', charge_sound_cooldown_time = 1.8 SECONDS, charge_move = NONE)
	. = ..()
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE
	if(isnull(charging_cell) || !istype(charging_cell, /obj/item/stock_parts/power_store/cell))
		return COMPONENT_INCOMPATIBLE
	src.charging_cell = charging_cell
	src.spin_to_win = spin_to_win
	src.charge_amount = charge_amount
	src.cooldown_time = cooldown_time
	src.charge_sound = charge_sound
	src.charge_sound_cooldown_time = charge_sound_cooldown_time
	src.charge_move = charge_move

/datum/component/gun_crank/RegisterWithParent()
	. = ..()
	RegisterSignal(parent, COMSIG_ITEM_ATTACK_SELF, PROC_REF(on_attack_self))

/datum/component/gun_crank/UnregisterFromParent()
	. = ..()
	UnregisterSignal(parent, COMSIG_ITEM_ATTACK_SELF)

/datum/component/gun_crank/proc/on_attack_self(obj/source, mob/living/user as mob)
	SIGNAL_HANDLER

	INVOKE_ASYNC(src, PROC_REF(crank_gun), source, user) //game doesnt like signal handler and do afters mingling

/datum/component/gun_crank/proc/crank_gun(obj/source, mob/user)
	if(charging_cell.charge >= charging_cell.maxcharge)
		source.balloon_alert(user, "already charged!")
		return
	if(is_charging)
		return
	if(spin_to_win && !HAS_TRAIT(user, TRAIT_GUNFLIP))
		source.balloon_alert(user, "need holster to spin!")
		return

	is_charging = TRUE
	if(COOLDOWN_FINISHED(src, charge_sound_cooldown))
		COOLDOWN_START(src, charge_sound_cooldown, charge_sound_cooldown_time)
		playsound(source, charge_sound, 40)
	source.balloon_alert(user, "charging...")
	SEND_SIGNAL(source, COMSIG_START_CRANKING_GUN, user)
	while(TRUE) // Keep cranking until it's done or we stop
		if(!do_after(user, cooldown_time, source, interaction_key = DOAFTER_SOURCE_CHARGE_GUNCRANK, timed_action_flags = charge_move))
			is_charging = FALSE
			return
		if(spin_to_win && !HAS_TRAIT(user, TRAIT_GUNFLIP)) // lost the holster partway through
			is_charging = FALSE
			source.balloon_alert(user, "need holster to spin!")
			return
		charging_cell.give(charge_amount)
		source.update_appearance()
		if(spin_to_win)
			source.SpinAnimation(4, 2) //What a badass
		if(charging_cell.charge >= charging_cell.maxcharge)
			is_charging = FALSE
			SEND_SIGNAL(source, COMSIG_GUN_CRANKED, user) // monkestation edit
			break
	source.balloon_alert(user, "charged")

