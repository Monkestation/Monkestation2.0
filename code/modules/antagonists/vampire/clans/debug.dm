#ifdef VAMPIRE_TESTING
// debug clan with every discipline
/datum/vampire_clan/debug
	name = "Debug Clan"
	description = "wtf you shouldn't be seeing this outside of testing"
	default_humanity = 10
	joinable_clan = TRUE
	lunge_leaps = TRUE
	discipline_types = list(
		/datum/discipline/auspex/malkavian,
		/datum/discipline/celerity,
		/datum/discipline/dementation,
		/datum/discipline/dominate,
		/datum/discipline/fortitude,
		/datum/discipline/obtenebration,
		/datum/discipline/potence/brujah,
		/datum/discipline/presence,
		/datum/discipline/thaumaturgy,
	)

/datum/vampire_clan/debug/New(datum/antagonist/vampire/owner_datum)
	. = ..()
	vampiredatum.vampire_level_unspent = 35
#endif
