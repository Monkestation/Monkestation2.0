// signals for use by mob spawners
/// called when a spawner spawns a mob
#define COMSIG_SPAWNER_SPAWNED "spawner_spawned"

/// Called when a spawner spawns a mob in a turf peel, but we need to use the default case.
#define COMSIG_SPAWNER_SPAWNED_DEFAULT "spawner_spawned_default"

/// called when a ghost clicks a spawner role: (mob/living)
#define COMSIG_GHOSTROLE_SPAWNED "ghostrole_spawned"

#define COMSIG_SPAWNER_STOP_SPAWNING "stop_spawner_spawn"
#define COMSIG_SPAWNER_START_SPAWNING "start_spawner_spawn"

/// Sent from /datum/component/spawner/proc/stop_spawning when wave defense concludes
#define COMSIG_VENT_WAVE_CONCLUDED "mining_waves_stop"

/// From /datum/component/candela_node/set_network() : (old_network, new_network)
#define COMSIG_CANDELA_NODE_NETWORK_CHANGED "candela_node_network_changed"
/// From /datum/mining_beacon_network/set_power_state() : (old_state, new_state)
#define COMSIG_CANDELA_NETWORK_POWER_CHANGED "candela_network_power_changed"
