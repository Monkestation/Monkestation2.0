# Objects

Datums, lists, typepaths, static appearances, and some other objects are represented in Luau as userdata. Certain operations can be performed on these types of objects.

## Common metamethods

The following metamethods are defined for all objects.

### \_\_tostring(): string

Returns the string representation of the object. This uses BYOND's internal string conversion function.

### \_\_eq(other: any): boolean

Compare the equality of two objects. While passing the same object into luau twice will return two references to the same userdata, some DM projects may override the equality operator using an `__operator==` proc definition.

## Datum-like Objects

Datum-like objects include datums themselves, clients (if they have not been redefined to be children of `/datum`), static appearances, and the world.

### \_\_index(index: string): any

Access the member specified by `index`.

If `index` is a valid var for the object, the index operation will return that var's value.
If the var getting wrapper proc is set, the operation will instead call that proc with the arguments `(object, index)`.

For objects other than static appearances, if `index` is a valid proc for the object, the operation will return a wrapper for that proc that can be invoked using call syntax (e.g. `object:proc(...arguments)`). If the object proc calling wrapper is set, calling the returned function will instead call the wrapper proc with the arguments `(object, proc, {...arguments})`. Note that vars will be shadowed by procs with the same name. To work around this, use the `dm.get_var` function.

### \_\_newindex(index: string, value: any): ()

Set the var specified by `index` to `value`, if that var exists on the object.

If the var setting wrapper proc is set, the operation will instead call that proc with the arguments `(object, index, value)`.

## Lists

Lists are syntactically similar to tables, with one crucial difference.
Unlike tables, numeric indices must be non-zero integers within the bounds of the list.

### \_\_index(index: any): any

Read the list at `index`. This works both for numeric indices and assoc keys.
Vars lists cannot be directly read this way if the var getting wrapper proc is set.

### \_\_newindex(index: any, value: any): any

Write `value` to the list at `index`. This works both for writing numeric indices and assoc keys.
Vars lists cannot be directly written this way if the var setting wrapper proc is set.

### \_\_len(): integer

Returns the length of the list, similarly to the `length` builtin in DM.

### Iteration

Lists support Luau's generalized iteration. Iteration this way returns pairs of numeric indices and list values.
For example, the statement `for _, v in L do` is logically equivalent to the DM statement `for(var/v in L)`.

# Global Fields and Modules

In addition to the full extent of Luau's standard library modules, some extra functions and modules have been added.

## Global-Level Fields

### sleep(): ()

Yields the active thread, without worrying about passing data into or out of the state.

When the thread started by DM calls `sleep()`, it goes to the back of the state's sleep queue. Call `DREAMLUAU_AWAKEN` to run the thread at the front. A script-created coroutine yields back to its caller, who can resume it from Luau.

