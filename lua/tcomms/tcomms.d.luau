-- Type definitions for telecomms server Luau scripting (isolated sandbox).

--- A radio signal table passed to `process_signal(sig)` or `broadcast(sig)`.
export type Signal = {
	--- The message text being transmitted.
	content: string,
	--- The radio frequency (for example, `channels.common` or `1459`).
	freq: number,
	--- Display name of the speaker or sender.
	source: string,
	--- Job title associated with the speaker.
	job: string,
	--- Whether the signal should continue through the network; set to `false` (or return `false`) to drop it.
	pass: boolean,
	--- List of style span classes from `filters.*` applied to the rendered message.
	filters: { string },
	--- Language identifier from `languages.*` used to speak the message.
	language: string,
	--- List of z-levels that can receive this signal.
	sector: { number },
	--- Verb used for normal speech (for example, `"says"`).
	say: string,
	--- Verb used for questions ending in `?` (for example, `"asks"`).
	ask: string,
	--- Verb used for shouted speech (for example, `"yells"`).
	yell: string,
	--- Verb used for exclamations ending in `!` (for example, `"exclaims"`).
	exclaim: string,
}

--- Radio channel frequency constants.
declare channels: {
	common: number,
	science: number,
	command: number,
	medical: number,
	engineering: number,
	security: number,
	supply: number,
	service: number,
	entertainment: number,
	centcom: number,
	aiprivate: number,
	radio: number,
	uncommon: number,
}

--- Allowed radio message style spans for `sig.filters`.
declare filters: {
	--- Robotic monospace font style.
	robot: string,
	--- Large shouted text style.
	loud: string,
	--- Italicized text style.
	emphasis: string,
	--- Comic Sans text style.
	wacky: string,
	--- Bold command announcement style.
	commanding: string,
}

--- Recognized radio language identifiers for `sig.language` and `broadcast()`.
declare languages: {
	common: string,
	monkey: string,
	robot: string,
	draconic: string,
	beachtongue: string,
	sylvan: string,
	voltaic: string,
	calcic: string,
	moffic: string,
	ash: string,
	yangyu: string,
	uncommon: string,
	goblin: string,
	nekomimetic: string,
	slime: string,
}

--- BYOND decisecond multipliers for `round_time()` calculations.
declare time: {
	DECISECONDS: number,
	SECONDS: number,
	MINUTES: number,
	HOURS: number,
}

--- Identifier string of the telecomms server running this script.
declare SERVER_ID: string

--- Broadcasts a new radio message on the network.
--- Expects a table with fields like `content`, `freq`, `source`, `job`, `filters`, `language`, `say`, `ask`, `yell`, `exclaim`.
--- Up to 3 broadcasts may be sent per incoming signal.
declare function broadcast(sig: Signal | { [string]: any }): number

--- Sends an activation pulse to remote signallers on `freq` with `code` (0-100).
--- Subject to a 2-second cooldown per server.
declare function remote_signal(freq: number, code: number): ()

--- Persistent table shared across all telecomms servers on the same network (up to 500 keys).
--- Survives script recompiles; nested table edits are saved automatically.
declare memory: { [string]: any }

--- Persistent table local to this individual telecomms server (up to 500 keys).
--- Survives script recompiles; nested table edits are saved automatically.
declare server_memory: { [string]: any }

--- Returns the current formatted in-game station timestamp string (`HH:MM:SS`).
declare function timestamp(): string

--- Returns the current station round time in deciseconds (`world.time`).
declare function round_time(): number

--- Logs a message to the server's runtime output console.
declare function print(...: any): ()

--- Logs a warning to the server's runtime output console.
declare function warn(...: any): ()

--- Evaluates `value` using DM truthiness rules (`nil`, `false`, `0`, and `""` are false).
declare function is_true(value: any): boolean

--- Returns a 16-digit hexadecimal fingerprint of a Luau table. Skips BYOND userdata.
--- Checks the deadline between tables and cannot yield during the walk.
declare function table_hash(t: { [any]: any }): string

--- Volatile fields describing the current execution context.
declare _exec: {
	--- The active execution time limit in milliseconds (per-state override or global), or `nil` if unset.
	limit: number?,
	--- Elapsed milliseconds for the top-level call, including compilation, loading and re-entrant DM calls.
	time: number,
	--- Remaining milliseconds before DM's shared tick deadline expires (`DREAMLUAU_SET_TICK_DEADLINE_MILLIS`), or `nil` if unset.
	tick_remaining: number?,
	--- The step budget for this state (per-state override or global), or `nil` if unset.
	step_budget: number?,
	--- Luau interrupt checks so far, including callbacks during loading, even without a budget.
	steps_used: number?,
}
