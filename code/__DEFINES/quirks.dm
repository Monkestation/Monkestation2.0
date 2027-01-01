//Medical Categories for quirks
#define CAT_QUIRK_ALL 0
#define CAT_QUIRK_NOTES 1
#define CAT_QUIRK_MINOR_DISABILITY 2
#define CAT_QUIRK_MAJOR_DISABILITY 3

/// This quirk can only be applied to humans
#define QUIRK_HUMAN_ONLY			(1 << 0)
/// This quirk processes on SSquirks (and should implement quirk process)
#define QUIRK_PROCESSES				(1 << 1)
/// This quirk is has a visual aspect in that it changes how the player looks. Used in generating dummies.
#define QUIRK_CHANGES_APPEARANCE	(1 << 2)
/// The only thing this quirk effects is mood so it should be disabled if mood is
#define QUIRK_MOODLET_BASED			(1 << 3)
/// This quirk shouldn't be shown by health analyzers and hud, perhaps as considering it medical condition is a far stretch.
#define QUIRK_HIDE_FROM_SCAN		(1 << 4)
/// Cloning should never carry this quirk over (monkestation addition)
#define QUIRK_DONT_CLONE			(1 << 5)
/// Skip this quirk when reviving an oozeling core.
#define QUIRK_OOZELING_SKIP			(1 << 6)
/// Save and restore this quirk when reviving an oozeling core.
#define QUIRK_OOZELING_SAVE			(1 << 7)
/// Do not transfer this quirk via transfer_quirk_datums
#define QUIRK_NO_TRANSFER			(1 << 8)

// Quirk Costs
#define QUIRK_COST_PARAPLEGIC -12
#define QUIRK_HARDCORE_PARAPLEGIC 15

// slightly more bearable than paraplegic but not by much
#define QUIRK_COST_HEMIPLEGIC -10
#define QUIRK_HARDCORE_HEMIPLEGIC 10

// almost half as bearable as hemiplegic
#define QUIRK_COST_MONOPLEGIC -6
#define QUIRK_HARDCORE_MONOPLEGIC 6

// much more bearable than monoplegic
#define QUIRK_COST_PROSTHETIC_LIMB -3
#define QUIRK_HARDCORE_PROSTHETIC_LIMB 3
