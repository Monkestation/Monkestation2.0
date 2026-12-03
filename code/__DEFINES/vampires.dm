/// Uncomment this to enable testing of Vampire features (such as vassalizing people with a mind instead of a client).
//#define VAMPIRE_TESTING
#if defined(VAMPIRE_TESTING) && defined(CIBUILDING)
	#error VAMPIRE_TESTING is enabled, disable this!
#endif
#ifdef TESTING
	#define VAMPIRE_TESTING
#endif

// Blood-level defines
/// Determines Vampire regeneration rate
#define BS_BLOOD_VOLUME_MAX_REGEN 700
/// The most vitae a vassal can hold. One drink from their master fills it.
#define VASSAL_VITAE_MAX 150
/// Once blood is this low, will enter a Frenzy
#define FRENZY_THRESHOLD_ENTER 25
/// Once blood is this high, will exit the Frenzy. Intentionally high, we want to kill the person we feed off of
#define FRENZY_THRESHOLD_EXIT 500
/// How much blood drained from the vampire each lifetick
#define VAMPIRE_PASSIVE_BLOOD_DRAIN 0.1
/// The number that incoming levels are divided by when comitting the Amaranth. Example: 2 would divide the victims level by 2, and give that to the diablerist
#define DIABLERIE_DIVISOR 1.5
/// Amount of vitae drunk from another player required to level up.
#define VITAE_GOAL_STANDARD 250
/// The most vitae a favorite vassal can hold.
#define FAVORITE_VASSAL_VITAE_MAX 250
/// Stamina damage multiplier for a favorite vassal. Vampires get 0.75.
#define FAVORITE_VASSAL_STAMINA_RESIST 0.85
/// How much vitae from one of their own vassals counts toward a vampire's next Rank before that vassal's blood is spent for a while.
#define VASSAL_RANK_VITAE_CAP 125

/// Default amount of damage the vampire's punch/kick damage increases with each level.
#define VAMPIRE_UNARMED_DMG_INCREASE_ON_RANKUP 0.5

/// How many starting levels do we want each one to have?
#define VAMPIRE_STARTING_LEVELS 3
/// How many free levels the vampire gets gradually.
#define VAMPIRE_FREE_LEVELS 3
/// Vampire's default stamina resist.
#define VAMPIRE_INHERENT_STAMINA_RESIST 0.75

/// When do we warn them about their low blood?
#define VAMPIRE_LOW_BLOOD_WARNING 300

/// Minimum blood required for vampires oozelings to auto-revive.
#define OOZELING_MIN_REVIVE_BLOOD_THRESHOLD (FRENZY_THRESHOLD_ENTER * 5)
/// How long it takes for an vampire oozeling to auto-revive, when left alone.
#define OOZELING_VAMPIRE_REVIVE_TIME (1.5 MINUTES)
/// How many times faster an oozeling vampire will revive if their core is being held by a non-vampire/non-ally.
#define OOZELING_VAMPIRE_REVIVE_HELD_MULTIPLIER 0.5
/// How many times faster an oozeling vampire will revive if their core is being held by an ally.
#define OOZELING_VAMPIRE_REVIVE_ALLY_MULTIPLIER 1.2
/// How many times faster an oozeling vampire will revive if their core is in a coffin.
#define OOZELING_VAMPIRE_REVIVE_COFFIN_MULTIPLIER 2.5

// Humanity gains (The actual tracking lists and such are in the datum duh)
// These are supposed to be somewhat nontrivial, to the point of sometimes not being viable.
/// Hugging of separate people
#define HUMANITY_HUGGING_TYPE "hug"

/// Petting of separate animals
#define HUMANITY_PETTING_TYPE "pet"

/// Watching of art
#define HUMANITY_ART_TYPE "art"

#define HUMANITY_GAIN_TYPES list(HUMANITY_HUGGING_TYPE, HUMANITY_PETTING_TYPE, HUMANITY_ART_TYPE)

/// Starting Humanity
#define VAMPIRE_DEFAULT_HUMANITY 7
/// Below this humanity a vampire has no Blush of Life, looks deathly pale, and is fair game for hunters, chaplains and royalty
#define VAMPIRE_LOW_HUMANITY 7
/// At or below this humanity the deathly pale look shows from any distance, and the chapel burns them
#define VAMPIRE_HUMANITY_MONSTROUS 2

