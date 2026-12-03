import type { BooleanLike } from 'common/react';
import { type SetStateAction, useState } from 'react';
import { sanitizeText } from 'tgui/sanitize';
import {
  Box,
  Button,
  DmIcon,
  Icon,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  type Objective,
  ObjectivePrintout,
  ReplaceObjectivesButton,
} from './common/Objectives';

type VampireInformation = {
  clan: ClanInfo[];
  in_clan: BooleanLike;
  powers: PowerInfo[];
  vassal_count: number;
  max_vassals: number;
  favorite_vassal: string | null;
  objectives: Objective[];
  can_change_objective: BooleanLike;
};

type ClanInfo = {
  name: string;
  description: string;
  icon: string;
  icon_state: string;
};

type PowerInfo = {
  name: string;
  explanation: string;
  icon: string;
  icon_state: string;
  cost: string;
  constant_cost: string;
  cooldown: string;
};

enum InfoTab {
  General = 1,
  Basics,
  Powers,
}

export const AntagInfoVampire = () => {
  // Set default to 2 so Basics (now in the middle) opens by default
  const [tab, setTab] = useState(InfoTab.Basics);

  return (
    <Window width={700} height={750} theme="spookyconsole">
      <Window.Content>
        <Box align="center" style={{ width: '100%' }}>
          <Tabs className="vamp-top-tabs">
            <Tabs.Tab
              className="vamp-top-tab"
              selected={tab === InfoTab.General}
              onClick={() => setTab(InfoTab.General)}
            >
              General Guide
            </Tabs.Tab>

            <Tabs.Tab
              className="vamp-top-tab vamp-top-tab--featured"
              selected={tab === InfoTab.Basics}
              onClick={() => setTab(InfoTab.Basics)}
            >
              Basics
            </Tabs.Tab>

            <Tabs.Tab
              className="vamp-top-tab"
              selected={tab === InfoTab.Powers}
              onClick={() => setTab(InfoTab.Powers)}
            >
              Powers
            </Tabs.Tab>
          </Tabs>
        </Box>

        {tab === InfoTab.General && <VampireGuide />}
        {tab === InfoTab.Basics && <VampireIntroduction setTab={setTab} />}
        {tab === InfoTab.Powers && <PowerSection />}
      </Window.Content>
    </Window>
  );
};

const VampireIntroduction = (props: {
  setTab: React.Dispatch<SetStateAction<InfoTab>>;
}) => {
  const { data } = useBackend<VampireInformation>();
  const {
    objectives,
    vassal_count,
    max_vassals,
    favorite_vassal,
    can_change_objective,
  } = data;
  return (
    <Stack vertical fill>
      <Stack.Item grow maxHeight="220px">
        <Section fill scrollable title="Objectives">
          <ObjectivePrintout
            objectives={objectives}
            titleMessage=""
            objectiveFollowup={
              <ReplaceObjectivesButton
                can_change_objective={can_change_objective}
                button_title={'Acquire New Tastes'}
                button_colour={'red'}
              />
            }
          />
        </Section>
      </Stack.Item>
      <Stack.Item textAlign="center">
        <Box
          fontSize="130%"
          mb={1}
          bold
          className={vassal_count >= max_vassals ? 'vamp-blood' : undefined}
        >
          Vassals: {vassal_count} / {max_vassals}
        </Box>
        {!!favorite_vassal && <Box mb={1}>Favorite: {favorite_vassal}</Box>}
      </Stack.Item>
      <Stack.Item textAlign="center">
        <Button
          fluid
          align="middle"
          fontSize="200%"
          onClick={() => props.setTab(InfoTab.General)}
        >
          Confused? Read the guide!
        </Button>
      </Stack.Item>
      <Stack.Item grow>
        <ClanSection />
      </Stack.Item>
    </Stack>
  );
};

enum GuideTab {
  Basics = 1,
  Humanity,
  Leveling,
  Vitae,
  Combat,
  Haven,
  Structures,
  Vassals,
}