On a state with [yields forbidden](#forbidding-sleep-and-yields), `sleep()` raises an error instead.

### loadstring(code: string): function

Compiles Luau source into a function. Compilation and field lookups share the current run's [limits](#limits-during-loading).

### table_hash(t: table): string

Returns a 64-bit fingerprint as 16 lowercase hexadecimal digits. Save it before running a script and compare it afterward.

Pass a Luau table. In regular states, DM lists are userdata. You can't pass one directly, and changes inside a DM list stored in a Luau table won't affect the fingerprint.

```luau
local previous = table_hash(memory)
process_signal(signal)
local changed = table_hash(memory) ~= previous
```

The fingerprint ignores iteration order and metatables. It includes string and number keys with string, number, boolean or table values. Other entries are skipped. The root is at depth zero. Tables through depth six contribute their scalar entries. Deeper tables and references back to an ancestor are skipped. Shared subtables count separately under each key.

Visiting more than 4,096 entries across the whole walk raises an error. Skipped entries count toward this limit.

The walk checks the execution deadline before each table, every 64 entries, while processing long strings, and at the end. It cannot yield partway through. Luau can scan many empty slots in a sparse table before the next check, so one scan can still run past the deadline.

Identical supported contents give the same fingerprint within a build. Different contents can collide. Use this for change detection only, and recompute saved fingerprints after upgrades.

### print(...any): ()

Calls the print wrapper with the passed in arguments.
Raises an error if no print wrapper is set, as that means there is nothing to print with.

### warn(...any): ()

Calls the warn wrapper with the passed in arguments.
Raises an error if no warn wrapper is set, as that means there is nothing to warn with.

### is_true(value: any): boolean

Evaluates `value` using DM truthiness rules (`nil`, `false`, `0`, and `""` are false; `"0"`, tables, and live DM objects are true; wrapped DM objects delegate to BYOND's `ByondValue_IsTrue`). Available in both normal and isolated states.

### \_state_id: integer

The handle to the underlying luau state in the dreamluau binary.

## \_exec

The `_exec` module includes volatile fields related to the current execution context.

### next_yield_index: integer

When yielding a thread with `coroutine.yield`, it will be inserted into an internal table at the first open integer index.
This field corresponds to that first open integer index.

### limit: integer?

If set, the execution limit, rounded to the nearest millisecond.

### time: integer

Elapsed whole milliseconds since the outermost run started, including compilation, loading, and calls into DM and back into Luau.

### tick_remaining: integer?

If DM set a shared tick deadline via `DREAMLUAU_SET_TICK_DEADLINE_MILLIS`, the remaining milliseconds before that deadline expires (clamped to `0`), or `nil` when no tick deadline is active.

### step_budget: integer?

If set, the step budget for this state (its own, or the global default), or `nil` when there is none.

### steps_used: integer?

The steps counted so far in the current run, including callbacks during loading. Steps are counted even when no budget is set, so this can measure what a script costs.

### Limits during loading

`DREAMLUAU_LOAD` starts the timer before compiling the source. Compilation adds no steps. Luau can look up fields such as `memory.x` while loading source or bytecode, even inside a function the script never calls. A lookup can run an `__index` callback. Its steps and time count toward the same limits and run statistics as the script body.

Luau catches errors separately for each field lookup. If `memory.x` hits a limit, the callback for `memory.y` can still run before loading ends. Changes made by either callback persist even if the load fails. To defer these lookups until the script reads the fields, [mark the global mutable](#mutable-globals) on the state that compiles the script.

Both `loadstring` and the built-in file loader (`package.loaders[1]`) check limits before returning a function, even when called directly. If loading exceeds a limit, they raise an error. With preemption enabled, a load that finishes within the grace period can return the function and let the host pause at the next yieldable check.

Dreamluau checks both limits before the first line runs. If loading finishes over budget, the run returns `"error"` by default. With preemptive yielding enabled, a load that finishes within the grace period returns `"sleep"`. `DREAMLUAU_AWAKEN` starts the body with a fresh budget without repeating the load. Exceeding the grace period returns `"error"` even with preemption enabled.

`DREAMLUAU_AWAKEN`, `DREAMLUAU_CALL_FUNCTION`, and `DREAMLUAU_RESUME` also check both limits before running any script instructions. A fresh run still shares the current tick deadline. If a limit has already expired, the run returns `"error"` by default. With preemption enabled, the thread goes to the back of the sleep queue and returns `"sleep"` with its arguments saved. Renew or clear an expired tick deadline before calling `DREAMLUAU_AWAKEN`. A paused `DREAMLUAU_RESUME` has already consumed its yield index.

If a script closes a queued thread or resumes it until it finishes or fails, the next `DREAMLUAU_AWAKEN` or `DREAMLUAU_RESUME` for that thread returns `"error"` and removes it from the queue, even with preemption enabled.

Luau cannot interrupt the compiler midway. To keep compilation outside the run's time limit, compile ahead of time with `DREAMLUAU_COMPILE` and run the result with `DREAMLUAU_LOAD_BYTECODE`. Syntax errors from `DREAMLUAU_LOAD` still raise a DM runtime error and leave run statistics unchanged.

### Step budgets

One step is one Luau interrupt check. Luau usually checks at function calls, returns, and jumps back to the start of a loop. A step budget sets how many checks a run can pass before Dreamluau intervenes.

Built-ins such as `string.rep` and `table.sort` can do substantial work in C without adding steps. Luau can even skip the call check for optimized built-ins such as `math.abs`. Luau callbacks, including a sort comparator, still count their own steps. Work inside DM procs and garbage collection adds no steps of its own.

The same sequence of checks exhausts the budget at the same point regardless of server lag. Randomness, changing data, and calls into DM can change that sequence. A time limit can still stop the script earlier.

The first check over budget counts toward `"steps"`. With a budget of 1000, `n = 0; while true do n += 1 end` stops with `n == 1001`, because the loop body runs once before its first check. This run reports 1001 steps. A script that catches a budget error with `pcall` or `coroutine.resume` can reach more checks. The counter keeps increasing and the budget stays exhausted.

When the budget runs out:

- By default, the run errors with `step budget reached - call sleep or coroutine.yield before this point`. On states that [forbid yields](#forbidding-sleep-and-yields), the message is just `step budget reached`, since that advice is not possible there.
- With preemptive yielding enabled, the thread pauses as `"sleep"`, and DM can continue it with `DREAMLUAU_AWAKEN`, which gives it a fresh budget.
- With preemptive yielding enabled, a thread that runs out inside a script-created coroutine or a callback it cannot pause from (for example a `table.sort` comparator or a metamethod called from C) gets up to the same number of steps again to return. After that, it errors with `step budget reached - cannot yield across a coroutine, C-call or metamethod boundary`. The error occurs at `2 * budget + 1` steps. If the script catches it, including through `coroutine.resume`, the parent can take additional steps before it pauses.

The optimization level changes step counts. At level `2`, small local functions are inlined (no call or return steps) and short loops with constant bounds are unrolled (no per-pass steps), so the same script costs fewer steps than at level `1`. Tune a budget at the optimization level the script will run at. Bytecode keeps the optimization level of the state that compiled it.

A DM callback that runs code in the same state while a script is already running there shares that script's budget. Its own result reports only the steps it took. The outer result includes those steps, and the state's `total_steps` counts them once when the outer run ends.

## dm

The `dm` module includes fields and functions for basic interaction with DM.

### world: userdata

A static reference to the DM `world`.

### global_vars: userdata

A static reference that functions like the DM keyword `global`. This can be indexed to read/write global vars.

### global_procs: table

A table that can be indexed by string for functions that wrap global procs.

Due to BYOND limitations, attempting to index an invalid proc returns a function logically equivalent to a no-op.

### get_var(object: userdata, var: string): function

Reads the var `var` on `object`. This function can be used to get vars that are shadowed by procs declared with the same name.

### new(path: string, ...any): userdata

Creates an instance of the object specified by `path`, with `...` as its arguments.
If the "new" wrapper is set, that proc will be called instead, with the arguments `(path, {...})`.

### is_valid_ref(ref: any): boolean

Returns true if the value passed in corresponds to a valid reference-counted DM object.

### usr: userdata?

Corresponds to the DM var `usr`.

## list

The `list` module contains wrappers for the builtin list procs, along with several other utility functions for working with lists.

### add(list: userdata, ...any): ()

Logically equivalent to the DM statement `list.Add(...)`.

### copy(list: userdata, start?: integer, end?: integer): userdata

Logically equivalent to the DM statement `list.Copy(start, end)`.

### cut(list: userdata, start?: integer, end?: integer): userdata

Logically equivalent to the DM statement `list.Cut(start, end)`.

### find(list: userdata, item: any, start?: integer, end?: integer): integer

Logically equivalent to the DM statement `list.Find(item, start, end)`.

### insert(list: userdata, index: integer, ...any): integer

Logically equivalent to the DM statement `list.Insert(item, ...)`.

### join(list: userdata, glue: string, start?: integer, end?: integer): string

Logically equivalent to the statement `list.Join(glue, start, end)`.

### remove(list: userdata, ...any): integer

Logically equivalent to the DM statement `list.Remove(...)`.

### remove_all(list: userdata, ...any): integer

Logically equivalent to the DM statement `list.RemoveAll(...)`.

### splice(list: userdata, start?: integer, end?: integer, ...any): ()

Logically equivalent to the DM statement `list.Splice(start, end, ...)`.

### swap(list: userdata, index_1: integer, index_2: integer): ()

Logically equivalent to the DM statement `list.Swap(index_1, index_2)`.

### to_table(list: userdata, deep?: boolean): table

Creates a table that is a copy of `list`. If `deep` is true, `to_table` will be called on any lists inside that list.

### from_table(table: table): userdata

Creates a list that is a copy of `table`. This is not strictly necessary, as tables are automatically converted to lists when passed back into DM, using the same internal logic as `from_table`.

### filter(list: userdata, path: string): userdata

Returns a copy of `list`, containing only elements that are objects descended from `path`.

## pointer

The `pointer` module contains utility functions for interacting with pointers.
Keep in mind that passing DM pointers into luau and manipulating them in this way can bypass wrapper procs.

### read(pointer: userdata): any

Gets the underlying data the pointer references.

### write(pointer: userdata, value: any): ()

Writes `value` to the underlying data the pointer references.

### unwrap(possible_pointer: any): any

If `possible_pointer` is a pointer, reads it. Otherwise, it is returned as-is.

## Forbidding sleep and yields

`DREAMLUAU_SET_STATE_FORBID_YIELD(state, TRUE)` is for callers that need the result right away, like a radio message handler run through `DREAMLUAU_CALL_FUNCTION`. On that state, nothing can park a thread:

- `sleep()` raises `sleep() is not allowed on this state`. This applies inside script-made coroutines too, since nothing could awaken them.
- `coroutine.yield` raises `coroutine.yield() cannot pause the host on this state...` when it would hand control back to DM (a yield from the thread DM started).
- `coroutine.isyieldable()` returns `false` on the thread DM started. It still reports whether a script-created coroutine can yield to its caller.
- Coroutines the script makes with `coroutine.create` or `coroutine.wrap` and resumes itself work as normal, including their own `coroutine.yield` calls.
- Execution limit and step budget errors drop the `call sleep or coroutine.yield` advice, since it is not possible there.

A run never ends as `"sleep"` or `"yield"`. Scripts can catch these errors with `pcall` and carry on. Enabling the setting leaves previously parked threads in `DREAMLUAU_LIST_THREADS` and prevents new ones from being added.

Rules for the setting:

- It cannot be on at the same time as preemptive yielding (`DREAMLUAU_SET_STATE_PREEMPTIVE`), because preemption parks threads as `"sleep"`. Enabling either one while the other is on raises a DM runtime error. Turn the other one off first.
- It cannot be changed while the state is running, including from a DM callback the script calls. Change it between runs.
- It applies to threads that were already parked when it was turned on. Their next `sleep()` or yield errors.

# Compiling scripts

These settings apply to both regular and isolated states.

## Optimization level

`DREAMLUAU_SET_STATE_OPTIMIZATION_LEVEL(state, level)` selects the default for future compilations. Level `0` disables optimizations, `1` is the default, and `2` can inline functions and unroll loops. These optimizations affect [step counts](#step-budgets). Bytecode keeps the settings it was compiled with.

A script's own `--!optimize` header beats the host's level, so don't use the optimization level to make scripts correct.

## Mutable globals

At optimization level 1 or 2, Luau can look up a field like `memory.x` when a sandboxed state loads a chunk. If the value is non-nil, the chunk can keep reading that value even after the host changes the field. Both regular and isolated Dreamluau states use sandboxing.

If a host updates a table between calls, mark the global name mutable on the **state that compiles the script** before calling `DREAMLUAU_LOAD` or `DREAMLUAU_COMPILE`.

```dm
DREAMLUAU_SET_STATE_MUTABLE_GLOBALS(compiler_state, list("memory", "server_memory"))
var/bytecode = DREAMLUAU_COMPILE(compiler_state, "function read_memory() return memory.x end")
DREAMLUAU_LOAD_BYTECODE(execution_state, bytecode)
```

The bytecode carries the setting into the execution state. Changing the receiving state's compiler cannot fix existing bytecode. Recompile and reload affected scripts.

Each call replaces the host's list. Use `list()` to clear it. Dreamluau always keeps `_exec` mutable, plus `dm` and `package` in regular states.

**Keep the same table.** Marking `memory` mutable keeps `memory.x` live, but Luau can still cache the bare name `memory`. Create the table once in the execution state, then clear and refill it in place. Assigning `memory = new_shared` can leave scripts reading the old table.

## Compile errors

`DREAMLUAU_COMPILE` throws a DM runtime error when the source has a compile error. `DREAMLUAU_TRY_COMPILE` takes the same arguments but returns a list instead of throwing, so a script editor can show the error next to the right line.

```dm
var/list/result = DREAMLUAU_TRY_COMPILE(state, "local a = 1\nlocal b = )")
if(result["status"] == "ok")
	DREAMLUAU_LOAD_BYTECODE(state, result["bytecode"])
else
	world.log << "Line [result["line"]], [result["message"]]"
```

- On success: `"status"` is `"ok"` and `"bytecode"` is the same base64 string `DREAMLUAU_COMPILE` returns.
- On a compile error: `"status"` is `"error"`, `"line"` is the 1-based line, and `"message"` is the error text.
- Luau only reports the first error, and does not report a column. There is no `"column"` key.
- If the line number cannot be read from Luau's message, `"line"` is left out and `"message"` holds the full text.

# Isolated States

States created with `DREAMLUAU_NEW_STATE(TRUE)` (or `new /datum/lua_state(name, isolated = TRUE)`) run in a restricted sandbox suitable for untrusted or in-game user scripts:

- **Omitted globals:** `dm`, `list`, `pointer`, `package`, and `require` are not exposed (including Luau's built-in filesystem `require`).
- **Text-only loading:** `DREAMLUAU_LOAD` and `loadstring` only accept Luau source text, never compiled bytecode.
- **Resource limits:** isolated states default to a 4 MiB memory limit (configurable via `DREAMLUAU_SET_STATE_MEMORY_LIMIT`) and cap Lua-to-DM / DM-to-Lua table conversion at 32 levels of nesting and 4096 total entries.
- **Preemptive yielding:** enabled by default on isolated `/datum/lua_state`s (and opt-in on full states via `DREAMLUAU_SET_STATE_PREEMPTIVE(state, TRUE)`). When enabled, reaching the execution limit or a shared tick deadline set via `DREAMLUAU_SET_TICK_DEADLINE_MILLIS` pauses the thread and queues it as `"status" = "sleep"`, so DM can resume it across ticks with `DREAMLUAU_AWAKEN` without scripts calling `sleep()` manually. Only the thread started by DM can pause this way. Script-created coroutines and non-yieldable callbacks get a brief grace period to return before raising an error.
- **DM value conversion:** plain DM `/list` and `/alist` values passed from DM are deep-copied into pure Lua tables (preserving cycles; skipping associative entries whose keys convert to `nil`). Non-list refs become `nil` unless they match a loaded object API. `vars` and pseudo-lists (`contents`, `overlays`, etc.) are never exposed.
- **Host APIs:** DM can define reusable API templates with `DREAMLUAU_DEFINE_API(name, spec)` and mount their top-level keys onto a state's globals with `DREAMLUAU_LOAD_API(state, name)`. Nested API tables are read-only, and leaf functions invoke the registered DM global proc as `(state_id, list/arguments)`. Data globals can be injected via `DREAMLUAU_SET_GLOBAL(state, name, value)`.
- **Compile-time constant libraries:** DM can define reusable constant tables (`null`, numbers, strings) with `DREAMLUAU_DEFINE_CONSTANTS(name, list)` and attach them via `DREAMLUAU_LOAD_CONSTANTS(state, name)` before loading scripts. Static `name.MEMBER` reads fold directly into bytecode constants, and a read-only `name` table is mounted in `_G` so dynamic `name[key]` lookups also work.

## Limited Object Proxies

When DM defines an object API with `DREAMLUAU_DEFINE_OBJECT_API(name, typepath, spec)` and attaches it to a state with `DREAMLUAU_LOAD_OBJECT_API(state, name)`, matching DM datums passed into that isolated state are wrapped as restricted proxy userdata instead of becoming `nil`. If multiple attached object APIs match a datum, the most specific typepath wins.

### \_\_index(key: string): any

- If `key` is listed in `methods`, returns a method function that invokes the configured DM global proc as `(state_id, target, list/arguments)` (for example, `door:open("code")`). Calling a method with a mismatched `self` raises an error.
- If `key` is listed in `read_vars`, reads that var from the underlying DM object and converts the result through the isolated converter.
- Any other key raises an error.

### \_\_newindex(key: any, value: any): ()

Always raises an error. Limited object proxies are read-only; expose mutating operations through `methods`.

### \_\_eq(other: any): boolean

Returns `true` if `other` is a limited object proxy pointing to the same DM object.

### \_\_tostring(): string

Returns `"<api_name> (<typepath>)"` without invoking DM string conversion.

### Passing back to DM and lifetime

Passing a limited object proxy back to DM (as a return value or API argument) unwraps it to the underlying DM object. Limited proxies share the state's weak userdata cache, so calling `DREAMLUAU_CLEAR_REF_USERDATA` invalidates them and releases their BYOND refcount just like full `ByondObject` userdata.

# Default Constant Libraries

Every `/datum/lua_state` (both full and isolated) loads the following compile-time constant libraries by default:

- **`dir`**: `NORTH`, `SOUTH`, `EAST`, `WEST`, `NORTHEAST`, `NORTHWEST`, `SOUTHEAST`, `SOUTHWEST`, `UP`, `DOWN`
- **`stat`**: `CONSCIOUS`, `SOFT_CRIT`, `UNCONSCIOUS`, `HARD_CRIT`, `DEAD`
- **`damage`**: `BRUTE`, `BURN`, `TOX`, `OXY`, `STAMINA`, `BRAIN`
- **`time`**: `DECISECONDS`, `SECONDS`, `MINUTES`, `HOURS`

# The SS13 package

The `SS13` package contains various helper functions that use code specific to tgstation.

## SS13.state

A reference to the state datum (`/datum/lua_state`) handling this Lua state.

## SS13.get_runner_ckey()

The ckey of the user who ran the lua script in the current context. Can be unreliable if accessed after sleeping.

## SS13.get_runner_client()

Returns the client of the user who ran the lua script in the current context. Can be unreliable if accessed after sleeping.

## SS13.global_proc

A wrapper for the magic string used to tell `WrapAdminProcCall` to call a global proc.
For instance, `/datum/callback` must be instantiated with `SS13.global_proc` as its first argument to specify that it will be invoking a global proc.
The following example declares a callback which will execute the global proc `to_chat`:

```lua
local callback = SS13.new("/datum/callback", SS13.global_proc, "to_chat", dm.world, "Hello World")
```

## SS13.istype(thing, type)

Equivalent to the DM statement `istype(thing, text2path(type))`.

## SS13.new(type, ...)

An alias for `dm.new`

## SS13.is_valid(datum)

Can be used to determine if the datum passed is not nil, not undefined and not qdel'd all in one. A helper function that allows you to check the validity from only one function.
Example usage:

```lua
local datum = SS13.new("/datum")
dm.global_procs.qdel(datum)
print(SS13.is_valid(datum)) -- false

local null = nil
print(SS13.is_valid(null)) -- false

local datum = SS13.new("/datum")
print(SS13.is_valid(datum)) -- true
```

## SS13.type(string)

Converts a string into a typepath. Equivalent to doing `dm.global_proc("_text2path", "/path/to/type")`

## SS13.qdel(datum)

Deletes a datum. You shouldn't try to reference it after calling this function. Equivalent to doing `dm.global_proc("qdel", datum)`

## SS13.await(thing_to_call, proc_to_call, ...)

Calls `proc_to_call` on `thing_to_call`, with `...` as its arguments, and sleeps until that proc returns.
Returns two return values - the first is the return value of the proc, and the second is the message of any runtime exception thrown by the called proc.
The following example calls and awaits the return of `poll_ghost_candidates`:

```lua
local ghosts, runtime = SS13.await(SS13.global_proc, "poll_ghost_candidates", "Would you like to be considered for something?")
```

## SS13.wait(time, timer)

Waits for a number of **seconds** specified with the `time` argument. You can optionally specify a timer subsystem using the `timer` argument.

Internally, this function creates a timer that will resume the current task after `time` seconds, then yields the current task by calling `coroutine.yield` with no arguments and ignores the return values. If the task is prematurely resumed, the timer will be safely deleted.

## SS13.register_signal(datum, signal, func)

Registers the Lua function `func` as a handler for `signal` on `datum`.

Like with signal handlers written in DM, Lua signal handlers should not sleep (either by calling `sleep` or `coroutine.yield`).

This function returns whether the signal registration was successful.

The following example defines a function which will register a signal that makes `target` make a honking sound any time it moves:

```lua
function honk(target)
	SS13.register_signal(target, "movable_moved", function(source)
		dm.global_procs.playsound(target, "sound/items/bikehorn.ogg", 100, true)
	end)
end
```

NOTE: if `func` is an anonymous function declared inside the call to `SS13.register_signal`, it cannot be referenced in order to unregister that signal with `SS13.unregister_signal`

## SS13.unregister_signal(datum, signal, func)

Unregister a signal previously registered using `SS13.register_signal`. `func` must be a function for which a handler for the specified signal has already been registered. If `func` is `nil`, all handlers for that signal will be unregistered.

## SS13.set_timeout(time, func)

Creates a timer which will execute `func` after `time` **seconds**. `func` should not expect to be passed any arguments, as it will not be passed any. Unlike `SS13.wait`, `SS13.set_timeout` does not yield or sleep the current task, making it suitable for use in signal handlers for `SS13.register_signal`

The following example will output a message to chat after 5 seconds:

```lua
SS13.set_timeout(5, function()
	dm.global_procs.to_chat(dm.world, "Hello World!")
end)
```

## SS13.start_loop(time, amount, func)

Creates a timer which will execute `func` after `time` **seconds**. `func` should not expect to be passed any arguments, as it will not be passed any. Works exactly the same as `SS13.set_timeout` except it will loop the timer `amount` times. If `amount` is set to -1, it will loop indefinitely. Returns a number value, which represents the timer's id. Can be stopped with `SS13.end_loop`
Returns a number, the timer id, which is needed to stop indefinite timers.
The following example will output a message to chat every 5 seconds, repeating 10 times:

```lua
SS13.start_loop(5, 10, function()
	dm.global_procs.to_chat(dm.world, "Hello World!")
end)
```

The following example will output a message to chat every 5 seconds, until `SS13.end_loop(timerid)` is called:

```lua
local timerid = SS13.start_loop(5, -1, function()
	dm.global_proc.to_chat(dm.world, "Hello World!")
end)
```

## SS13.end_loop(id)

Prematurely ends a loop that hasn't ended yet, created with `SS13.start_loop`. Silently fails if there is no started loop with the specified id.
The following example will output a message to chat every 5 seconds and delete it after it has repeated 20 times:

```lua
local repeated_amount = 0
-- timerid won't be in the looping function's scope if declared before the function is declared.
local timerid
timerid = SS13.start_loop(5, -1, function()
	dm.global_procs.to_chat(dm.world, "Hello World!")
	repeated_amount += 1
	if repeated_amount >= 20 then
		SS13.end_loop(timerid)
	end
end)
```

## SS13.stop_all_loops()

Stops all current running loops that haven't ended yet.
Useful in case you accidentally left a indefinite loop running without storing the id anywhere.
