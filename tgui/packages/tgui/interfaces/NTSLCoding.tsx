import type { Completion } from '@codemirror/autocomplete';
import { useEffect, useMemo, useRef, useState } from 'react';
import {
  Box,
  Divider,
  Input,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { UI_UPDATE } from 'tgui-core/constants';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Button } from '../components';
import { RADIO_CHANNELS } from '../constants';
import { Window } from '../layouts';
import { LuaCodeEditor } from './LuaEditor/LuaCodeEditor';

enum TAB {
  COMPILE = 1,
  NETWORK = 2,
  MEMORY = 3,
  LOGS = 4,
  REFERENCE = 5,
}

type MemoryEntry = {
  key: string;
  value: string;
};

type ServerData = {
  run_code: BooleanLike;
  server: string;
  server_id: string;
  server_name: string;
  ready: BooleanLike;
  memory_bytes: number;
  total_steps: number;
  max_steps: number;
  error_count: number;
  memory?: MemoryEntry[];
};

type Data = {
  admin_view: BooleanLike;
  emagged: BooleanLike;
  stored_code: string;
  last_error?: string;
  user_name: string;
  network: string;
  compiler_output: string[];
  runtime_log: string[];
  access_log: string[];
  shared_memory?: MemoryEntry[];
  server_data: ServerData[];
};

function formatKiB(bytes: number): string {
  return `${(bytes / 1024).toFixed(1)} KiB`;
}

