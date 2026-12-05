import { multiline } from 'common/string';
import { type Antagonist, Category } from '../base';

const VampiricAccident: Antagonist = {
  key: 'vampiricaccident',
  name: 'Vampiric Accident',
  description: [
    multiline`
      Mid-shift, the vampiric curse claims you and wakes an unquenchable thirst.
      Hide your undead nature from the crew, feed to grow stronger, and claim your own domain.
    `,
  ],
  category: Category.Midround,
};

export default VampiricAccident;
