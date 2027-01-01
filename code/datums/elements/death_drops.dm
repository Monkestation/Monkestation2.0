/**
 * ## death drops element!
 *
 * bespoke element that spawn can spawn one or multiple objects when a mob is killed
 */
/datum/element/death_drops
	element_flags = ELEMENT_BESPOKE
	argument_hash_start_idx = 2
	/// What items the target drops when killed
	var/list/loot
	/// Should the items not be dropped when gibbed?
	var/no_gib_drops

/datum/element/death_drops/Attach(datum/target, list/loot, no_gib_drops = FALSE)
	. = ..()
	if(!isliving(target))
		return ELEMENT_INCOMPATIBLE
	if(!loot)
		stack_trace("[type] added to [target] with NO LOOT.")
	src.loot = loot
	src.no_gib_drops = no_gib_drops
	RegisterSignal(target, COMSIG_LIVING_DEATH, PROC_REF(on_death), override = TRUE)

/datum/element/death_drops/Detach(datum/target)
	. = ..()
	UnregisterSignal(target, COMSIG_LIVING_DEATH)

///signal called by the stat of the target changing
/datum/element/death_drops/proc/on_death(mob/living/target, gibbed)
	SIGNAL_HANDLER
	if (no_gib_drops && gibbed)
		return

	var/list/spawn_loot = islist(loot) ? loot.Copy() : list(loot)
	if (SEND_SIGNAL(target, COMSIG_LIVING_DROP_LOOT, spawn_loot, gibbed) & COMPONENT_NO_LOOT_DROP)
		return

	for(var/thing_to_spawn in spawn_loot)
		if(spawn_loot[thing_to_spawn]) //If this is an assoc list, use the value of that to get the right amount
			for(var/index in 1 to spawn_loot[thing_to_spawn])
				new thing_to_spawn(target.drop_location())
		else
			new thing_to_spawn(target.drop_location())
