import { useState } from 'react';
import {
  Box,
  Button,
  ColorBox,
  Dropdown,
  Input,
  Section,
  Stack,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';
import { createSearch } from 'tgui-core/string';

import { useBackend } from '../../backend';
import type {
  LimbMarking,
  LimbMarkingsInfo,
  PreferencesMenuData,
} from './data';
import { PreferencesPreview } from './PreferencesPreview';
import { ServerPreferencesFetcher } from './ServerPreferencesFetcher';

enum Zone {
  Head = 'head',
  Chest = 'chest',
  LeftArm = 'l_arm',
  RightArm = 'r_arm',
  LeftLeg = 'l_leg',
  RightLeg = 'r_leg',
}

const ZONE_NAMES: Record<Zone, string> = {
  [Zone.Head]: 'Head',
  [Zone.Chest]: 'Chest',
  [Zone.LeftArm]: 'Left arm',
  [Zone.RightArm]: 'Right arm',
  [Zone.LeftLeg]: 'Left leg',
  [Zone.RightLeg]: 'Right leg',
};

const ZONE_ORDER = [
  Zone.Head,
  Zone.Chest,
  Zone.LeftArm,
  Zone.RightArm,
  Zone.LeftLeg,
  Zone.RightLeg,
];

/** What the chooser is picking for: a new marking on a zone, or a replacement for one row. */
type Choosing = { zone: Zone; index: number | null };

function Thumbnail(props: { info: LimbMarkingsInfo; name: string }) {
  return (
    <Box className="PreferencesMenu__Markings__thumbnail">
      <Box
        className={classes([
          'limb_markings32x32',
          props.info.icons[props.name],
        ])}
      />
    </Box>
  );
}

function MarkingChooser(props: {
  info: LimbMarkingsInfo;
  choosing: Choosing;
  taken: string[];
  onDone: () => void;
}) {
  const { act } = useBackend<PreferencesMenuData>();
  const { info, choosing, taken, onDone } = props;
  const [search, setSearch] = useState('');
  const matches = info.markings_by_zone[choosing.zone].filter(
    createSearch(search, (name: string) => name),
  );

  return (
    <Section
      fill
      scrollable
      title={`${choosing.index === null ? 'Add to' : 'Swap on'} ${ZONE_NAMES[choosing.zone].toLowerCase()}`}
      buttons={<Button icon="arrow-left" onClick={onDone} />}
    >
      <Input
        autoFocus
        fluid
        placeholder="Search..."
        value={search}
        onChange={(value) => setSearch(value)}
        mb={1}
      />
      <Box className="PreferencesMenu__Markings__grid">
        {matches.map((name) => (
          <Button
            key={name}
            className="PreferencesMenu__Markings__choice"
            disabled={taken.includes(name)}
            onClick={() => {
              act(
                choosing.index === null
                  ? 'add_limb_marking'
                  : 'change_limb_marking',
                { zone: choosing.zone, index: choosing.index, name },
              );
              onDone();
            }}
          >
            <Thumbnail info={info} name={name} />
            <Box className="PreferencesMenu__Markings__choiceName">{name}</Box>
          </Button>
        ))}
      </Box>
    </Section>
  );
}

function MarkingRow(props: {
  info: LimbMarkingsInfo;
  zone: Zone;
  index: number;
  count: number;
  marking: LimbMarking;
  onSwap: () => void;
}) {
  const { act } = useBackend<PreferencesMenuData>();
  const { info, zone, index, count, marking, onSwap } = props;
  const params = { zone, index };

  return (
    <Stack align="center" className="PreferencesMenu__Markings__row">
      <Stack.Item>
        <Thumbnail info={info} name={marking.name} />
      </Stack.Item>
      <Stack.Item grow basis={0}>
        <Button fluid ellipsis tooltip="Swap" onClick={onSwap}>
          {marking.name}
        </Button>
      </Stack.Item>
      <Stack.Item>
        <Button
          tooltip="Color"
          onClick={() => act('color_limb_marking', params)}
        >
          <ColorBox color={marking.color} />
        </Button>
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="lightbulb"
          selected={!!marking.glow}
          tooltip="Glow in the dark"
          onClick={() => act('toggle_limb_marking_glow', params)}
        />
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="arrow-up"
          disabled={index === 1}
          tooltip="Draw under"
          onClick={() => act('move_limb_marking', { ...params, up: true })}
        />
        <Button
          icon="arrow-down"
          disabled={index === count}
          tooltip="Draw on top"
          onClick={() => act('move_limb_marking', { ...params, up: false })}
        />
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="times"
          color="bad"
          tooltip="Remove"
          onClick={() => act('remove_limb_marking', params)}
        />
      </Stack.Item>
    </Stack>
  );
}

function ZoneMarkings(props: {
  info: LimbMarkingsInfo;
  zone: Zone;
  onChoose: (choosing: Choosing) => void;
}) {
  const { data } = useBackend<PreferencesMenuData>();
  const { info, zone, onChoose } = props;
  const markings = data.limb_markings[zone] ?? [];

  return (
    <Section
      title={ZONE_NAMES[zone]}
      buttons={
        <Button
          icon="plus"
          disabled={markings.length >= info.max_per_zone}
          onClick={() => onChoose({ zone, index: null })}
        >
          Add
        </Button>
      }
    >
      {markings.map((marking, i) => (
        <MarkingRow
          key={marking.name}
          info={info}
          zone={zone}
          index={i + 1}
          count={markings.length}
          marking={marking}
          onSwap={() => onChoose({ zone, index: i + 1 })}
        />
      ))}
    </Section>
  );
}

function PresetPicker(props: { info: LimbMarkingsInfo }) {
  const { act } = useBackend<PreferencesMenuData>();
  const [preset, setPreset] = useState<string | null>(null);

  return (
    <Stack align="center">
      <Stack.Item grow>
        <Dropdown
          width="100%"
          placeholder="Preset..."
          options={props.info.presets}
          selected={preset}
          onSelected={(value) => setPreset(value)}
        />
      </Stack.Item>
      <Stack.Item>
        <Button.Confirm
          disabled={!preset}
          confirmContent="Replace all?"
          onClick={() => act('apply_limb_marking_preset', { preset })}
        >
          Apply
        </Button.Confirm>
      </Stack.Item>
    </Stack>
  );
}

function Preview() {
  const { act, data } = useBackend<PreferencesMenuData>();
  return (
    <Stack vertical fill>
      <Stack.Item grow>
        <PreferencesPreview height="100%" id={data.character_preview_view} />
      </Stack.Item>
      <Stack.Item>
        <Stack>
          <Stack.Item grow basis={0}>
            <Button fluid icon="undo" onClick={() => act('rotate')}>
              Rotate
            </Button>
          </Stack.Item>
          <Stack.Item grow basis={0}>
            <Button
              fluid
              icon="shirt"
              selected={!!data.show_job_clothes}
              onClick={() => act('toggle_preview_clothes')}
            >
              Clothes
            </Button>
          </Stack.Item>
        </Stack>
      </Stack.Item>
    </Stack>
  );
}

function takenOn(data: PreferencesMenuData, zone: Zone): string[] {
  return (data.limb_markings[zone] ?? []).map((marking) => marking.name);
}

function MarkingsLayout(props: { info: LimbMarkingsInfo }) {
  const { data } = useBackend<PreferencesMenuData>();
  const { info } = props;
  const [choosing, setChoosing] = useState<Choosing | null>(null);

  return (
    <Stack fill>
      <Stack.Item width="220px">
        <Stack vertical fill>
          <Stack.Item>
            <PresetPicker info={info} />
          </Stack.Item>
          <Stack.Item grow>
            <Preview />
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item grow basis={0}>
        {choosing ? (
          <MarkingChooser
            info={info}
            choosing={choosing}
            taken={takenOn(data, choosing.zone)}
            onDone={() => setChoosing(null)}
          />
        ) : (
          <Section fill scrollable>
            <Box className="PreferencesMenu__Markings__zones">
              {ZONE_ORDER.map((zone) => (
                <ZoneMarkings
                  key={zone}
                  info={info}
                  zone={zone}
                  onChoose={setChoosing}
                />
              ))}
            </Box>
          </Section>
        )}
      </Stack.Item>
    </Stack>
  );
}

export function MarkingsPage() {
  return (
    <ServerPreferencesFetcher
      render={(serverData) =>
        serverData ? <MarkingsLayout info={serverData.limb_markings} /> : null
      }
    />
  );
}