const VampireGuide = () => {
  const [tab, setTab] = useState(GuideTab.Basics);

  return (
    <Section title="Guide">
      <Stack>
        <Stack.Item>
          <Tabs vertical>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Basics}
              onClick={() => setTab(GuideTab.Basics)}
            >
              The Basics
            </Tabs.Tab>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Humanity}
              onClick={() => setTab(GuideTab.Humanity)}
            >
              Humanity
            </Tabs.Tab>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Leveling}
              onClick={() => setTab(GuideTab.Leveling)}
            >
              Leveling
            </Tabs.Tab>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Vitae}
              onClick={() => setTab(GuideTab.Vitae)}
            >
              Vitae
            </Tabs.Tab>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Combat}
              onClick={() => setTab(GuideTab.Combat)}
            >
              Combat
            </Tabs.Tab>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Haven}
              onClick={() => setTab(GuideTab.Haven)}
            >
              Your Haven
            </Tabs.Tab>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Structures}
              onClick={() => setTab(GuideTab.Structures)}
            >
              Structures
            </Tabs.Tab>
            <Tabs.Tab
              icon="list"
              className="vamp-guide-tab"
              selected={tab === GuideTab.Vassals}
              onClick={() => setTab(GuideTab.Vassals)}
            >
              Vassals
            </Tabs.Tab>
          </Tabs>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow basis={0} style={{ overflow: 'auto' }}>
          {tab === GuideTab.Basics && (
            <Box>
              <Box fontSize="18px" className="vamp-arcane" bold>
                So you&apos;re a big bad vampire. Congrats.
              </Box>
              <Box fontSize="26px" className="vamp-blood" bold>
                Now keep it to yourself.
              </Box>
              <Box align="right" fontSize="10px" className="vamp-muted">
                - &apos;Smiling&apos; Jack, Los Angeles, circa 2001-2008.
              </Box>
              <br />
              Vampires survive because mortals think they&apos;re myths.
              That&apos;s the{' '}
              <Box inline className="vamp-masquerade">
                Masquerade
              </Box>
              . The wolf doesn&apos;t want the sheep to know they&apos;re there.
              Except these sheep have guns.
              <Box inline fontSize="14px" className="vamp-blood" bold>
                {' '}
                You <i>must</i> stay hidden.
              </Box>
              <br />
              <br />
              <Box fontSize="16px" className="vamp-masquerade" bold>
                Blending In
              </Box>
              You&apos;re dead: no breath, heartbeat, or need for food. That
              makes you stand out. Avoid doctors, health scans, and especially
              the{' '}
              <Box inline className="vamp-curator">
                Curator
              </Box>
              . They know vampires exist and can expose you.
              <Box mt={1} className="vamp-tip">
                <b>Tip:</b> You have incredible powers, but using them draws
                attention. Wise kindred blend in by acting like mortals. Use a
                gun instead of claws. Walk instead of leaping across rooms.
                Reserve your powers for when you truly need them.
              </Box>
              <br />
              <Box fontSize="16px" className="vamp-haven" bold>
                First Steps
              </Box>
              Take a moment to look at your screen. See those icons on the left?
              That&apos;s your vampire HUD. Each icon gives you important
              information, so click through them and learn what they show.
              <br />
              <br />
              Your next priority should be finding another kindred. They can
              help you learn the ropes.
              <br />
              <Box mt={1} className="vamp-danger-box">
                <Box
                  fontSize="15px"
                  className="vamp-blood"
                  bold
                  textAlign="center"
                >
                  #1 RULE OF SURVIVAL
                </Box>
                <Box
                  fontSize="18px"
                  className="vamp-masquerade"
                  bold
                  textAlign="center"
                >
                  Keep vitae above 300.
                </Box>
                <Box fontSize="12px" textAlign="center">
                  A starving vampire is a dead vampire. Panic leads to mistakes.
                </Box>
                <Box fontSize="11px" className="vamp-muted" textAlign="center">
                  Feed often. Feed smart. Stay alive.
                </Box>
              </Box>
            </Box>
          )}
          {tab === GuideTab.Humanity && (
            <Box>
              <Box fontSize="18px" className="vamp-arcane" bold>
                Humanity
              </Box>
              <Box fontSize="13px" className="vamp-arcane">
                Are we human? Or are we dancer?
              </Box>
              <br />
              Most{' '}
              <Box inline className="vamp-kindred">
                Kindred
              </Box>{' '}
              were human before their Embrace. Clinging to{' '}
              <Box inline className="vamp-arcane">
                humanity
              </Box>{' '}
              is how they resist the{' '}
              <Box inline className="vamp-beast">
                Beast&apos;s
              </Box>{' '}
              feral nature.
              <br />
              <br />
              Your{' '}
              <Box inline className="vamp-arcane">
                humanity
              </Box>{' '}
              is how much you still pass for a mortal. At 7 or more, you gain
              the{' '}
              <Box inline className="vamp-masquerade">
                Blush of Life
              </Box>
              , which fools health analyzers and the{' '}
              <Box inline className="vamp-curator">
                Curator&apos;s
              </Box>{' '}
              <Box inline className="vamp-arcane">
                Archive of the Kindred
              </Box>
              . <b>However, you will not heal normally while it is active.</b>
              <Box mt={1} className="vamp-tip">
                <b>Tip:</b> Too many blood loss patients in medbay is just as
                suspicious as a bloodless corpse in the halls.
              </Box>
              <br />
              <Box fontSize="16px" className="vamp-blood" bold>
                Below 7
              </Box>
              <Box fontSize="13px" ml={1}>
                • You lose Blush of Life
                <br />• You look deathly pale to anyone close, unless every inch
                of you is covered
                <br />• Monster hunters, chaplains, and royalty may treat you as
                fair game
                <br />• At 2 or less you look deathly pale from across the room
                and burn in the chapel
              </Box>
              <br />
              <Box fontSize="16px" className="vamp-arcane" bold>
                What costs humanity
              </Box>
              <Box fontSize="13px" ml={1}>
                • Frenzy: 2
                <br />• Killing someone by feeding on them: 1
                <br />• Draining another vampire dry: a third of theirs
              </Box>
              <Box mt={1} className="vamp-gold-note">
                Click the humanity counter on your HUD for detailed information.
              </Box>
              <br />
              Why call it{' '}
              <Box inline className="vamp-arcane">
                Humanity
              </Box>{' '}
              when not all{' '}
              <Box inline className="vamp-kindred">
                Kindred
              </Box>{' '}
              were human? Simple: tradition. Centuries-old vampires are slow to
              change their ways.
            </Box>
          )}
          {tab === GuideTab.Leveling && (
            <Box>
              <Box fontSize="18px" className="vamp-beast" bold>
                Leveling
              </Box>
              <br />
              <Box fontSize="15px" className="vamp-blood-dark" bold>
                Growing in Power
              </Box>
              Drink enough blood from living, sentient prey to fill your vitae
              goal, then sleep in a coffin to claim your next Rank. Click the
              blood meter on your HUD to track your progress. Blood from other
              kindred, other vampires' vassals, and changelings still restores
              your vitae, but does not count toward your Rank. Your own vassals'
              blood counts only a little at a time.
              <br />
              <br />
              Each Rank deepens your curse:
              <Box fontSize="13px" ml={1}>
                • Harder-hitting fists
                <br />• Faster regeneration
                <br />• A larger vitae pool
                <br />• A discipline point to unlock or upgrade powers
              </Box>
              <br />
              You also gain a few Ranks passively as the shift wears on, plus a
              Rank the first time you turn each mortal into a vassal.
            </Box>
          )}
          {tab === GuideTab.Vitae && (
            <Box>
              <Box fontSize="18px" className="vamp-blood" bold>
                Vitae
              </Box>
              <br />
              <Box inline className="vamp-blood">
                Vitae
              </Box>{' '}
              is the blood that keeps your dead body moving. The{' '}
              <Box inline className="vamp-beast">
                Beast
              </Box>{' '}
              inside you never stops demanding it: let your reserves run dry and
              your healing stalls, your hands shake, and worse soon follows.
              <br />
              <br />
              Your Rank sets how much{' '}
              <Box inline className="vamp-blood">
                vitae
              </Box>{' '}
              you can hold at once.
              <br />
              <br />
              <Box bold>
                Sources of{' '}
                <Box inline className="vamp-blood">
                  vitae
                </Box>
                :
              </Box>
              <Box fontSize="13px">
                • Crew
                <br />• Monkeys
                <br />• Mice
                <br />• Blood bags
              </Box>
              <Box mt={1} className="vamp-tip">
                <b>Tip:</b> Feed from the crew regularly. Mice and monkeys will
                not keep you going for long.
              </Box>
              <br />
              <Box fontSize="16px" className="vamp-beast" bold>
                Frenzy
              </Box>
              If your{' '}
              <Box inline className="vamp-blood">
                vitae
              </Box>{' '}
              drops below 25 (75 for a Brujah), you lose control and fall into a{' '}
              <Box inline className="vamp-beast">
                Frenzy
              </Box>
              . The{' '}
              <Box inline className="vamp-beast">
                Beast
              </Box>{' '}
              takes the wheel: hunger burns your flesh from within, your grabs
              turn aggressive on contact, and only Feed and Trespass will answer
              you (a Brujah also keeps Brash and Predatory Lunge).
              <br />
              <br />
              You are terrifying in a{' '}
              <Box inline className="vamp-beast">
                Frenzy
              </Box>
              , and impossible to miss. The only way out is to drink until your{' '}
              <Box inline className="vamp-blood">
                vitae
              </Box>{' '}
              climbs high enough to quiet the{' '}
              <Box inline className="vamp-beast">
                Beast
              </Box>
              .
              <br />
              <br />
              <Box fontSize="16px" className="vamp-arcane" bold>
                Powers &amp; Vitae
              </Box>
              Every discipline power drinks from your{' '}
              <Box inline className="vamp-blood">
                vitae
              </Box>
              . Some charge upfront, others drain continuously while toggled on.
              Check the Powers tab for exact costs and cooldowns.
            </Box>
          )}
          {tab === GuideTab.Combat && (
            <Box>
              <Box fontSize="18px" className="vamp-arcane" bold>
                Combat
              </Box>
              <br />
              Undeath makes you hard to put down, but the wrong tools will end
              you fast.
              <br />
              <br />
              <Box fontSize="15px" className="vamp-haven" bold>
                Strengths
              </Box>
              <Box fontSize="13px">
                <b>Enhanced Senses:</b> Night vision and thermal vision let you
                track prey in pitch darkness.
                <br />
                <br />
                <b>Undead Physiology:</b> No need to breathe, sleep, or eat, and
                immune to disease. Fatal wounds drop you into{' '}
                <Box inline className="vamp-beast">
                  Torpor
                </Box>{' '}
                instead of killing you outright: as long as you have{' '}
                <Box inline className="vamp-blood">
                  vitae
                </Box>{' '}
                and no stake in your chest, you will rise again.
                <br />
                <br />
                <b>Resilience:</b> Immune to cold, radiation, and toxins.
                Critical injuries will not knock you flat.
                <br />
                <br />
                <b>Supernatural Strength:</b> Your bare fists hit harder with
                every Rank you earn.
              </Box>
              <br />
              <Box fontSize="15px" className="vamp-blood" bold>
                Weaknesses
              </Box>
              <Box fontSize="13px">
                <b>Stakes:</b> Lock out your powers while embedded, and bring
                instant Final Death if driven into you while unconscious, dead,
                or in{' '}
                <Box inline className="vamp-beast">
                  Torpor
                </Box>
                .
                <br />
                <br />
                <b>Fire and Lasers:</b> Tear through undead flesh. Even
                Fortitude barely blunts them.
                <br />
                <br />
                <b>Losing your humanity:</b> Below 7 you look deathly pale, and
                hunters, chaplains, and royalty may hunt you.
              </Box>
            </Box>
          )}
          {tab === GuideTab.Haven && (
            <Box>
              <Box fontSize="18px" className="vamp-haven" bold>
                Your Haven
              </Box>
              <br />A{' '}
              <Box inline className="vamp-haven">
                haven
              </Box>{' '}
              is a room you have claimed as your own, anchoring your coffin and
              vampiric structures. Useful if you plan to build; fatal if someone
              stumbles onto it.
              <br />
              <br />
              <Box bold>
                Do You Need a{' '}
                <Box inline className="vamp-haven">
                  Haven
                </Box>
                ?
              </Box>
              <Box fontSize="13px">
                Honestly? Probably not. You only need a{' '}
                <Box inline className="vamp-haven">
                  haven
                </Box>{' '}
                if you want to secure vampiric structures or use Vanishing Act.
              </Box>
              <br />
              <Box bold>
                Claiming a{' '}
                <Box inline className="vamp-haven">
                  Haven
                </Box>
              </Box>
              <Box fontSize="13px">
                Grab a coffin from the Chapel or craft one under Furniture. Haul
                it somewhere <i>truly hidden</i> and close yourself inside to
                claim the room. Once claimed, you can secure structures like the{' '}
                <Box inline className="vamp-kindred">
                  Ominous Rack
                </Box>{' '}
                or{' '}
                <Box inline className="vamp-blood-dark">
                  Blood Throne
                </Box>
                .
              </Box>
              <br />
              <Box mt={1} className="vamp-tip">
                <b>Warning:</b> Maintenance is the first place people look. If
                someone finds your haven, they find everything: your coffin,
                your structures, your vassals, and you.
              </Box>
            </Box>
          )}
          {tab === GuideTab.Structures && (
            <Box>
              <Box fontSize="18px" className="vamp-arcane" bold>
                Structures
              </Box>
              <Box fontSize="13px" className="vamp-arcane">
                Crafted from the Vampire crafting tab and secured in your haven.
              </Box>
              <br />
              <Box className="vamp-kindred" bold>
                Ominous Rack
              </Box>
              <Box fontSize="13px">
                Holds a victim still so you can share your blood with them.
                Strap in one of your own{' '}
                <Box inline className="vamp-kindred">
                  vassals
                </Box>{' '}
                and click the rack to teach them a lesser version of a
                discipline you know at level 2 or higher. A vassal can hold one
                taught power at a time, so a new lesson replaces the old one.
                You can also name one vassal your favorite here. Each costs{' '}
                <Box inline className="vamp-blood">
                  150 blood
                </Box>
                .
                <br />
                <br />
                <b>Usage:</b> Secure the rack in your{' '}
                <Box inline className="vamp-haven">
                  haven
                </Box>{' '}
                → drag someone onto the rack → click the rack.
              </Box>
              <br />
              <Box className="vamp-ember" bold>
                Candelabrum
              </Box>
              <Box fontSize="13px">
                A cold-burning candelabrum whose pale{' '}
                <Box inline className="vamp-beast">
                  flame
                </Box>{' '}
                plagues mortals in sight with hallucinations and dread. Kindred,
                vassals, and hunters are unaffected.
              </Box>
              <br />
              <Box className="vamp-blood-dark" bold>
                Blood Throne
              </Box>
              <Box fontSize="13px">
                Speak aloud while seated on a Blood Throne to broadcast your
                words telepathically to all{' '}
                <Box inline className="vamp-kindred">
                  Kindred
                </Box>{' '}
                on the station and to your own vassals. Other vampires need
                their own throne to answer back.
              </Box>
            </Box>
          )}
          {tab === GuideTab.Vassals && (
            <Box>
              <Box fontSize="18px" className="vamp-kindred" bold>
                Vassals
              </Box>
              <br />
              <Box inline className="vamp-kindred">
                Vassals
              </Box>{' '}
              are mortals hooked on your vitae and bound to your will. They act
              as your eyes, ears, and hands in the light while you stay out of
              sight.
              <br />
              <br />
              <Box bold>Creating Vassals</Box>
              <Box fontSize="13px">
                Use{' '}
                <Box inline className="vamp-blood">
                  Share Blood
                </Box>{' '}
                on someone next to you who is held: aggressively grabbed by you,
                restrained, buckled, or unconscious. Each drink takes 5 seconds
                and costs 30 blood, continuing as long as they stay held.
                <Box ml={1}>
                  • One drink: they crave more. Nothing else happens yet.
                  <br />• Two drinks: they can no longer bring themselves to
                  attack you, though they can still run, talk, and call for
                  help.
                  <br />• Three drinks: they become your vassal, and you earn a
                  Rank.
                </Box>
                An unfinished bond fades after 15 minutes.
              </Box>
              <br />
              <Box bold>Their Blood</Box>
              <Box fontSize="13px">
                Your vassals&apos; powers run on your{' '}
                <Box inline className="vamp-blood">
                  blood
                </Box>
                , which drains out of them over about 25 minutes. Use Share
                Blood on your own vassal to refill it in one drink; they
                don&apos;t need to be held for that.
              </Box>
              <br />
              <Box bold>Limitations</Box>
              <Box fontSize="13px">
                Crew protected by{' '}
                <Box inline className="vamp-arcane">
                  mindshields
                </Box>{' '}
                cannot be bonded at all, and implanting one snaps a
                half-finished bond. Targets with other strong loyalties get a
                choice on the third drink. Servants of{' '}
                <Box inline className="vamp-kindred">
                  eldritch powers
                </Box>{' '}
                can never be turned.
                <br />
                <br />
                Once someone is your vassal, only a{' '}
                <Box inline className="vamp-arcane">
                  mindshield
                </Box>{' '}
                implant can break the bond.
              </Box>
              <br />
              <Box bold>Thralls</Box>
              <Box fontSize="13px">
                Share Blood also works on another vampire, binding them as your{' '}
                <Box inline className="vamp-kindred">
                  thrall
                </Box>
                . One in torpor or with a stake in their chest has to be held,
                and gets no choice. Any other vampire has to agree, and does not
                need to be held. Tremere need only two drinks. You can only have
                one thrall, a thrall cannot take thralls of its own, and binding
                one costs you humanity.
                <br />
                <br />A thrall keeps its clan and powers, but cannot hurt you or
                use a power on you. After ten minutes out of your sight it can
                fight the bond for a minute. Your Final Death frees it.
                Mindshields do nothing. You cannot diablerize your own thrall.
                Other vampires still can.
              </Box>
            </Box>
          )}
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const PowerSection = () => {
  const { data } = useBackend<VampireInformation>();
  const { powers } = data;
  if (!powers) {
    return <Section minHeight="220px" />;
  }

  const [tab, setTab] = useState(0);
  return (
    <Section title="Powers">
      <Stack>
        <Stack.Item>
          <Tabs vertical>
            {powers.map((power, index) => (
              <Tabs.Tab
                key={index}
                selected={tab === index}
                onClick={() => setTab(index)}
              >
                <Stack align="center">
                  <Stack.Item>
                    <DmIcon
                      inline
                      icon={power.icon}
                      icon_state={power.icon_state}
                      fallback={
                        <Icon mr={1} name="spinner" spin fontSize="30px" />
                      }
                      width="32px"
                      style={{
                        imageRendering: 'pixelated',
                      }}
                    />
                  </Stack.Item>
                  <Stack.Item>{power.name}</Stack.Item>
                </Stack>
              </Tabs.Tab>
            ))}
          </Tabs>
        </Stack.Item>
        <Stack.Divider />
        <Stack.Item grow>
          {powers.map(
            (power, index) =>
              tab === index && (
                <Box key={index}>
                  <Box inline bold className="vamp-blood">
                    {power.cost !== '0' && <>BLOOD COST: {power.cost}</>}
                    {power.cost !== '0' && power.constant_cost !== '0' && (
                      <br />
                    )}
                    {power.constant_cost !== '0' && (
                      <>BLOOD DRAIN: {power.constant_cost}</>
                    )}
                    {(power.cost !== '0' || power.constant_cost !== '0') &&
                      power.cooldown !== '0' && (
                        <>
                          <br />
                          <br />
                        </>
                      )}
                    {power.cooldown !== '0' && (
                      <>
                        COOLDOWN: {power.cooldown} seconds
                        <br />
                        <br />
                      </>
                    )}
                  </Box>
                  <Box
                    style={{ whiteSpace: 'pre-wrap' }}
                    dangerouslySetInnerHTML={{
                      __html: sanitizeText(
                        power.explanation.replace(/\n/g, '\n\n'),
                      ),
                    }}
                  />
                </Box>
              ),
          )}
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const ClanSection = () => {
  const { data } = useBackend<VampireInformation>();
  const { clan, in_clan } = data;

  if (!in_clan) {
    return (
      <Section title="Clan">
        <Stack vertical>
          <Stack.Item fontSize="20px">
            <Box inline className="vamp-blood">
              You are not in a clan!
            </Box>
          </Stack.Item>
          <Stack.Item>
            Use your Select Clan ability to claim your lineage.
          </Stack.Item>
        </Stack>
      </Section>
    );
  }

  return (
    <Section title="Clan">
      {clan.map((ClanInfo, index) => (
        <Stack key={index}>
          <Stack.Item>
            <DmIcon
              icon={ClanInfo.icon}
              icon_state={ClanInfo.icon_state}
              fallback={<Icon mr={1} name="spinner" spin fontSize="30px" />}
              width="128px"
              style={{
                imageRendering: 'pixelated',
              }}
            />
          </Stack.Item>
          <Stack.Item grow>
            <Stack.Item textAlign="center">
              <Box inline fontSize="20px" className="vamp-blood">
                You are part of the <b>{ClanInfo.name}!</b>
              </Box>
            </Stack.Item>
            <Box fontSize="16px" style={{ whiteSpace: 'pre-wrap' }}>
              {ClanInfo.description}
            </Box>
          </Stack.Item>
        </Stack>
      ))}
    </Section>
  );
};