export const NTSLCoding = () => {
  const { act, data, config } = useBackend<Data>();
  const { emagged, user_name, admin_view, stored_code, last_error } = data;

  const winWidth = Math.min(
    user_name ? 1100 : 260,
    window.screen.availWidth * 0.7,
  );
  const winHeight = Math.min(
    user_name ? 660 : 240,
    window.screen.availHeight * 0.8,
  );

  const [localCode, setLocalCode] = useState(stored_code ?? '');
  const [lintError, setLintError] = useState<string | undefined>(last_error);
  const [tab, setTab] = useState<TAB>(TAB.COMPILE);

  const dynamicMembers = useMemo<Record<string, Completion[]>>(() => {
    const sharedItems: Completion[] = (data.shared_memory ?? []).map(
      (entry) => ({
        label: entry.key,
        type: 'property',
        detail: entry.value,
        info: `Shared (${data.network})`,
      }),
    );

    const byKey = new Map<string, { server: string; value: string }[]>();
    for (const server of data.server_data ?? []) {
      for (const entry of server.memory ?? []) {
        const list = byKey.get(entry.key) ?? [];
        list.push({ server: server.server_id, value: entry.value });
        byKey.set(entry.key, list);
      }
    }
    const serverItems: Completion[] = [];
    for (const [key, entries] of byKey) {
      const first = entries[0];
      const allSame = entries.every((e) => e.value === first.value);
      serverItems.push({
        label: key,
        type: 'property',
        detail: allSame ? first.value : `${entries.length} servers`,
        info: entries.map((e) => `${e.server}: ${e.value}`).join('\n'),
      });
    }

    return {
      memory: sharedItems,
      server_memory: serverItems,
    };
  }, [data.shared_memory, data.server_data, data.network]);

  const lastRemoteCodeRef = useRef<string | undefined>(undefined);
  const latestCodeRef = useRef(localCode);
  latestCodeRef.current = localCode;

  useEffect(() => {
    if (
      stored_code !== undefined &&
      stored_code !== lastRemoteCodeRef.current
    ) {
      lastRemoteCodeRef.current = stored_code;
      setLocalCode(stored_code);
    }
  }, [stored_code]);

  useEffect(() => {
    setLintError(last_error || undefined);
  }, [data, last_error]);

  const readOnly = !user_name || config.status <= UI_UPDATE;

  const handleSave = () => {
    const code = latestCodeRef.current;
    if (!code) {
      return;
    }
    act('save_code', { saved_code: code });
  };

  const handleCompile = () => {
    act('save_and_compile', { saved_code: latestCodeRef.current });
  };

  return (
    <Window title="Traffic Control Console" width={winWidth} height={winHeight}>
      <Window.Content>
        <Stack fill>
          {!!user_name && (
            <Stack.Item grow>
              <Section fill>
                <LuaCodeEditor
                  value={localCode}
                  isolated
                  definitionsAsset="tcomms_lua_definitions.json"
                  chunkName="tcomms"
                  readOnly={readOnly}
                  errorMessage={lintError}
                  dynamicMembers={dynamicMembers}
                  onChange={(next) => {
                    setLocalCode(next);
                    setLintError(undefined);
                  }}
                  onSave={handleSave}
                  onRun={handleCompile}
                />
              </Section>
            </Stack.Item>
          )}
          <Stack.Item width="330px">
            <Stack fill vertical>
              {!!admin_view && (
                <Stack.Item>
                  <Button
                    fluid
                    icon="power-off"
                    color="red"
                    onClick={() => act('admin_reset')}
                  >
                    !(ADMIN) reset code and compile!
                  </Button>
                </Stack.Item>
              )}
              <Stack.Item>
                <Section>
                  {user_name ? (
                    <Stack align="center">
                      <Stack.Item>
                        <Button
                          icon="power-off"
                          color="purple"
                          disabled={!!emagged}
                          onClick={() => act('log_out')}
                        >
                          Log Out
                        </Button>
                      </Stack.Item>
                      <Stack.Item grow>{user_name}</Stack.Item>
                    </Stack>
                  ) : (
                    <Button
                      icon="power-off"
                      color="green"
                      onClick={() => act('log_in')}
                    >
                      Log In
                    </Button>
                  )}
                </Section>
              </Stack.Item>
              {!!user_name && (
                <Stack.Item grow>
                  <Section fill>
                    <Stack fill vertical>
                      <Stack.Item>
                        <Tabs>
                          <Tabs.Tab
                            selected={tab === TAB.COMPILE}
                            onClick={() => setTab(TAB.COMPILE)}
                          >
                            Compile
                          </Tabs.Tab>
                          <Tabs.Tab
                            selected={tab === TAB.NETWORK}
                            onClick={() => setTab(TAB.NETWORK)}
                          >
                            Network
                          </Tabs.Tab>
                          <Tabs.Tab
                            selected={tab === TAB.MEMORY}
                            onClick={() => setTab(TAB.MEMORY)}
                          >
                            Memory
                          </Tabs.Tab>
                          <Tabs.Tab
                            selected={tab === TAB.LOGS}
                            onClick={() => setTab(TAB.LOGS)}
                          >
                            Logs
                          </Tabs.Tab>
                          <Tabs.Tab
                            selected={tab === TAB.REFERENCE}
                            onClick={() => setTab(TAB.REFERENCE)}
                          >
                            Ref
                          </Tabs.Tab>
                        </Tabs>
                      </Stack.Item>
                      <Stack.Item grow>
                        {tab === TAB.COMPILE && (
                          <CompilerOutput
                            code={localCode}
                            onSave={handleSave}
                            onCompile={handleCompile}
                          />
                        )}
                        {tab === TAB.NETWORK && <ServerList />}
                        {tab === TAB.MEMORY && <MemoryViewer />}
                        {tab === TAB.LOGS && <LogViewer />}
                        {tab === TAB.REFERENCE && <Guide />}
                      </Stack.Item>
                    </Stack>
                  </Section>
                </Stack.Item>
              )}
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

type CompilerOutputProps = {
  code: string;
  onSave: () => void;
  onCompile: () => void;
};

const CompilerOutput = (props: CompilerOutputProps) => {
  const { act, data } = useBackend<Data>();
  const { compiler_output, runtime_log } = data;
  const { code, onSave, onCompile } = props;

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Stack>
          <Stack.Item>
            <Button
              icon="save"
              disabled={code === ''}
              tooltip="Save script (Ctrl+S)"
              onClick={onSave}
            >
              Save
            </Button>
          </Stack.Item>
          <Stack.Item grow>
            <Button
              fluid
              icon="running"
              tooltip="Save & compile to linked servers (Ctrl+Enter or Ctrl+Shift+B)"
              onClick={onCompile}
            >
              Compile & Run
            </Button>
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item>
        <Divider />
      </Stack.Item>
      <Stack.Item grow basis="45%">
        <Section fill scrollable title="Compiler">
          {compiler_output?.length
            ? compiler_output.map((msg, i) => <Box key={i}>{msg}</Box>)
            : 'No compile errors.'}
        </Section>
      </Stack.Item>
      <Stack.Item grow basis="55%">
        <Section
          fill
          scrollable
          title="Runtime Output"
          buttons={
            <Button
              icon="trash"
              tooltip="Clear runtime output"
              onClick={() => act('clear_runtime_log')}
            />
          }
        >
          {runtime_log?.length ? (
            runtime_log.map((line, i) => (
              <Box key={i} fontSize="0.9em">
                {line}
              </Box>
            ))
          ) : (
            <Box color="label">No print() or runtime messages.</Box>
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const ServerList = () => {
  const { act, data } = useBackend<Data>();
  const { network, server_data } = data;

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Button fluid mb={1} icon="sync" onClick={() => act('refresh_servers')}>
          Reconnect to Network
        </Button>
        <Input
          fluid
          value={network}
          onBlur={(value) =>
            act('set_network', {
              new_network: value,
            })
          }
        />
      </Stack.Item>
      <Stack.Item>
        <Divider />
      </Stack.Item>
      <Stack.Item grow>
        <Section fill scrollable>
          {server_data.map((server, index) => (
            <Box key={index} mb={0.5}>
              <Button.Checkbox
                fluid
                checked={!!server.run_code}
                onClick={() =>
                  act('toggle_code_execution', {
                    selected_server: server.server,
                  })
                }
              >
                {server.server_name}
              </Button.Checkbox>
              {!!server.ready && (
                <Box color="label" fontSize="0.85em" pl={1}>
                  {formatKiB(server.memory_bytes)} / 2048 KiB
                  {server.error_count > 0
                    ? ` | ${server.error_count} errors`
                    : ''}
                  <Box>
                    {server.total_steps.toLocaleString()} steps total /{' '}
                    {server.max_steps.toLocaleString()} max
                  </Box>
                </Box>
              )}
            </Box>
          ))}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const MemoryViewer = () => {
  const { act, data } = useBackend<Data>();
  const { network, shared_memory, server_data } = data;
  const [search, setSearch] = useState('');
  const needle = search.trim().toLowerCase();

  const matchesFilter = (entry: MemoryEntry) =>
    !needle ||
    entry.key.toLowerCase().includes(needle) ||
    entry.value.toLowerCase().includes(needle);

  const sharedTotal = shared_memory?.length ?? 0;
  const sharedEntries = (shared_memory ?? []).filter(matchesFilter);

  const serversWithMem = (server_data ?? [])
    .map((server) => {
      const entries = (server.memory ?? []).filter(matchesFilter);
      return { server, entries, total: server.memory?.length ?? 0 };
    })
    .filter((item) => item.entries.length > 0);

  const hasAny = sharedEntries.length > 0 || serversWithMem.length > 0;

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Input
          fluid
          placeholder="Filter memory keys or values..."
          value={search}
          onChange={setSearch}
        />
      </Stack.Item>
      <Stack.Item>
        <Divider />
      </Stack.Item>
      <Stack.Item grow>
        <Section fill scrollable>
          {!hasAny ? (
            <Box color="label">
              {needle
                ? 'No matching memory entries.'
                : 'No memory values stored.'}
            </Box>
          ) : (
            <>
              {sharedEntries.length > 0 && (
                <Section
                  title={`Shared: ${network} (${sharedTotal}/500)`}
                  buttons={
                    <Button.Confirm
                      color="red"
                      icon="trash"
                      confirmIcon="trash"
                      confirmContent={null}
                      tooltip="Clear all shared memory keys on this network"
                      onClick={() => act('clear_shared_mem')}
                    />
                  }
                >
                  {sharedEntries.map((entry) => (
                    <Stack key={entry.key} align="center" mb={0.5}>
                      <Stack.Item grow>
                        <Box
                          fontSize="0.9em"
                          style={{ wordBreak: 'break-word' }}
                        >
                          <code>{entry.key}</code>
                          {' = '}
                          <Box inline color="label">
                            <code>{entry.value}</code>
                          </Box>
                        </Box>
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          color="transparent"
                          icon="times"
                          tooltip={`Delete "${entry.key}"`}
                          onClick={() =>
                            act('delete_shared_mem_key', { key: entry.key })
                          }
                        />
                      </Stack.Item>
                    </Stack>
                  ))}
                </Section>
              )}
              {serversWithMem.map(({ server, entries, total }) => (
                <Section
                  key={server.server}
                  title={`Server: ${server.server_id} (${total}/500)`}
                  buttons={
                    <Button.Confirm
                      color="red"
                      icon="trash"
                      confirmIcon="trash"
                      confirmContent={null}
                      tooltip="Clear all server_memory keys on this server"
                      onClick={() =>
                        act('clear_server_mem', {
                          selected_server: server.server,
                        })
                      }
                    />
                  }
                >
                  {entries.map((entry) => (
                    <Stack key={entry.key} align="center" mb={0.5}>
                      <Stack.Item grow>
                        <Box
                          fontSize="0.9em"
                          style={{ wordBreak: 'break-word' }}
                        >
                          <code>{entry.key}</code>
                          {' = '}
                          <Box inline color="label">
                            <code>{entry.value}</code>
                          </Box>
                        </Box>
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          color="transparent"
                          icon="times"
                          tooltip={`Delete "${entry.key}"`}
                          onClick={() =>
                            act('delete_mem_key', {
                              selected_server: server.server,
                              key: entry.key,
                            })
                          }
                        />
                      </Stack.Item>
                    </Stack>
                  ))}
                </Section>
              ))}
            </>
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const LogViewer = () => {
  const { act, data } = useBackend<Data>();
  const { access_log } = data;

  return (
    <Stack fill vertical>
      <Stack.Item>
        <Button icon="trash" onClick={() => act('clear_logs')}>
          Clear Logs
        </Button>
      </Stack.Item>
      <Stack.Item>
        <Divider />
      </Stack.Item>
      <Stack.Item grow>
        <Section fill scrollable>
          {access_log
            ? access_log.map((access_message, index) => (
                <Box key={index}>{access_message}</Box>
              ))
            : 'Access log could not be found. Please contact an administrator.'}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const blacklistedChannels = [
  'Syndicate',
  'Red Team',
  'Blue Team',
  'Green Team',
  'Yellow Team',
];

const Guide = () => {
  return (
    <Section fill scrollable>
      <b>Entrypoint</b>
      <Box mb={1} fontSize="0.9em">
        Define <code>function process_signal(sig)</code>. Return the modified{' '}
        <code>sig</code> table (or <code>false</code> to drop it).
      </Box>
      <b>Signal Fields (sig)</b>
      <Box mb={1} fontSize="0.9em">
        <code>content</code> (string), <code>freq</code> (number),{' '}
        <code>source</code> (string), <code>job</code> (string),{' '}
        <code>pass</code> (boolean), <code>filters</code> (array of{' '}
        <code>filters.*</code>), <code>language</code> (<code>languages.*</code>
        ), <code>sector</code> (array of z-levels), <code>say</code>,{' '}
        <code>ask</code>, <code>yell</code>, <code>exclaim</code>.
      </Box>
      <b>Globals &amp; Functions</b>
      <Box mb={1} fontSize="0.9em">
        <code>memory</code> (shared across network), <code>server_memory</code>{' '}
        (per-server), <code>SERVER_ID</code>, <code>broadcast(sigTable)</code>,{' '}
        <code>remote_signal(freq, code)</code>, <code>timestamp()</code>,{' '}
        <code>round_time()</code>, <code>print(...)</code>,{' '}
        <code>warn(...)</code>, <code>is_true(v)</code>,{' '}
        <code>table_hash(t)</code>, <code>_exec.steps_used</code>.
      </Box>
      <b>Channels (channels.*)</b>
      <Box mb={1}>
        {RADIO_CHANNELS.filter(
          (channel) => !blacklistedChannels.includes(channel.name),
        ).map((channel, index) => (
          <div key={index} style={{ color: channel.color }}>
            {channel.name}: {channel.freq}
          </div>
        ))}
      </Box>
      <b>Filters (filters.*)</b>
      <Box mb={1} fontSize="0.9em">
        <code>robot</code>, <code>wacky</code>, <code>emphasis</code>,{' '}
        <code>loud</code>, <code>commanding</code>
      </Box>
      <b>Languages (languages.*)</b>
      <Box fontSize="0.9em">
        <code>common</code>, <code>monkey</code>, <code>robot</code>,{' '}
        <code>draconic</code>, <code>beachtongue</code>, <code>sylvan</code>,{' '}
        <code>voltaic</code>, <code>calcic</code>, <code>moffic</code>,{' '}
        <code>ash</code>, <code>yangyu</code>, <code>uncommon</code>,{' '}
        <code>goblin</code>, <code>nekomimetic</code>, <code>slime</code>
      </Box>
    </Section>
  );
};
