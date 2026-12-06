import type { BooleanLike } from 'common/react';
import type { Gender } from './preferences/gender';

export enum Food {
  Alcohol = 'ALCOHOL',
  Breakfast = 'BREAKFAST',
  Bugs = 'BUGS',
  Cloth = 'CLOTH',
  Dairy = 'DAIRY',
  Fried = 'FRIED',
  Fruit = 'FRUIT',
  Gore = 'GORE',
  Grain = 'GRAIN',
  Gross = 'GROSS',
  Junkfood = 'JUNKFOOD',
  Meat = 'MEAT',
  Nuts = 'NUTS',
  Oranges = 'ORANGES',
  Pineapple = 'PINEAPPLE',
  Raw = 'RAW',
  Seafood = 'SEAFOOD',
  Sugar = 'SUGAR',
  Toxic = 'TOXIC',
  Vegetables = 'VEGETABLES',
}

export enum JobPriority {
  Low = 1,
  Medium = 2,
  High = 3,
}

export type Name = {
  can_randomize: BooleanLike;
  explanation: string;
  group: string;
};

export type Species = {
  name: string;
  desc: string;
  lore: string[];
  icon: string;

  use_skintones: BooleanLike;
  sexes: BooleanLike;

  enabled_features: string[];

  perks: {
    positive: Perk[];
    negative: Perk[];
    neutral: Perk[];
  };

  diet?: {
    liked_food: Food[];
    disliked_food: Food[];
    toxic_food: Food[];
  };
};

export type Perk = {
  ui_icon: string;
  name: string;
  description: string;
};

export type Department = {
  head?: string;
};

export type Job = {
  description: string;
  department: string;
  alt_titles?: string[];
};

export type Quirk = {
  description: string;
  icon: string;
  name: string;
  value: number;
  customizable: boolean;
  customization_options?: string[];
};

export type QuirkInfo = {
  max_positive_quirks: number;
  quirk_info: Record<string, Quirk>;
  quirk_blacklist: string[][];
};

export type Personality = {
  name: string;
  description: string;
  pos_gameplay_description: string | null;
  neg_gameplay_description: string | null;
  neut_gameplay_description: string | null;
  path: string;
  groups: string[] | null;
};

export type LoadoutInfo = {
  user_is_donator: BooleanLike;
  selected_loadout: string[];
  selected_unusuals: string[];
};

export enum RandomSetting {
  AntagOnly = 1,
  Disabled = 2,
  Enabled = 3,
}

export enum JoblessRole {
  BeOverflow = 1,
  BeRandomJob = 2,
  ReturnToLobby = 3,
}

export enum CharacterMode {
  Simple = 1,
  Filters = 2,
  PerCharacterPriorities = 3,
}

export enum PreferencesSelectedPage {
  Character = -1,
  Settings = 0,
  Keybindings = 1,
  Volume = 2,
  Antag = 3,
  Jobs = 4,
}

// FIX ME
// Future ref: you do NOT need to pass around the global `act` like this
export const createSetPreference =
  (
    act: (event: string, data: Record<string, unknown>) => void,
    preference: string,
  ) =>
  (value: unknown) => {
    act('set_preference', {
      preference,
      value,
    });
  };

export enum PreferencesCurrentWindow {
  Character = 0,
  Game = 1,
}

export type Channel = {
  num: number;
  name: string;
  desc: string;
  volume: number;
};

export type PreferencesMenuData = {
  character_preview_view: string;
  character_profiles: (string | null)[];

  character_preferences: {
    clothing: Record<string, string>;
    features: Record<string, string>;
    game_preferences: Record<string, unknown>;
    non_contextual: {
      random_body: RandomSetting;
      [otherKey: string]: unknown;
    };
    secondary_features: Record<string, unknown>;
    supplemental_features: Record<string, unknown>;
    manually_rendered_features: Record<string, string>;

    names: Record<string, string>;

    misc: {
      gender: Gender;
      joblessrole: JoblessRole;
      species: string;
      character_role_select_mode: CharacterMode;
    };

    randomization: Record<string, RandomSetting>;
  };

  content_unlocked: BooleanLike;

  job_bans?: string[];
  job_days_left?: Record<string, number>;
  job_alt_titles: Record<string, string>;
  job_required_experience?: Record<
    string,
    {
      experience_type: string;
      required_playtime: number;
    }
  >;
  job_preferences_overall: Record<string, JobPriority>;
  job_preferences_character: Record<string, JobPriority>;
  enabled_characters: number[];
  default_character: number;

  keybindings: Record<string, string[]>;
  overflow_role: string;
  selected_quirks: string[];
  default_quirk_balance: number;
  species_disallowed_quirks: string[];
  selected_personalities: string[] | null;
  max_personalities: number;
  mood_enabled: BooleanLike;

  antag_bans?: string[];
  antag_days_left?: Record<string, number>;
  selected_antags: string[];

  active_slot: number;
  show_job_clothes: BooleanLike;
  name_to_use: string;

  user_is_donator: BooleanLike;
  selected_loadout: string[];
  selected_unusuals: string[];
  total_coins: number;
  extra_tabs: LoadoutData[];
  window: PreferencesCurrentWindow;
  starting_page: PreferencesSelectedPage;
  owned_items: string[];
  available_items: string[];

  channels: Channel[];
  limb_markings: Partial<Record<string, LimbMarking[]>>;
};

export type LimbMarking = {
  name: string;
  color: string;
  glow: BooleanLike;
};

export type LimbMarkingsInfo = {
  markings_by_zone: Record<string, string[]>;
  icons: Record<string, string>;
  presets: string[];
  max_per_zone: number;
};

export type LoadoutData = {
  name: string;
  title: string;
  contents: LoadoutItem[];
};

type LoadoutItem = {
  name: string;
  icon: string;
  icon_state?: string;
  desc: string;
  cost: number;
  item_path: string;
  path: string;
  unusual_placement: string; // why?
  is_greyscale: boolean;
  is_renamable: boolean;
  is_job_restricted: boolean;
  is_donator_only: boolean;
  is_ckey_whitelisted: boolean;
  tooltip_text: string;
  unusual_spawning_requirements: boolean;
};
export type ServerData = {
  jobs: {
    departments: Record<string, Department>;
    jobs: Record<string, Job>;
  };
  names: {
    types: Record<string, Name>;
  };
  quirks: QuirkInfo;
  personality: {
    personalities: Personality[];
    personality_incompatibilities: Record<string, string[]>;
  };
  loadout: LoadoutInfo;
  limb_markings: LimbMarkingsInfo;
  random: {
    randomizable: string[];
  };
  species: Record<string, Species>;
  [otheyKey: string]: unknown;
};
