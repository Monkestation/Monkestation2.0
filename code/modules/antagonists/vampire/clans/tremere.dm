/datum/vampire_clan/tremere
	name = CLAN_TREMERE
	description = "In the (comparatively) little time since their founding, the Tremere have made incredible inroads within vampiric society and are arguably the most powerful clan in the modern nights.<br><br>\
		This is due in no small part to their strict hierarchy, secretive nature, and mastery of Thaumaturgy, all of which elicit suspicion, fear, and respect from other Cainites.<br><br>\
		The Tremere stand as a pillar of the Camarilla and are one of its main defenders, despite the fact that they exist almost as a subsect."
	join_icon_state = "tremere"
	default_humanity = 7
	joinable_clan = TRUE

/datum/vampire_clan/tremere/New(datum/antagonist/vampire/owner_datum)
	. = ..()
	vampiredatum.owned_disciplines += new /datum/discipline/dominate(vampiredatum)
	vampiredatum.owned_disciplines += new /datum/discipline/auspex(vampiredatum)
	vampiredatum.owned_disciplines += new /datum/discipline/thaumaturgy(vampiredatum)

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
