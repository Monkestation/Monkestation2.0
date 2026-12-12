import { useEffect } from 'react';

import { useBackend } from '../../backend';
import { CharacterPreview } from '../common/CharacterPreview';

export function PreferencesPreview(props: { height: string; id: string }) {
  const { act } = useBackend();

  // runs after ByondUi has made the map control, so the server can resend the view into it
  useEffect(() => {
    act('refresh_preview');
  }, []);

  return <CharacterPreview {...props} />;
}
