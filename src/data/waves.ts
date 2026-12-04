import type { EnemyArchetype } from '../types/entities';

export interface EnemyGroup {
  readonly archetype: EnemyArchetype;
  readonly count: number;
  readonly spawnInterval: number;
  readonly portalIndex?: number;
}

export interface WaveDefinition {
  readonly wave: number;
  readonly groups: readonly EnemyGroup[];
  readonly preparationTime: number;
  readonly completionReward: number;
  readonly bossWave: boolean;
  readonly title: string;
}

type WaveBlueprint = {
  readonly title: string;
  readonly groups: readonly EnemyGroup[];
};

const BLUEPRINTS: readonly WaveBlueprint[] = [
  { title: 'First Contact', groups: [{ archetype: 'swarmer', count: 8, spawnInterval: 1.1 }] },
  { title: 'Scouting Party', groups: [{ archetype: 'swarmer', count: 12, spawnInterval: 0.95 }] },
  { title: 'Armoured Arrival', groups: [{ archetype: 'swarmer', count: 10, spawnInterval: 0.9 }, { archetype: 'brute', count: 2, spawnInterval: 3 }] },
  { title: 'Phantom Signals', groups: [{ archetype: 'swarmer', count: 12, spawnInterval: 0.85 }, { archetype: 'stalker', count: 3, spawnInterval: 2.5 }] },
  { title: 'Heavy Footsteps', groups: [{ archetype: 'brute', count: 4, spawnInterval: 2.8 }, { archetype: 'swarmer', count: 12, spawnInterval: 0.8 }] },
  { title: 'Air Superiority', groups: [{ archetype: 'interceptor', count: 7, spawnInterval: 1.5 }, { archetype: 'swarmer', count: 12, spawnInterval: 0.8 }] },
  { title: 'Signal Blackout', groups: [{ archetype: 'disruptor', count: 3, spawnInterval: 3.5 }, { archetype: 'brute', count: 4, spawnInterval: 2.5 }] },
  { title: 'Repair Swarm', groups: [{ archetype: 'healer', count: 3, spawnInterval: 3 }, { archetype: 'stalker', count: 7, spawnInterval: 1.8 }, { archetype: 'swarmer', count: 14, spawnInterval: 0.75 }] },
  { title: 'Siege Formation', groups: [{ archetype: 'crawler', count: 2, spawnInterval: 5 }, { archetype: 'brute', count: 5, spawnInterval: 2.3 }] },
  { title: 'The First Commander', groups: [{ archetype: 'boss', count: 1, spawnInterval: 1 }, { archetype: 'swarmer', count: 16, spawnInterval: 0.7 }] },
  { title: 'Reinforced Assault', groups: [{ archetype: 'brute', count: 7, spawnInterval: 2 }, { archetype: 'stalker', count: 8, spawnInterval: 1.6 }] },
  { title: 'EMP Storm', groups: [{ archetype: 'disruptor', count: 5, spawnInterval: 2.7 }, { archetype: 'interceptor', count: 10, spawnInterval: 1.2 }] },
  { title: 'Steel Convoy', groups: [{ archetype: 'crawler', count: 3, spawnInterval: 4 }, { archetype: 'swarmer', count: 20, spawnInterval: 0.65 }] },
  { title: 'Airborne Siege', groups: [{ archetype: 'interceptor', count: 16, spawnInterval: 0.9 }, { archetype: 'healer', count: 4, spawnInterval: 2.5 }] },
  { title: 'Unstable Phases', groups: [{ archetype: 'stalker', count: 15, spawnInterval: 1.1 }, { archetype: 'brute', count: 7, spawnInterval: 1.9 }] },
  { title: 'Fortress Breakers', groups: [{ archetype: 'crawler', count: 5, spawnInterval: 3.5 }, { archetype: 'disruptor', count: 4, spawnInterval: 2.8 }] },
  { title: 'The Healing Line', groups: [{ archetype: 'healer', count: 7, spawnInterval: 1.8 }, { archetype: 'brute', count: 9, spawnInterval: 1.7 }, { archetype: 'swarmer', count: 18, spawnInterval: 0.6 }] },
  { title: 'Three Fronts', groups: [{ archetype: 'interceptor', count: 14, spawnInterval: 0.85 }, { archetype: 'stalker', count: 12, spawnInterval: 1 }, { archetype: 'disruptor', count: 5, spawnInterval: 2.5 }] },
  { title: 'Colossus March', groups: [{ archetype: 'crawler', count: 7, spawnInterval: 3 }, { archetype: 'brute', count: 10, spawnInterval: 1.5 }] },
  { title: 'The Second Commander', groups: [{ archetype: 'boss', count: 2, spawnInterval: 8 }, { archetype: 'healer', count: 5, spawnInterval: 2 }, { archetype: 'swarmer', count: 24, spawnInterval: 0.55 }] },
  { title: 'Overwhelming Numbers', groups: [{ archetype: 'swarmer', count: 35, spawnInterval: 0.4 }, { archetype: 'stalker', count: 12, spawnInterval: 0.9 }] },
  { title: 'EMP Network', groups: [{ archetype: 'disruptor', count: 9, spawnInterval: 1.8 }, { archetype: 'crawler', count: 5, spawnInterval: 2.8 }] },
  { title: 'Skyfall', groups: [{ archetype: 'interceptor', count: 24, spawnInterval: 0.6 }, { archetype: 'healer', count: 7, spawnInterval: 1.5 }] },
  { title: 'Armoured Phantoms', groups: [{ archetype: 'brute', count: 14, spawnInterval: 1.2 }, { archetype: 'stalker', count: 18, spawnInterval: 0.7 }] },
  { title: 'Siege Protocol', groups: [{ archetype: 'crawler', count: 10, spawnInterval: 2.2 }, { archetype: 'disruptor', count: 8, spawnInterval: 1.8 }] },
  { title: 'Endless Repair', groups: [{ archetype: 'healer', count: 10, spawnInterval: 1.3 }, { archetype: 'brute', count: 16, spawnInterval: 1.1 }, { archetype: 'interceptor', count: 16, spawnInterval: 0.6 }] },
  { title: 'Four-Way Assault', groups: [{ archetype: 'stalker', count: 20, spawnInterval: 0.55 }, { archetype: 'disruptor', count: 9, spawnInterval: 1.5 }, { archetype: 'crawler', count: 8, spawnInterval: 2 }] },
  { title: 'Titan Convoy', groups: [{ archetype: 'crawler', count: 14, spawnInterval: 1.8 }, { archetype: 'healer', count: 8, spawnInterval: 1.5 }, { archetype: 'brute', count: 12, spawnInterval: 1 }] },
  { title: 'Final Approach', groups: [{ archetype: 'interceptor', count: 28, spawnInterval: 0.45 }, { archetype: 'stalker', count: 22, spawnInterval: 0.5 }, { archetype: 'disruptor', count: 10, spawnInterval: 1.2 }] },
  { title: 'The Sector Overlord', groups: [{ archetype: 'boss', count: 3, spawnInterval: 7 }, { archetype: 'crawler', count: 12, spawnInterval: 1.7 }, { archetype: 'healer', count: 10, spawnInterval: 1.2 }, { archetype: 'swarmer', count: 40, spawnInterval: 0.35 }] }
];

export const MAX_WAVES = BLUEPRINTS.length;

export const WAVE_DEFINITIONS: readonly WaveDefinition[] = BLUEPRINTS.map(
  (blueprint, index) => {
    const wave = index + 1;
    return {
      wave,
      groups: blueprint.groups,
      preparationTime: wave <= 3 ? 18 : 12,
      completionReward: 35 + wave * 12,
      bossWave: wave % 10 === 0,
      title: blueprint.title
    };
  }
);

export function getWaveDefinition(wave: number): WaveDefinition | undefined {
  if (!Number.isInteger(wave) || wave < 1) return undefined;
  return WAVE_DEFINITIONS[wave - 1];
}

export function getTotalEnemiesInWave(wave: number): number {
  const definition = getWaveDefinition(wave);
  return definition?.groups.reduce((total, group) => total + group.count, 0) ?? 0;
}
