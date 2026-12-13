import '../styles/interfaces/SeedExtractor.scss';

import { sortBy } from 'es-toolkit';
import { memo, useEffect, useMemo, useRef, useState } from 'react';
import {
  Box,
  Button,
  DmIcon,
  Icon,
  Input,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
  Table,
  Tooltip,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

const ROW_HEIGHT = 36;
const OVERSCAN = 5;

enum SortField {
  Name = 'name',
  Potency = 'potency',
  Yield = 'yield',
  Endurance = 'endurance',
  Lifespan = 'lifespan',
  Maturation = 'maturation',
  Production = 'production',
}

type TraitData = {
  name: string;
  icon: string;
  description: string;
};

type ReagentData = {
  name: string;
  rate: number;
};

type VarietyData = {
  name: string;
  icon: string;
  icon_state: string;
  traits: number[];
  reagents: ReagentData[];
  volume_mod: number;
  volume_units: number;
  mutatelist: string[];
  grind_results: string[];
  juice_results: string[];
  distill_reagent: string | null;
};

type PileRow = [
  id: number,
  variety: number,
  amount: number,
  potency: number,
  plantYield: number,
  endurance: number,
  lifespan: number,
  maturation: number,
  production: number,
];

type Pile = {
  id: number;
  variety: VarietyData;
  name: string;
  amount: number;
  potency: number;
  yield: number;
  endurance: number;
  lifespan: number;
  maturation: number;
  production: number;
};

type SeedExtractorData = {
  // Dynamic
  piles: PileRow[];
  // Static
  varieties: Record<string, VarietyData>;
  trait_db: TraitData[];
  cycle_seconds: number;
};

const STAT_COLUMNS = [
  {
    field: SortField.Potency,
    label: 'PTN',
    tooltip: () =>
      'Potency: Determines product mass, reagent volume and strength of effects.',
  },
  {
    field: SortField.Yield,
    label: 'YLD',
    tooltip: () =>
      'Yield: The number of products gathered in a single harvest.',
  },
  {
    field: SortField.Endurance,
    label: 'END',
    tooltip: () =>
      'Endurance: The health pool of the plant that delays death. Improves quality of resulting food & drinks.',
  },
  {
    field: SortField.Lifespan,
    label: 'LFS',
    tooltip: (cycleSeconds: number) =>
      `Lifespan: The age at which the plant starts decaying, in ${cycleSeconds} second long cycles. Improves quality of resulting food & drinks.`,
  },
  {
    field: SortField.Maturation,
    label: 'MTR',
    tooltip: (cycleSeconds: number) =>
      `Maturation: The age required for the first harvest, in ${cycleSeconds} second long cycles.`,
  },
  {
    field: SortField.Production,
    label: 'PRD',
    tooltip: (cycleSeconds: number) =>
      `Production: The period of product regrowth, in ${cycleSeconds} second long cycles.`,
  },
];

export const SeedExtractor = (props) => {
  const { data } = useBackend<SeedExtractorData>();
  const { varieties, trait_db, cycle_seconds } = data;
  const [searchText, setSearchText] = useState('');
  const [sortField, setSortField] = useState(SortField.Name);
  const [scrapping, setScrapping] = useState(false);
  const [firstRow, setFirstRow] = useState(0);
  const [viewportHeight, setViewportHeight] = useState(0);
  const listRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const list = listRef.current;
    if (!list) {
      return;
    }
    const observer = new ResizeObserver(() =>
      setViewportHeight(list.clientHeight),
    );
    observer.observe(list);
    return () => observer.disconnect();
  }, []);

  // a full update can lag behind a data-only one, so a pile may point at a
  // variety we haven't received yet
  const piles = useMemo(
    () =>
      data.piles.flatMap(
        ([
          id,
          varietyId,
          amount,
          potency,
          plantYield,
          endurance,
          lifespan,
          maturation,
          production,
        ]): Pile[] => {
          const variety = varieties[varietyId];
          if (!variety) {
            return [];
          }
          return [
            {
              id,
              variety,
              name: variety.name,
              amount,
              potency,
              yield: plantYield,
              endurance,
              lifespan,
              maturation,
              production,
            },
          ];
        },
      ),
    [data.piles, varieties],
  );

  const filtered = useMemo(() => {
    const needle = searchText.trim().toLowerCase();
    if (!needle) {
      return piles;
    }
    const matching = new Set(
      Object.values(varieties).filter((variety) =>
        createSearchableString(variety).includes(needle),
      ),
    );
    return piles.filter((pile) => matching.has(pile.variety));
  }, [piles, varieties, searchText]);

  const sorted = useMemo(() => {
    if (sortField === SortField.Name) {
      return sortBy(filtered, [(pile) => pile.name]);
    }
    return sortBy(filtered, [(pile) => pile[sortField]]).toReversed();
  }, [filtered, sortField]);

  const start = Math.max(0, Math.min(firstRow, sorted.length) - OVERSCAN);
  const end = Math.min(
    sorted.length,
    start + Math.ceil(viewportHeight / ROW_HEIGHT) + OVERSCAN * 2,
  );

  return (
    <Window width={800} height={500}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item grow>
            <Section
              fill
              scrollable
              ref={listRef}
              onScroll={() =>
                setFirstRow(
                  Math.floor((listRef.current?.scrollTop ?? 0) / ROW_HEIGHT),
                )
              }
            >
              <div className="SeedExtractor__header SeedExtractor__grid">
                <div className="SeedExtractor__search">
                  <Input
                    autoFocus
                    placeholder="Search..."
                    value={searchText}
                    onChange={setSearchText}
                    fluid
                    expensive
                  />
                </div>
                {STAT_COLUMNS.map((column) => (
                  <Tooltip
                    key={column.field}
                    content={column.tooltip(cycle_seconds)}
                  >
                    <Box
                      className="SeedExtractor__sort"
                      onClick={() => setSortField(column.field)}
                    >
                      {column.label}
                    </Box>
                  </Tooltip>
                ))}
                <div className="SeedExtractor__actions">
                  {sortField !== SortField.Name && (
                    <Tooltip content="Reset sorting">
                      <Button
                        color="transparent"
                        icon="refresh"
                        onClick={() => setSortField(SortField.Name)}
                      />
                    </Tooltip>
                  )}
                  <Tooltip content={scrapping ? 'Take seeds' : 'Scrap seeds'}>
                    <Button
                      icon={scrapping ? 'eject' : 'trash'}
                      color={scrapping ? '' : 'bad'}
                      onClick={() => setScrapping(!scrapping)}
                    />
                  </Tooltip>
                </div>
              </div>
              <div
                className="SeedExtractor__body"
                style={{ height: sorted.length * ROW_HEIGHT }}
              >
                <div
                  className="SeedExtractor__rows"
                  style={{ transform: `translateY(${start * ROW_HEIGHT}px)` }}
                >
                  {sorted.slice(start, end).map((pile) => (
                    <SeedRow
                      key={pile.id}
                      pile={pile}
                      trait_db={trait_db}
                      scrapping={scrapping}
                    />
                  ))}
                </div>
              </div>
              {sorted.length === 0 && (
                <NoticeBox m={1} p={1}>
                  No seeds found.
                </NoticeBox>
              )}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

type SeedRowProps = {
  pile: Pile;
  trait_db: TraitData[];
  scrapping: boolean;
};

const SeedRow = memo((props: SeedRowProps) => {
  const { pile, trait_db, scrapping } = props;
  const { variety } = pile;
  const { act } = useBackend();

  return (
    <div
      className="SeedExtractor__row SeedExtractor__grid"
      style={{ height: ROW_HEIGHT }}
    >
      <DmIcon
        icon={variety.icon}
        icon_state={variety.icon_state}
        fallback={<Icon name="spinner" spin />}
        height="32px"
        width="32px"
      />
      <div className="SeedExtractor__name">{`${pile.amount}x ${pile.name}`}</div>
      <div className="SeedExtractor__traits">
        {variety.traits.map((trait) => (
          <TraitTooltip key={trait} trait={trait_db[trait]} />
        ))}
        {!!variety.mutatelist.length && (
          <Tooltip content={`Mutates into: ${variety.mutatelist.join(', ')}`}>
            <Icon name="dna" m={0.5} />
          </Tooltip>
        )}
        {variety.reagents.length > 0 && (
          <Tooltip
            content={
              <ReagentTooltip
                reagents={variety.reagents}
                grind_results={variety.grind_results}
                potency={pile.potency}
                volume_mod={variety.volume_mod}
                volume_units={variety.volume_units}
              />
            }
          >
            <Icon name="blender" m={0.5} />
          </Tooltip>
        )}
        {variety.juice_results.length > 0 && (
          <Tooltip
            content={`Juicing result: ${variety.juice_results.join(', ')}`}
          >
            <Icon name="glass-water" m={0.5} />
          </Tooltip>
        )}
        {!!variety.distill_reagent && (
          <Tooltip content={`Ferments into: ${variety.distill_reagent}`}>
            <Icon name="wine-bottle" m={0.5} />
          </Tooltip>
        )}
      </div>
      <Level value={pile.potency} max={100} />
      <Level value={pile.yield} max={10} />
      <Level value={pile.endurance} max={100} />
      <Level value={pile.lifespan} max={100} />
      <Box textAlign="center">{pile.maturation}</Box>
      <Box textAlign="center">{pile.production}</Box>
      <div className="SeedExtractor__actions">
        {scrapping ? (
          <Button
            icon="trash"
            color="bad"
            onClick={() => act('scrap', { item: pile.id })}
          >
            Scrap
          </Button>
        ) : (
          <Button icon="eject" onClick={() => act('take', { item: pile.id })}>
            Take
          </Button>
        )}
      </div>
    </div>
  );
});

type LevelProps = {
  value: number;
  max: number;
};

const Level = (props: LevelProps) => {
  const { value, max } = props;
  return (
    <ProgressBar
      value={value}
      maxValue={max}
      ranges={{
        bad: [0, max * 0.2],
        good: [max * 0.8, max],
      }}
    >
      <span
        style={{
          textShadow: '1px 1px 0 black',
        }}
      >
        {value}
      </span>
    </ProgressBar>
  );
};

type ReagentTooltipProps = {
  reagents: ReagentData[];
  grind_results: string[];
  potency: number;
  volume_mod: number;
  volume_units: number;
};

const ReagentTooltip = (props: ReagentTooltipProps) => {
  let rate_total = 0;
  props.reagents.forEach((reagent) => {
    rate_total += reagent.rate;
  });
  const reagent_volumes: number[] = [];
  const reagent_percentages: number[] = [];
  props.reagents.forEach((reagent) => {
    reagent_percentages.push(reagent.rate / Math.max(1, rate_total));
    reagent_volumes.push(
      Math.max(
        Math.round(
          props.volume_units *
            (props.potency / 100) *
            (reagent.rate / Math.max(1, rate_total)) *
            props.volume_mod,
        ),
        1,
      ),
    );
  });
  return (
    <Table>
      <Table.Row header>
        <Table.Cell colSpan={3}>Reagents on grind:</Table.Cell>
      </Table.Row>
      {props.reagents.map((reagent, i) => (
        <Table.Row key={i}>
          <Table.Cell>{reagent.name}</Table.Cell>
          <Table.Cell py={0.5} pl={2} textAlign={'right'}>
            {reagent_volumes[i]}u
          </Table.Cell>
          <Table.Cell py={0.5} pl={2} textAlign={'right'}>
            {rate_total > 1 && '~'}
            {Math.round(reagent_percentages[i] * 100)}%
          </Table.Cell>
        </Table.Row>
      ))}
      <Table.Row>
        <Table.Cell colSpan={3} style={{ borderTop: '1px dotted gray' }} />
      </Table.Row>
      <Table.Row header>
        <Table.Cell pt={1.5}>Total</Table.Cell>
        <Table.Cell py={0.5} pl={2} textAlign={'right'}>
          {Math.round(reagent_volumes.reduce((a, b) => a + b))}u
        </Table.Cell>
        <Table.Cell py={0.5} pl={2} textAlign={'right'}>
          {Math.round(rate_total * 100)}%
        </Table.Cell>
      </Table.Row>
      <Table.Row header>
        <Table.Cell>Capacity</Table.Cell>
        <Table.Cell py={0.5} pl={2} textAlign={'right'}>
          {props.volume_units}u
        </Table.Cell>
        <Table.Cell />
      </Table.Row>
      {!!props.grind_results.length && (
        <>
          <Table.Row>
            <Table.Cell colSpan={3} style={{ borderTop: '1px dotted gray' }} />
          </Table.Row>
          <Table.Row header>
            <Table.Cell colSpan={3} pt={1}>
              Nutriments turn into:
            </Table.Cell>
          </Table.Row>
          {props.grind_results.map((reagent, i) => (
            <Table.Row key={i}>
              <Table.Cell colSpan={3}>{reagent}</Table.Cell>
            </Table.Row>
          ))}
        </>
      )}
    </Table>
  );
};

const TraitTooltip = (props: { trait: TraitData | undefined }) => {
  const { trait } = props;
  if (!trait) {
    return;
  }
  return (
    <Tooltip
      content={
        <Table>
          <Table.Row header>
            <Table.Cell>
              <Icon name={trait.icon} mr={1} />
              {trait.name}
            </Table.Cell>
          </Table.Row>
          {!!trait.description && (
            <Table.Row>
              <Table.Cell>{trait.description}</Table.Cell>
            </Table.Row>
          )}
        </Table>
      }
    >
      <Icon name={trait.icon} m={0.5} />
    </Tooltip>
  );
};

const createSearchableString = (variety: VarietyData): string => {
  const reagentNames = variety.reagents
    .map((reagent) => reagent.name)
    .join(' ');
  return `${variety.name} ${reagentNames}`.toLowerCase();
};
