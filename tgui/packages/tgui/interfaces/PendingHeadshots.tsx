import { useBackend } from '../backend';
import { Box, Button, Section, Table } from '../components';
import { Window } from '../layouts';

type PendingHeadshotsData = {
  headshots: PendingHeadshot[];
};

type PendingHeadshot = {
  url: string;
  ckey: string;
  slot: number;
};

export const PendingHeadshots = () => {
  const { act, data } = useBackend<PendingHeadshotsData>();
  const { headshots = [] } = data;

  return (
    <Window title="Pending Headshots" width={760} height={480}>
      <Window.Content scrollable>
        <Section title={`Awaiting Approval (${headshots.length})`}>
          {headshots.length ? (
            <Table>
              <Table.Row header>
                <Table.Cell>Player</Table.Cell>
                <Table.Cell>Character Slot</Table.Cell>
                <Table.Cell>Image URL</Table.Cell>
                <Table.Cell collapsing />
                <Table.Cell collapsing />
              </Table.Row>
              {headshots.map((headshot) => (
                <Table.Row key={headshot.url}>
                  <Table.Cell>{headshot.ckey}</Table.Cell>
                  <Table.Cell>{headshot.slot}</Table.Cell>
                  <Table.Cell>
                    <Box style={{ wordBreak: 'break-all' }}>
                      {headshot.url}
                    </Box>
                  </Table.Cell>
                  <Table.Cell collapsing>
                    <a href={headshot.url} target="_blank" rel="noreferrer">
                      <Button icon="external-link-alt">View Image</Button>
                    </a>
                  </Table.Cell>
                  <Table.Cell collapsing>
                    <Button
                      color="good"
                      icon="check"
                      onClick={() => act('approve', { url: headshot.url })}
                    >
                      Approve
                    </Button>
                  </Table.Cell>
                </Table.Row>
              ))}
            </Table>
          ) : (
            <Box color="label">No headshots are waiting for approval</Box>
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
