import { multiline } from 'common/string';
import { type Antagonist, Category } from '../base';

export const SPECIAL_OPERATIVE_MECHANICAL_DESCRIPTION = multiline`
  Kidnap three heads of staff and bring them back to your ship.
  Use the in-terror-gator on your ship to extract GoldenEye Keycards.
  Activate the GoldenEye Defense Network with the keycards.
`;

const SpecialOperative: Antagonist = {
  key: 'specialoperative',
  name: 'Special Operative',
  description: [
    multiline`
      Congratulations, agent. You have been chosen to join the Syndicate
      Special Operative strike team. Your mission, whether or not you choose
      to accept it, is to kidnap three heads of staff from Nanotrasen's most advanced research facility!
      That's right, you're going to Space Station 13. Sneaky beaky like!
    `,
    SPECIAL_OPERATIVE_MECHANICAL_DESCRIPTION,
  ],
  category: Category.Roundstart,
};

export default SpecialOperative;
