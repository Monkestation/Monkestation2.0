/* Level 1: Speed to location
 * Level 2: Dodge Bullets
 * Level 3: Stun People Passed
 * Level 4: Punches never miss and come faster
 */
/datum/action/cooldown/vampire/targeted/haste
	name = "Immortal Haste"
	desc = "Blur across the floor at supernatural speed, knocking down anyone you rush past."
	button_icon_state = "power_speed"
	power_explanation = "Click a spot within 15 tiles to immediately dash toward it, breaking any passive pull on you.\n\
		Cannot be used while lying down, in zero gravity, or while aggressively grabbed.\n\
		Anyone you pass next to during the dash is spun around and knocked down.\n\
		Higher levels lengthen the knockdown and shorten the cooldown a little, at a higher blood cost.\n\
		At level 4, your harm-intent punches against living targets always land and come 50% faster."
	vampire_power_flags = BP_AM_TOGGLE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 15
	cooldown_time = 12 SECONDS
	target_range = 15
	power_activates_immediately = TRUE
	///List of all people hit by our power, so we don't hit them again.
	var/list/hit = list()

/datum/action/cooldown/vampire/targeted/haste/two
	vitaecost = 30
	cooldown_time = 10 SECONDS
	level_current = 2

/datum/action/cooldown/vampire/targeted/haste/three
	vitaecost = 45
	cooldown_time = 10 SECONDS
	level_current = 3

/datum/action/cooldown/vampire/targeted/haste/four

/datum/action/cooldown/vampire/targeted/haste/four/Grant(mob/user)
	. = ..()
	ADD_TRAIT(owner, TRAIT_PERFECT_ATTACKER, REF(src))
	RegisterSignal(owner, COMSIG_HUMAN_MELEE_UNARMED_ATTACK, PROC_REF(on_unarmed_attack))

/datum/action/cooldown/vampire/targeted/haste/four/Remove(mob/removed_from)
	if(removed_from)
		REMOVE_TRAIT(removed_from, TRAIT_PERFECT_ATTACKER, REF(src))
		UnregisterSignal(removed_from, COMSIG_HUMAN_MELEE_UNARMED_ATTACK)
	return ..()

/datum/action/cooldown/vampire/targeted/haste/four/proc/on_unarmed_attack(mob/living/source, atom/target, proximity, list/params)
	SIGNAL_HANDLER
	if(!(source.istate & ISTATE_HARM) || !isliving(target) || target == source)
		return NONE
	source.changeNext_move(CLICK_CD_MELEE / 1.5)
	return NONE

/datum/action/cooldown/vampire/targeted/haste/can_use()
	. = ..()
	if(!.)
		return FALSE

	// Being Grabbed
	if(owner.pulledby && owner.pulledby.grab_state >= GRAB_AGGRESSIVE)
		owner.balloon_alert(owner, "you're being grabbed!")
		return FALSE
	if(!owner.has_gravity(owner.loc)) //We dont want people to be able to use this to fly around in space
		owner.balloon_alert(owner, "you cannot dash while floating!")
		return FALSE
	var/mob/living/carbon/user = owner
	if(user?.body_position == LYING_DOWN)
		owner.balloon_alert(owner, "must be standing to dash!")
		return FALSE
	return TRUE

/// Anything will do, if it's not me or my square
/datum/action/cooldown/vampire/targeted/haste/check_valid_target(atom/target_atom)
	. = ..()
	if(!.)
		return FALSE

	// Can't dash to the same tile we're already on
	if(target_atom.loc == owner.loc)
		return FALSE

/// This is a non-async proc to make sure the power is "locked" until this finishes.
/datum/action/cooldown/vampire/targeted/haste/fire_targeted_power(atom/target_atom)
	. = ..()
	RegisterSignal(owner, COMSIG_MOVABLE_MOVED, PROC_REF(on_move))
	var/mob/living/user = owner
	var/turf/targeted_turf = get_turf(target_atom)
	// Pulled? Not anymore.
	user.pulledby?.stop_pulling()
	// Go to target turf
	// DO NOT USE WALK TO.
	owner.balloon_alert(owner, "you dash forward!")
	playsound(get_turf(owner), 'sound/items/weapons/punchmiss.ogg', 25, TRUE, -1)
	var/safety = get_dist(user, targeted_turf) * 3 + 1
	var/consequetive_failures = 0
	while(--safety && (get_turf(user) != targeted_turf))
		var/success = step_towards(user, targeted_turf) //This does not try to go around obstacles.
		if(!success)
			success = step_to(user, targeted_turf) //this does
		if(!success)
			consequetive_failures++
			if(consequetive_failures >= 3) //if 3 steps don't work
				break //just stop
		else
			consequetive_failures = 0 //reset so we can keep moving
		if(user.resting || user.incapacitated(IGNORE_RESTRAINTS | IGNORE_GRAB)) //actually down? stop.
			break
		if(success) //don't sleep if we failed to move.
			sleep(world.tick_lag)

/datum/action/cooldown/vampire/targeted/haste/power_activated_sucessfully()
	. = ..()
	UnregisterSignal(owner, COMSIG_MOVABLE_MOVED)
	hit.Cut()

/datum/action/cooldown/vampire/targeted/haste/proc/on_move()
	for(var/mob/living/hit_living in dview(1, get_turf(owner)) - owner)
		if(hit.Find(hit_living))
			continue
		hit += hit_living
		playsound(hit_living, SFX_PUNCH, 15, TRUE, -1)
		hit_living.Knockdown(10 + level_current * 8)
		hit_living.spin(1 SECONDS, 1)
