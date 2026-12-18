import { useBackend } from '../backend';
import { Collapsible, Section, Table } from '../components';
import { Window } from '../layouts';

type Data = {
  clans: ClanInfo[];
};

type ClanInfo = {
  name: string;
  desc: string;
};

export const KindredBook = (props) => {
  const { data } = useBackend<Data>();
  const { clans } = data;
  return (
    <Window width={410} height={460} theme="spookyconsole">
      <Window.Content scrollable>
        <Section title="Vampire Clans">
          <Table mb={2}>
            <Table.Row>
              Compiled by generations of Curators, these notes hold everything
              our order knows about the undead hunting the station.
            </Table.Row>
            <Table.Row>Which clan do you wish to consult?</Table.Row>
          </Table>
          <Table>
            <Table.Row>
              {clans.map((clan) => (
                <Collapsible key={clan.name} title={clan.name}>
                  <Table.Cell color="label" style={{ whiteSpace: 'pre-wrap' }}>
                    {clan.desc}
                  </Table.Cell>
                </Collapsible>
              ))}
            </Table.Row>
          </Table>
        </Section>
      </Window.Content>
    </Window>
  );
};
