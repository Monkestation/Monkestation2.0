import { multiline } from 'common/string';
import { type Antagonist, Category } from '../base';

const VampireBreakout: Antagonist = {
  key: 'vampirebreakout',
  name: 'Vampire (Latejoin)',
  description: [
    multiline`
      Arrive aboard the station already Embraced and hungry for vitae.
      Claim a clan, build a network of vassals, and rule the shift from the dark.
    `,
  ],
  category: Category.Latejoin,
};

export default VampireBreakout;
