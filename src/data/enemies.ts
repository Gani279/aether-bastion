import type { EnemyArchetype } from '../types/entities';

export interface EnemyDefinition {
  readonly archetype: EnemyArchetype;
  readonly name: string;
  readonly description: string;
  readonly health: number;
  readonly shield: number;
  readonly speed: number;
  readonly damage: number;
  readonly reward: number;
  readonly size: number;
  readonly resistance: number;
  readonly flying: boolean;
  readonly ability: string;
}

export const ENEMY_DEFINITIONS = {
  swarmer: {
    archetype: 'swarmer',
    name: 'Swarmer',
    description: 'A fast, lightly armoured unit that attacks in large groups.',
    health: 45,
    shield: 0,
    speed: 68,
    damage: 5,
    reward: 7,
    size: 9,
    resistance: 0,
    flying: false,
    ability: 'Overwhelm through numbers.'
  },
  brute: {
    archetype: 'brute',
    name: 'Shielded Brute',
    description: 'A durable frontline unit protected by an energy shield.',
    health: 260,
    shield: 110,
    speed: 25,
    damage: 22,
    reward: 24,
    size: 17,
    resistance: 0.15,
    flying: false,
    ability: 'Regenerating shield.'
  },
  stalker: {
    archetype: 'stalker',
    name: 'Phase Stalker',
    description: 'A mobile unit that periodically phases through incoming attacks.',
    health: 115,
    shield: 20,
    speed: 54,
    damage: 13,
    reward: 18,
    size: 12,
    resistance: 0.1,
    flying: false,
    ability: 'Temporary damage avoidance.'
  },
  disruptor: {
    archetype: 'disruptor',
    name: 'EMP Disruptor',
    description: 'Disables nearby powered structures with electromagnetic pulses.',
    health: 170,
    shield: 35,
    speed: 32,
    damage: 10,
    reward: 25,
    size: 14,
    resistance: 0.1,
    flying: false,
    ability: 'Temporarily disrupts nearby power.'
  },
  crawler: {
    archetype: 'crawler',
    name: 'Siege Crawler',
    description: 'A heavily armoured siege platform built to damage the core.',
    health: 620,
    shield: 80,
    speed: 15,
    damage: 55,
    reward: 48,
    size: 22,
    resistance: 0.3,
    flying: false,
    ability: 'High structure and core damage.'
  },
  healer: {
    archetype: 'healer',
    name: 'Healer Drone',
    description: 'A support unit that restores the health of nearby enemies.',
    health: 135,
    shield: 45,
    speed: 35,
    damage: 4,
    reward: 27,
    size: 13,
    resistance: 0.05,
    flying: true,
    ability: 'Repairs nearby enemy units.'
  },
  interceptor: {
    archetype: 'interceptor',
    name: 'Flying Interceptor',
    description: 'A fast airborne attacker that ignores ground obstacles.',
    health: 100,
    shield: 15,
    speed: 78,
    damage: 12,
    reward: 19,
    size: 11,
    resistance: 0,
    flying: true,
    ability: 'Flies over blocked terrain.'
  },
  boss: {
    archetype: 'boss',
    name: 'Sector Boss',
    description: 'A massive command unit with high durability and devastating attacks.',
    health: 4200,
    shield: 900,
    speed: 12,
    damage: 130,
    reward: 350,
    size: 34,
    resistance: 0.25,
    flying: false,
    ability: 'Heavy armour, shield phases and area attacks.'
  }
} satisfies Record<EnemyArchetype, EnemyDefinition>;

export function getEnemyDefinition(archetype: EnemyArchetype): EnemyDefinition {
  return ENEMY_DEFINITIONS[archetype];
}

export function getEnemyScaledStats(
  archetype: EnemyArchetype,
  wave: number
): Pick<EnemyDefinition, 'health' | 'shield' | 'damage' | 'reward'> {
  const base = getEnemyDefinition(archetype);
  const scaling = Math.max(0, wave - 1);

  return {
    health: Math.round(base.health * (1 + scaling * 0.105)),
    shield: Math.round(base.shield * (1 + scaling * 0.08)),
    damage: Math.round(base.damage * (1 + scaling * 0.055)),
    reward: Math.round(base.reward * (1 + scaling * 0.025))
  };
}
