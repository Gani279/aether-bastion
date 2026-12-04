import type { TowerArchetype } from '../types/entities';

export interface TowerDefinition {
  readonly archetype: TowerArchetype;
  readonly name: string;
  readonly description: string;
  readonly cost: number;
  readonly health: number;
  readonly range: number;
  readonly damage: number;
  readonly fireRate: number;
  readonly projectileSpeed: number;
  readonly powerDraw: number;
  readonly upgradeCosts: readonly [number, number, number];
  readonly targeting: 'first' | 'strongest' | 'nearest';
  readonly special: string;
}

export const TOWER_DEFINITIONS = {
  kinetic: {
    archetype: 'kinetic',
    name: 'Kinetic Turret',
    description: 'Reliable rapid-fire ballistic defence against standard ground units.',
    cost: 90,
    health: 180,
    range: 155,
    damage: 18,
    fireRate: 1.2,
    projectileSpeed: 390,
    powerDraw: 1,
    upgradeCosts: [70, 110, 170],
    targeting: 'first',
    special: 'Fast projectiles with consistent single-target damage.'
  },
  cryo: {
    archetype: 'cryo',
    name: 'Cryo Projector',
    description: 'Slows enemy movement, giving other towers more time to attack.',
    cost: 125,
    health: 160,
    range: 135,
    damage: 9,
    fireRate: 0.8,
    projectileSpeed: 300,
    powerDraw: 2,
    upgradeCosts: [85, 130, 190],
    targeting: 'first',
    special: 'Applies a movement slow on hit.'
  },
  tesla: {
    archetype: 'tesla',
    name: 'Tesla Arc',
    description: 'Electrical arcs jump between nearby enemies.',
    cost: 160,
    health: 190,
    range: 125,
    damage: 24,
    fireRate: 0.65,
    projectileSpeed: 0,
    powerDraw: 3,
    upgradeCosts: [100, 160, 230],
    targeting: 'strongest',
    special: 'Chain damage can hit multiple nearby targets.'
  },
  railgun: {
    archetype: 'railgun',
    name: 'Railgun Battery',
    description: 'Long-range precision weapon that punches through heavy armour.',
    cost: 220,
    health: 220,
    range: 250,
    damage: 105,
    fireRate: 0.22,
    projectileSpeed: 720,
    powerDraw: 4,
    upgradeCosts: [140, 210, 300],
    targeting: 'strongest',
    special: 'High single-target damage and armour penetration.'
  },
  mortar: {
    archetype: 'mortar',
    name: 'Siege Mortar',
    description: 'Launches explosive shells into groups of enemies.',
    cost: 190,
    health: 210,
    range: 220,
    damage: 55,
    fireRate: 0.35,
    projectileSpeed: 250,
    powerDraw: 3,
    upgradeCosts: [125, 190, 275],
    targeting: 'nearest',
    special: 'Area damage with a blast radius.'
  },
  shield: {
    archetype: 'shield',
    name: 'Shield Generator',
    description: 'Creates a protective field for nearby friendly structures.',
    cost: 175,
    health: 260,
    range: 115,
    damage: 0,
    fireRate: 0,
    projectileSpeed: 0,
    powerDraw: 4,
    upgradeCosts: [115, 175, 250],
    targeting: 'nearest',
    special: 'Provides a regenerating defensive shield to nearby allies.'
  }
} satisfies Record<TowerArchetype, TowerDefinition>;

export function getTowerDefinition(archetype: TowerArchetype): TowerDefinition {
  return TOWER_DEFINITIONS[archetype];
}

export function getTowerUpgradeCost(
  archetype: TowerArchetype,
  currentLevel: number
): number {
  const definition = getTowerDefinition(archetype);
  const index = Math.max(0, Math.min(currentLevel - 1, definition.upgradeCosts.length - 1));
  return definition.upgradeCosts[index] ?? definition.upgradeCosts[0];
}

export function getTowerStatMultiplier(level: number): number {
  return 1 + Math.max(0, level - 1) * 0.28;
}
