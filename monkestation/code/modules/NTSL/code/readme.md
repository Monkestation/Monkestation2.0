https://github.com/Monkestation/Monkestation2.0/pull/2199

## \<Telecomms Luau Scripting (formerly NTSL)>

MODULE ID: NTSL

### Description:

Allows people to modify radio traffic in sandboxed isolated Luau states via Dreamluau 0.3.1,
for example adding jobs, filtering words, or building custom radio bots.

Scripts have 50 ms for setup and 5 ms per signal. The server tracks Luau interrupt checks
as steps without setting a step cap. Read `_exec.steps_used` during a run or check total and
peak steps on the Network tab. Scripts must return immediately. Calling `sleep()` or yielding
back to DM raises a Luau error. Coroutines can still yield to their Luau callers.

`memory` is shared across a network and `server_memory` belongs to one server. Both retain
up to 500 top-level keys. The server uses `table_hash` to detect nested changes, with a limit
of 4,096 entries per walk. Update fields in place so code holding the table sees later edits.

### TG Proc/File Changes:

- code\datums\chatmessage.dm -- Added a if(!speaker); return; due to broadcast() not passing a speaker
- code\datums\id_trim\jobs.dm -- Added ACCESS_TCOMMS_ADMIN to the CE's trim
- code\game\say.dm -- Adds a </a> to the end of endspanpart, also AI tracking support
- code\game\machinery\telecomms\telecomunications.dm -- Added some logging if there's a wrong filter path
- code\game\machinery\telecomms\broadcasting.dm -- Added a lvls var to the signal, needed for broadcast() on comms to work
- code\game\machinery\telecomms\machines\server.dm -- Runs the server's isolated Luau runner on incoming signals
- code\modules\research\techweb\engi_nodes.dm -- Added the traffic console board to the telecomms techweb

- icons\ui_icons\achievements.dmi -- Added the achievement icon for loud and silent birb
- icons\obj\card.dmi -- Added the icon for signal techs

- tgui\packages\tgui\interfaces\common\JobToIcon.ts -- Added an icon state to the signal techs so they show up in TGUI

### Included files that are not contained in this module:

- lua\tcomms\tcomms.d.luau -- Type and doc definitions for Traffic Control Console autocomplete
- monkestation\code\modules\jobs\job_types\network_admin.dm
- tgui\packages\tgui\interfaces\NTSLCoding.tsx -- CodeMirror Luau interface for the traffic console

### Defines:

- code\_\_DEFINES\access.dm
- code\_\_DEFINES\jobs.dm
- code\_\_DEFINES\achievements.dm
- code\_\_DEFINES\logging.dm
- code\_\_DEFINES\NTSL.dm
