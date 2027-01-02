// These are used in uplink_devices.dm to determine whether or not an item is purchasable.

/// This item is purchasable to traitors
#define UPLINK_TRAITORS (1 << 0)

/// This item is purchasable to nuke ops
#define UPLINK_NUKE_OPS (1 << 1)

/// This item is purchasable to clown ops
#define UPLINK_CLOWN_OPS (1 << 2)

/// A blanket define for an item being purchasable by all types of nukie
#define UPLINK_ALL_SYNDIE_OPS (UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS)

/// Can be randomly given to spies for their bounties
#define UPLINK_SPY (1 << 4)
/// the uplink flag for contractors
#define UPLINK_CONTRACTORS (1 << 6)

/// Progression gets turned into a user-friendly form. This is just an abstract equation that makes progression not too large.
#define DISPLAY_PROGRESSION(time) round(time/60, 0.01)

/// Traitor discount size categories
#define TRAITOR_DISCOUNT_BIG "big_discount"
#define TRAITOR_DISCOUNT_AVERAGE "average_discount"
#define TRAITOR_DISCOUNT_SMALL "small_discount"

/// Typepath used for uplink items which don't actually produce an item (essentially just a placeholder)
/// Future todo: Make this not necessary / make uplink items support item-less items natively
#define ABSTRACT_UPLINK_ITEM /obj/item/loot_table_maker

/// Minimal cost for an item to be eligible for a discount
#define TRAITOR_DISCOUNT_MIN_PRICE 4

/// Lower threshold for which an uplink items's TC cost is considered "low" for spy bounties picking rewards
#define SPY_LOWER_COST_THRESHOLD 5
/// Upper threshold for which an uplink items's TC cost is considered "high" for spy bounties picking rewards
#define SPY_UPPER_COST_THRESHOLD 10

#define STARTING_COMMON_CONTRACTS 3
#define STARTING_UNCOMMON_CONTRACTS 2
#define STARTING_RARE_CONTRACTS 1
/datum/component/uplink/proc/become_contractor()
	uplink_handler.uplink_flag = UPLINK_CONTRACTORS
	uplink_handler.clear_secondaries()
	uplink_handler.generate_objectives(list(
		/datum/traitor_objective/target_player/kidnapping/common = STARTING_COMMON_CONTRACTS,
		/datum/traitor_objective/target_player/kidnapping/uncommon = STARTING_UNCOMMON_CONTRACTS,
		/datum/traitor_objective/target_player/kidnapping/rare = STARTING_RARE_CONTRACTS,
	))
	for(var/item in subtypesof(/datum/contractor_item))
		uplink_handler.contractor_market_items += new item

#undef STARTING_COMMON_CONTRACTS
#undef STARTING_UNCOMMON_CONTRACTS
#undef STARTING_RARE_CONTRACTS

/// The MODsuits a traitor can buy
#define UPLINK_TRAITOR_MODSUITS list( \
	/obj/item/mod/control/pre_equipped/infiltrator, \
	/obj/item/mod/control/pre_equipped/traitor, \
	/obj/item/mod/control/pre_equipped/traitor_elite, \
)
