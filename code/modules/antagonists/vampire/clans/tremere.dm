/datum/vampire_clan/tremere
	name = CLAN_TREMERE
	description = "In the comparatively little time since their founding, the Tremere have made incredible inroads within vampiric society and are arguably the most powerful clan in the modern nights.\n\n\
		This is due in no small part to their strict hierarchy, secretive nature, and mastery of Thaumaturgy, all of which elicit suspicion, fear, and respect from other Kindred.\n\n\
		The Tremere stand as a pillar of the Camarilla and are one of its main defenders, despite existing almost as a subsect."
	join_icon_state = "tremere"
	default_humanity = 7
	joinable_clan = TRUE
	join_description = "Born from an order of mortal warlocks, the Tremere wield the closely guarded art of Thaumaturgy, bending blood itself into sorcery. Their blood is easy to bind, and two drinks from another vampire make a Tremere a thrall."
	drinks_to_thrall = 2
	favorite_loneliness_mult = 0.4
	discipline_types = list(
		/datum/discipline/dominate,
		/datum/discipline/auspex,
		/datum/discipline/thaumaturgy,
	)

/datum/vampire_clan/tremere/auspex_read_extras(mob/living/target, list/lines)
	for(var/datum/status_effect/blood_bond/bond in target.status_effects)
		lines += span_cult("A blood bond to [bond.vampire.owner.name], [bond.drinks] drink\s deep.")
	var/datum/status_effect/mesmerized/mesmerized = target.has_status_effect(/datum/status_effect/mesmerized)
	if(mesmerized?.caster)
		lines += span_cult("A mesmerism laid by [mesmerized.caster.real_name].")
	var/datum/status_effect/entranced/entranced = target.has_status_effect(/datum/status_effect/entranced)
	if(entranced?.caster)
		lines += span_cult("An entrancement laid by [entranced.caster.real_name].")
	var/datum/status_effect/summoned/summoned = target.has_status_effect(/datum/status_effect/summoned)
	if(summoned?.source_vampire)
		lines += span_cult("A summons from [summoned.source_vampire.real_name].")
	var/datum/status_effect/awed/awed = target.has_status_effect(/datum/status_effect/awed)
	if(awed?.source_vampire)
		lines += span_cult("Awe cast by [awed.source_vampire.real_name].")