// Cooldown defines
// Used to prevent spamming vampires
/// Spam prevention for healing messages.
#define VAMPIRE_SPAM_HEALING 15 SECONDS
#define VAMPIRE_SPAM_BLUSH_OF_LIFE 60 SECONDS

/// Spam prevention for Sol messages.
#define VAMPIRE_SPAM_SOL 30 SECONDS

// Clan defines
#define CLAN_BRUJAH "Brujah Clan"
#define CLAN_TOREADOR "Toreador Clan"
#define CLAN_NOSFERATU "Nosferatu Clan"
#define CLAN_TREMERE "Tremere Clan"
#define CLAN_GANGREL "Gangrel Clan"
#define CLAN_VENTRUE "Ventrue Clan"
#define CLAN_MALKAVIAN "Malkavian Clan"
#define CLAN_TZIMISCE "Tzimisce Clan"
#define CLAN_HECATA "Hecata Clan"
#define CLAN_LASOMBRA "Lasombra Clan"

// Power defines
/// This Power can't be used in Torpor
#define BP_CANT_USE_IN_TORPOR (1<<0)
/// This Power can't be used in Frenzy.
#define BP_CANT_USE_IN_FRENZY (1<<1)
/// This Power can't be used with a stake in you
#define BP_CANT_USE_WHILE_STAKED (1<<2)
/// This Power can't be used while incapacitated
#define BP_CANT_USE_WHILE_INCAPACITATED (1<<3)
/// This Power can't be used while unconscious
#define BP_CANT_USE_WHILE_UNCONSCIOUS (1<<4)
/// This Power CAN be used while silver cuffed
#define BP_ALLOW_WHILE_SILVER_CUFFED (1<<5)

/// This is a Default Power that all Vampires get.
#define VAMPIRE_DEFAULT_POWER (1<<1)

/// This Power is a Toggled Power
#define BP_AM_TOGGLE (1<<0)
/// This Power is a Single-Use Power
#define BP_AM_SINGLEUSE (1<<1)
/// This Power has a Static cooldown
#define BP_AM_STATIC_COOLDOWN (1<<2)
/// This Power doesn't cost bloot to run while unconscious
#define BP_AM_COSTLESS_UNCONSCIOUS (1<<3)

///Called when a Vampire reaches Final Death.
#define COMSIG_VAMPIRE_FINAL_DEATH "vampire_final_death"
	///Whether the vampire should not be dusted when arriving Final Death
	#define DONT_DUST (1<<0)

// Signals & Defines
/// Sent whenever vampires get a "natural" rank up.
#define COMSIG_SOL_RANKUP_VAMPIRES "sol_rankup_vampires"
/// Sent when tracking humanity gain progress: (type, subject)
#define COMSIG_VAMPIRE_TRACK_HUMANITY_GAIN "comsig_vampire_track_humanity_gain"

/// Called on the mind when a Vampire chooses a clan: (datum/antagonist/vampire, datum/vampire_clan)
#define COMSIG_VAMPIRE_CLAN_CHOSEN "vampire_clan_chosen"

#define DANGER_LEVEL_FIRST_WARNING 1
#define DANGER_LEVEL_SECOND_WARNING 2
#define DANGER_LEVEL_THIRD_WARNING 3
#define DANGER_LEVEL_SOL_ROSE 4
#define DANGER_LEVEL_SOL_ENDED 5

// Clan defines
/// Drinks blood the normal Vampire way.
#define VAMPIRE_DRINK_NORMAL "vampire_drink_normal"
/// Drinks blood but is snobby, refusing to drink from mindless
#define VAMPIRE_DRINK_SNOBBY "vampire_drink_snobby"

// Traits
/// Falsifies Health analyzer blood levels
#define TRAIT_BLUSH_OF_LIFE "blush_of_life"
/// For people in the middle of being staked
#define TRAIT_BEINGSTAKED "beingstaked"
/// This vampire is currently in a frenzy,
#define TRAIT_FRENZY "frenzy"
/// This vampire is currently in torpor.
#define TRAIT_TORPOR "torpor"

// Trait sources
/// Source trait for all vampire traits
#define TRAIT_VAMPIRE "trait_vampire"

// Macros
#define IS_CURATOR(mob) istype(mob?.mind?.assigned_role, /datum/job/curator)
#define IS_VAMPIRE_HUNTER(mob) (IS_CURATOR(mob) || IS_MONSTERHUNTER(mob))
