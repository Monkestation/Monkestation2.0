import { useState } from 'react';
import {
  Box,
  Button,
  DmIcon,
  Icon,
  Modal,
  NoticeBox,
  Section,
  Stack,
  Table,
  Tooltip,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Gene = {
  ref: string;
  type: string;
  name: string;
  removable: BooleanLike;
};

type CoreGene = Gene & {
  icon: string;
  value: number;
  extract_value: number;
};

type TraitGene = Gene & {
  icon: string;
  description: string;
};

type DiskGene = {
  name: string;
  kind: 'core' | 'reagent' | 'trait';
  type: string;
};

type Data = {
  seed: { name: string; icon: string; icon_state: string } | null;
  yields: BooleanLike;
  disk: { read_only: BooleanLike; gene: DiskGene | null } | null;
  can_insert: BooleanLike;
  core_genes: CoreGene[];
  reagent_genes: Gene[];
  trait_genes: TraitGene[];
};

type Pending = {
  action: 'extract' | 'remove' | 'replace' | 'insert';
  gene?: Gene | CoreGene;
};

type PickProps = {
  onPick: (pending: Pending) => void;
};

export const PlantDnaManipulator = (props) => {
  const { act, data } = useBackend<Data>();
  const [pending, setPending] = useState<Pending | null>(null);

  return (
    <Window width={540} height={680}>
      {pending && (
        <ConfirmModal
          pending={pending}
          onConfirm={() => {
            act(pending.action, { gene: pending.gene?.ref });
            setPending(null);
          }}
          onCancel={() => setPending(null)}
        />
      )}
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Slots onPick={setPending} />
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {data.seed ? (
                <SampleGenes onPick={setPending} />
              ) : (
                <NoticeBox info>
                  Insert a plant sample to use this device.
                </NoticeBox>
              )}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const Slots = (props: PickProps) => {
  const { act, data } = useBackend<Data>();
  const { seed, disk, can_insert } = data;
  const disk_gene = disk?.gene;

  return (
    <Stack>
      <Stack.Item grow basis={0}>
        <Section fill>
          <Stack align="center">
            <Stack.Item>
              {seed ? (
                <DmIcon
                  icon={seed.icon}
                  icon_state={seed.icon_state}
                  width="48px"
                  height="48px"
                  fallback={<Icon name="seedling" size={2} />}
                />
              ) : (
                <Box width="48px" height="48px" textAlign="center">
                  <Icon name="seedling" size={2} color="label" mt={1.5} />
                </Box>
              )}
            </Stack.Item>
            <Stack.Item grow>
              <Box color="label">Sample</Box>
              <Box bold>{seed ? seed.name : 'Empty'}</Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="eject"
                tooltip="Eject"
                disabled={!seed}
                onClick={() => act('eject_seed')}
              />
            </Stack.Item>
          </Stack>
        </Section>
      </Stack.Item>
      <Stack.Item grow basis={0}>
        <Section fill>
          <Stack align="center">
            <Stack.Item>
              <Box width="48px" height="48px" textAlign="center">
                <Icon
                  name={disk?.read_only ? 'lock' : 'floppy-disk'}
                  size={2}
                  color={disk_gene ? 'teal' : 'label'}
                  mt={1.5}
                />
              </Box>
            </Stack.Item>
            <Stack.Item grow>
              <Box color="label">Disk{!!disk?.read_only && ' (read-only)'}</Box>
              <Box bold>
                {disk ? (disk_gene ? disk_gene.name : 'Blank') : 'Empty'}
              </Box>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="eject"
                tooltip="Eject"
                disabled={!disk}
                onClick={() => act('eject_disk')}
              />
            </Stack.Item>
          </Stack>
          {disk_gene && disk_gene.kind !== 'core' && (
            <Button
              fluid
              mt={1}
              icon="syringe"
              disabled={!seed || !can_insert}
              onClick={() => props.onPick({ action: 'insert' })}
            >
              Insert into sample
            </Button>
          )}
        </Section>
      </Stack.Item>
    </Stack>
  );
};

const SampleGenes = (props: PickProps) => {
  const { data } = useBackend<Data>();
  const { disk, can_insert } = data;
  const { onPick } = props;
  const can_extract = !!disk && !disk.read_only;

  return (
    <Table>
      <GroupHeader>Core</GroupHeader>
      {data.core_genes.map((gene) => (
        <Table.Row key={gene.ref} className="candystripe">
          <Table.Cell py={0.25} pl={1}>
            <Icon name={gene.icon} mr={1} width={1.25} />
            {gene.name}
          </Table.Cell>
          <Table.Cell collapsing textAlign="right" px={1}>
            {gene.value}
            {gene.extract_value !== gene.value && (
              <Tooltip content={`Extracts as ${gene.extract_value}`}>
                <Box inline color="average" ml={0.5}>
                  ({gene.extract_value})
                </Box>
              </Tooltip>
            )}
          </Table.Cell>
          <Table.Cell collapsing>
            <Button
              icon="download"
              disabled={!can_extract || !gene.removable}
              onClick={() => onPick({ action: 'extract', gene })}
            >
              Extract
            </Button>
            <Button
              icon="right-left"
              disabled={
                !can_insert || !gene.removable || disk?.gene?.type !== gene.type
              }
              onClick={() => onPick({ action: 'replace', gene })}
            >
              Replace
            </Button>
          </Table.Cell>
        </Table.Row>
      ))}
      {!!data.yields && (
        <>
          <GroupHeader>Content</GroupHeader>
          {data.reagent_genes.map((gene) => (
            <OtherRow key={gene.ref} gene={gene} onPick={onPick} />
          ))}
          <GroupHeader>Traits</GroupHeader>
          {data.trait_genes.map((gene) => (
            <OtherRow key={gene.ref} gene={gene} onPick={onPick} />
          ))}
        </>
      )}
    </Table>
  );
};

const GroupHeader = (props: { children: string }) => (
  <Table.Row header>
    <Table.Cell colSpan={3} pt={1} color="label">
      {props.children}
    </Table.Cell>
  </Table.Row>
);

const OtherRow = (props: PickProps & { gene: Gene | TraitGene }) => {
  const { data } = useBackend<Data>();
  const { disk } = data;
  const { gene, onPick } = props;
  const can_extract = !!disk && !disk.read_only;
  const trait = 'icon' in gene ? gene : null;

  const label = (
    <Box color={gene.removable ? '' : 'label'}>
      {trait && <Icon name={trait.icon} mr={1} width={1.25} />}
      {gene.name}
    </Box>
  );

  return (
    <Table.Row className="candystripe">
      <Table.Cell py={0.25} pl={1} colSpan={2}>
        {trait?.description ? (
          <Tooltip content={trait.description}>{label}</Tooltip>
        ) : (
          label
        )}
      </Table.Cell>
      <Table.Cell collapsing>
        <Button
          icon="download"
          disabled={!can_extract || !gene.removable}
          onClick={() => onPick({ action: 'extract', gene })}
        >
          Extract
        </Button>
        <Button
          icon="trash"
          color="bad"
          disabled={!gene.removable}
          onClick={() => onPick({ action: 'remove', gene })}
        >
          Remove
        </Button>
      </Table.Cell>
    </Table.Row>
  );
};

const ConfirmModal = (props: {
  pending: Pending;
  onConfirm: () => void;
  onCancel: () => void;
}) => {
  const { data } = useBackend<Data>();
  const { seed, disk } = data;
  const { pending, onConfirm, onCancel } = props;
  const gene = pending.gene;
  const core = gene && 'extract_value' in gene ? gene : null;

  return (
    <Modal width="360px">
      <Section title="Confirm operation">
        <Stack vertical>
          <Stack.Item>
            {pending.action === 'insert' && (
              <>
                Insert <b>{disk?.gene?.name}</b> into the <b>{seed?.name}</b>?
              </>
            )}
            {pending.action === 'replace' && (
              <>
                Replace <b>{gene?.name}</b> with <b>{disk?.gene?.name}</b>?
              </>
            )}
            {pending.action === 'remove' && (
              <>
                Remove <b>{gene?.name}</b> from the <b>{seed?.name}</b>?
              </>
            )}
            {pending.action === 'extract' && (
              <>
                Extract <b>{gene?.name}</b> from the <b>{seed?.name}</b>?
              </>
            )}
          </Stack.Item>
          {pending.action === 'extract' && (
            <Stack.Item>
              {core && core.extract_value !== core.value && (
                <NoticeBox info>
                  This device can only extract it as {core.name}{' '}
                  {core.extract_value}.
                </NoticeBox>
              )}
              <NoticeBox danger>
                The sample is destroyed in the process.
              </NoticeBox>
            </Stack.Item>
          )}
          <Stack.Item>
            <Stack justify="flex-end">
              <Stack.Item>
                <Button onClick={onCancel}>Cancel</Button>
              </Stack.Item>
              <Stack.Item>
                <Button color="good" onClick={onConfirm}>
                  Confirm
                </Button>
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Section>
    </Modal>
  );
};
