/datum/action/cooldown/vampire/targeted/theft_of_vitae
	name = "Thaumaturgy: Theft of Vitae"
	desc = "Tether yourself to a target with a crimson beam, draining their strength and blood to mend yourself."
	button_icon_state = "power_theft_of_vitae"
	active_background_icon_state = "tremere_power_on"
	base_background_icon_state = "tremere_power_off"
	power_explanation = "Fire a crimson beam at someone within 7 tiles to tether them for up to 20 seconds. Blocked by holy wards.\n\
		While tethered, the victim is slowed; conscious targets lose stamina while incapacitated ones lose blood. You steadily heal and absorb double the stolen blood.\n\
		Breaking line of sight or moving past 7 tiles snaps the tether."
	vampire_power_flags = BP_AM_TOGGLE
	vampire_check_flags = BP_CANT_USE_IN_TORPOR | BP_CANT_USE_WHILE_STAKED | BP_CANT_USE_IN_FRENZY | BP_CANT_USE_WHILE_INCAPACITATED | BP_CANT_USE_WHILE_UNCONSCIOUS
	vitaecost = 75
	cooldown_time = 10 SECONDS	// Very unlikely to ever last past 10 seconds even if the actual duration is longer. Combat is a fuck.
	target_range = 7
	power_activates_immediately = FALSE
	prefire_message = "Select who to drain."
	ranged_mousepointer = 'icons/effects/mouse_pointers/vampire_theft_of_vitae.dmi'

	var/datum/status_effect/theft_of_vitae/active_effect

/datum/action/cooldown/vampire/targeted/theft_of_vitae/fire_targeted_power(atom/target_atom)
	. = ..()
	var/mob/living/living_owner = owner
	living_owner.face_atom(target_atom)
	living_owner.changeNext_move(CLICK_CD_RANGE)
	living_owner.newtonian_move(get_dir(target_atom, living_owner))

	var/obj/projectile/magic/theft_of_vitae/drain = new(living_owner.loc)
	drain.firer = living_owner
	drain.fired_from = src
	if(isliving(target_atom))
		drain.original = target_atom
	drain.def_zone = ran_zone(living_owner.zone_selected)
	drain.aim_projectile(target_atom, living_owner)
	INVOKE_ASYNC(drain, TYPE_PROC_REF(/obj/projectile, fire))

	playsound(living_owner, 'sound/effects/magic/wandodeath.ogg', 60, TRUE)

/datum/action/cooldown/vampire/targeted/theft_of_vitae/deactivate_power()
	. = ..()
	if(!isnull(active_effect))
		active_effect.end_drain()

/obj/projectile/magic/theft_of_vitae
	name = "crimson siphon"
	icon_state = "nothing"
	range = 7
	antimagic_flags = MAGIC_RESISTANCE_HOLY
	hitsound = 'sound/effects/vampires/bloodbolt.ogg'
	var/datum/beam/drain_beam

/obj/projectile/magic/theft_of_vitae/fire(angle, atom/direct_target)
	if(!firer)
		CRASH("Projectile [src] fired with no firer") //We don't even want any of the rest of this to play out if we don't have a firer
	drain_beam = firer.Beam(src, icon = 'icons/effects/beam.dmi', icon_state = "theft_of_vitae", time = 10 SECONDS, maxdistance = 7, beam_color = COLOR_RED)
	return ..()

/obj/projectile/magic/theft_of_vitae/on_hit(mob/living/target, blocked, pierce_hit)
	. = ..()
	if(isliving(target))
		target.apply_status_effect(/datum/status_effect/theft_of_vitae, firer, fired_from)

/obj/projectile/magic/theft_of_vitae/Destroy()
	if(!QDELETED(drain_beam))
		qdel(drain_beam)
	drain_beam = null
	return ..()

///
/// Status Effect. Literally copied from life drain spell of wizards, but modified to work with vampires.
///
/datum/status_effect/theft_of_vitae
	id = "theft_of_vitae"
	duration = 20 SECONDS
	tick_interval = 0.25 SECONDS
	status_type = STATUS_EFFECT_REPLACE
	processing_speed = STATUS_EFFECT_PRIORITY
	alert_type = null
	var/datum/beam/drain_beam
	var/mob/living/carbon/vampire
	var/datum/action/cooldown/vampire/targeted/theft_of_vitae/spell
	var/blood_drain = 5	 // Amount of blood drained per second

/datum/status_effect/theft_of_vitae/Destroy()
	. = ..()
	vampire = null

/datum/status_effect/theft_of_vitae/on_creation(mob/living/new_owner, mob/living/firer, fired_from, duration_override)
	if(isnull(firer) || isnull(fired_from) || !iscarbon(firer) || !iscarbon(new_owner))
		qdel(src)
		return
	vampire = firer
	spell = fired_from
	spell.active_effect = src
	drain_beam = vampire.Beam(new_owner, icon = 'icons/effects/beam.dmi', icon_state = "theft_of_vitae", time = 22 SECONDS, maxdistance = 7, beam_color = COLOR_RED)
	RegisterSignal(drain_beam, COMSIG_QDELETING, PROC_REF(end_drain))
	new_owner.visible_message(
		span_boldwarning("A crimson thread latches onto [new_owner] as [vampire] siphons [new_owner.p_their()] vitality!"),
		span_boldwarning("[vampire] latches onto your veins and begins siphoning your vitality! Break sight to sever the tether!"),
	)
	. = ..()

/datum/status_effect/theft_of_vitae/on_apply()
	owner.add_movespeed_modifier(/datum/movespeed_modifier/status_effect/life_drain)
	return TRUE

/datum/status_effect/theft_of_vitae/on_remove()
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/status_effect/life_drain)
	if(spell)
		spell.active_effect = null
		spell.deactivate_power()
		spell.StartCooldown()
		spell = null
	if(!QDELETED(drain_beam))
		qdel(drain_beam)
	drain_beam = null

/datum/status_effect/theft_of_vitae/tick(seconds_between_ticks)
	if(!iscarbon(owner) || owner.stat > HARD_CRIT) //If they're dead or non-humanoid, this spell fails
		end_drain()
		return
	if(!iscarbon(vampire)) //You never know what might happen with wizards around
		end_drain()
		return
	if(!CAN_THEY_SEE(vampire, owner)) // if they leave line of sight, no more drain.
		end_drain()
		return

	if(HAS_TRAIT(owner, TRAIT_INCAPACITATED) || owner.stat)
		//If the victim is incapacitated, drain their blood
		owner.blood_volume -= blood_drain * seconds_between_ticks
	else
		//If they aren't incapacitated yet, drain only their stamina
		owner.stamina?.adjust(-7 * seconds_between_ticks)

	if(SPT_PROB(20, seconds_between_ticks))
		INVOKE_ASYNC(owner, TYPE_PROC_REF(/mob, emote), "scream")
		owner.visible_message(
			span_boldwarning("Ribbons of blood tear out of [owner] toward [vampire]!"),
			span_boldwarning("Your veins go ice-cold as [vampire] rips your strength away!"),
		)

	//Vampire heals at a steady rate over the duration of the spell regardless of the victim's state
	vampire.heal_overall_damage(brute = 0.5, burn = 0.5, stamina = 5)

	spell.vampiredatum_power.adjust_blood_volume(blood_drain * seconds_between_ticks * 2) // Vampires get double the blood drained because of balance
	//Weird beam visuals if it isn't redrawn due to the beam sending players into crit
	drain_beam.redrawing()

/datum/status_effect/theft_of_vitae/proc/end_drain()
	SIGNAL_HANDLER
	if(!QDELETED(src))
		qdel(src)
