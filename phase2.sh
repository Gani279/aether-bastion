
#!/usr/bin/env bash
set -euo pipefail

mkdir -p src/data

# ---------------------------------------------
# 1. TOWER DEFINITIONS
# ---------------------------------------------
cat > src/data/towers.ts <<'EOF'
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
EOF

# ---------------------------------------------
# 2. ENEMY DEFINITIONS
# ---------------------------------------------
cat > src/data/enemies.ts <<'EOF'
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
EOF

# ---------------------------------------------
# 3. WAVE DEFINITIONS
# ---------------------------------------------
cat > src/data/waves.ts <<'EOF'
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
EOF

# ---------------------------------------------
# 4. RESEARCH TREE
# ---------------------------------------------
cat > src/data/research.ts <<'EOF'
export type ResearchBranch =
  | 'weapons'
  | 'defence'
  | 'power'
  | 'economy'
  | 'technology';

export type ResearchEffect =
  | 'tower_damage'
  | 'tower_range'
  | 'tower_fire_rate'
  | 'core_health'
  | 'shield_strength'
  | 'power_capacity'
  | 'power_efficiency'
  | 'resource_income'
  | 'starting_resources'
  | 'research_discount'
  | 'projectile_speed'
  | 'repair_rate';

export interface ResearchDefinition {
  readonly id: string;
  readonly name: string;
  readonly description: string;
  readonly branch: ResearchBranch;
  readonly cost: number;
  readonly tier: number;
  readonly prerequisites: readonly string[];
  readonly effect: ResearchEffect;
  readonly bonus: number;
}

export const RESEARCH_DEFINITIONS: readonly ResearchDefinition[] = [
  { id: 'ballistics_1', name: 'Improved Ballistics', description: 'Increase all tower damage.', branch: 'weapons', cost: 100, tier: 1, prerequisites: [], effect: 'tower_damage', bonus: 0.08 },
  { id: 'ballistics_2', name: 'Advanced Ballistics', description: 'Further increase tower damage.', branch: 'weapons', cost: 220, tier: 2, prerequisites: ['ballistics_1'], effect: 'tower_damage', bonus: 0.12 },
  { id: 'targeting_1', name: 'Smart Targeting', description: 'Improve tower targeting range.', branch: 'weapons', cost: 130, tier: 1, prerequisites: [], effect: 'tower_range', bonus: 0.1 },
  { id: 'targeting_2', name: 'Predictive Targeting', description: 'Extend tower range further.', branch: 'weapons', cost: 260, tier: 2, prerequisites: ['targeting_1'], effect: 'tower_range', bonus: 0.12 },
  { id: 'rapid_fire', name: 'Rapid Cycling', description: 'Increase tower attack speed.', branch: 'weapons', cost: 180, tier: 2, prerequisites: ['ballistics_1'], effect: 'tower_fire_rate', bonus: 0.1 },
  { id: 'projectile_drive', name: 'Magnetic Acceleration', description: 'Increase projectile velocity.', branch: 'weapons', cost: 150, tier: 1, prerequisites: [], effect: 'projectile_speed', bonus: 0.18 },
  { id: 'reinforced_core_1', name: 'Core Reinforcement', description: 'Increase core maximum health.', branch: 'defence', cost: 100, tier: 1, prerequisites: [], effect: 'core_health', bonus: 0.12 },
  { id: 'reinforced_core_2', name: 'Core Plating', description: 'Further increase core maximum health.', branch: 'defence', cost: 240, tier: 2, prerequisites: ['reinforced_core_1'], effect: 'core_health', bonus: 0.18 },
  { id: 'shield_matrix_1', name: 'Shield Matrix', description: 'Improve defensive shield strength.', branch: 'defence', cost: 160, tier: 1, prerequisites: [], effect: 'shield_strength', bonus: 0.12 },
  { id: 'shield_matrix_2', name: 'Adaptive Shielding', description: 'Improve shield strength again.', branch: 'defence', cost: 300, tier: 2, prerequisites: ['shield_matrix_1'], effect: 'shield_strength', bonus: 0.18 },
  { id: 'automated_repairs', name: 'Automated Repairs', description: 'Increase friendly structure repair rate.', branch: 'defence', cost: 190, tier: 2, prerequisites: ['reinforced_core_1'], effect: 'repair_rate', bonus: 0.2 },
  { id: 'power_cells_1', name: 'Expanded Power Cells', description: 'Increase available power capacity.', branch: 'power', cost: 120, tier: 1, prerequisites: [], effect: 'power_capacity', bonus: 2 },
  { id: 'power_cells_2', name: 'High-Density Cells', description: 'Increase power capacity further.', branch: 'power', cost: 260, tier: 2, prerequisites: ['power_cells_1'], effect: 'power_capacity', bonus: 3 },
  { id: 'efficient_relays', name: 'Efficient Relays', description: 'Reduce power consumption across the network.', branch: 'power', cost: 210, tier: 2, prerequisites: ['power_cells_1'], effect: 'power_efficiency', bonus: 0.12 },
  { id: 'resource_scanners', name: 'Resource Scanners', description: 'Increase passive resource income.', branch: 'economy', cost: 130, tier: 1, prerequisites: [], effect: 'resource_income', bonus: 0.12 },
  { id: 'deep_mining', name: 'Deep Mining', description: 'Improve resource extraction efficiency.', branch: 'economy', cost: 250, tier: 2, prerequisites: ['resource_scanners'], effect: 'resource_income', bonus: 0.18 },
  { id: 'supply_cache', name: 'Emergency Supply Cache', description: 'Start each sector with additional resources.', branch: 'economy', cost: 180, tier: 1, prerequisites: [], effect: 'starting_resources', bonus: 75 },
  { id: 'research_protocols', name: 'Research Protocols', description: 'Reduce future research costs.', branch: 'technology', cost: 200, tier: 2, prerequisites: [], effect: 'research_discount', bonus: 0.1 },
  { id: 'advanced_protocols', name: 'Advanced Protocols', description: 'Further reduce research costs.', branch: 'technology', cost: 350, tier: 3, prerequisites: ['research_protocols'], effect: 'research_discount', bonus: 0.1 },
  { id: 'quantum_computing', name: 'Quantum Computing', description: 'Unlock advanced tactical calculations.', branch: 'technology', cost: 300, tier: 3, prerequisites: ['research_protocols', 'targeting_2'], effect: 'tower_fire_rate', bonus: 0.08 }
];

export function getResearchDefinition(id: string): ResearchDefinition | undefined {
  return RESEARCH_DEFINITIONS.find((item) => item.id === id);
}

export function getResearchByBranch(branch: ResearchBranch): readonly ResearchDefinition[] {
  return RESEARCH_DEFINITIONS.filter((item) => item.branch === branch);
}

export function canUnlockResearch(
  id: string,
  unlockedResearch: ReadonlySet<string>
): boolean {
  const research = getResearchDefinition(id);
  if (!research || unlockedResearch.has(id)) return false;
  return research.prerequisites.every((prerequisite) => unlockedResearch.has(prerequisite));
}

export function getResearchCost(id: string, discount: number): number {
  const research = getResearchDefinition(id);
  if (!research) return 0;
  const safeDiscount = Math.max(0, Math.min(0.8, discount));
  return Math.ceil(research.cost * (1 - safeDiscount));
}
EOF

# ---------------------------------------------
# 5. ACHIEVEMENTS
# ---------------------------------------------
cat > src/data/achievements.ts <<'EOF'
export type AchievementMetric =
  | 'waves_completed'
  | 'enemies_killed'
  | 'bosses_killed'
  | 'towers_built'
  | 'resources_earned'
  | 'resources_spent'
  | 'research_unlocked'
  | 'sectors_completed'
  | 'core_health_remaining'
  | 'perfect_waves';

export interface AchievementDefinition {
  readonly id: string;
  readonly name: string;
  readonly description: string;
  readonly metric: AchievementMetric;
  readonly target: number;
  readonly reward: number;
  readonly hidden?: boolean;
}

export const ACHIEVEMENT_DEFINITIONS: readonly AchievementDefinition[] = [
  { id: 'first_defence', name: 'First Line', description: 'Build your first defensive tower.', metric: 'towers_built', target: 1, reward: 25 },
  { id: 'tower_network', name: 'Defensive Network', description: 'Build 10 towers.', metric: 'towers_built', target: 10, reward: 75 },
  { id: 'fortress_engineer', name: 'Fortress Engineer', description: 'Build 30 towers.', metric: 'towers_built', target: 30, reward: 150 },
  { id: 'first_blood', name: 'First Contact', description: 'Eliminate 25 enemies.', metric: 'enemies_killed', target: 25, reward: 30 },
  { id: 'hundred_down', name: 'Threat Neutralised', description: 'Eliminate 100 enemies.', metric: 'enemies_killed', target: 100, reward: 75 },
  { id: 'thousand_down', name: 'Sector Cleaner', description: 'Eliminate 1,000 enemies.', metric: 'enemies_killed', target: 1000, reward: 250 },
  { id: 'boss_hunter', name: 'Boss Hunter', description: 'Defeat one sector boss.', metric: 'bosses_killed', target: 1, reward: 100 },
  { id: 'boss_slayer', name: 'Overlord Slayer', description: 'Defeat three sector bosses.', metric: 'bosses_killed', target: 3, reward: 250 },
  { id: 'wave_five', name: 'Holding the Line', description: 'Complete five waves.', metric: 'waves_completed', target: 5, reward: 50 },
  { id: 'wave_ten', name: 'Veteran Defender', description: 'Complete 10 waves.', metric: 'waves_completed', target: 10, reward: 100 },
  { id: 'wave_twenty', name: 'Battle-Hardened', description: 'Complete 20 waves.', metric: 'waves_completed', target: 20, reward: 200 },
  { id: 'wave_thirty', name: 'Aether Guardian', description: 'Complete all 30 waves.', metric: 'waves_completed', target: 30, reward: 500 },
  { id: 'rich_sector', name: 'Resource Magnate', description: 'Earn 1,000 resources.', metric: 'resources_earned', target: 1000, reward: 100 },
  { id: 'big_spender', name: 'Strategic Investment', description: 'Spend 1,000 resources.', metric: 'resources_spent', target: 1000, reward: 100 },
  { id: 'researcher', name: 'Frontier Scientist', description: 'Unlock five research upgrades.', metric: 'research_unlocked', target: 5, reward: 100 },
  { id: 'master_researcher', name: 'Quantum Pioneer', description: 'Unlock 15 research upgrades.', metric: 'research_unlocked', target: 15, reward: 300 },
  { id: 'sector_veteran', name: 'Sector Veteran', description: 'Complete three sectors.', metric: 'sectors_completed', target: 3, reward: 250 },
  { id: 'perfect_defence', name: 'Untouchable', description: 'Complete a wave without core damage.', metric: 'perfect_waves', target: 1, reward: 100 },
  { id: 'flawless_run', name: 'Impenetrable Bastion', description: 'Complete 10 perfect waves.', metric: 'perfect_waves', target: 10, reward: 300 },
  { id: 'last_stand', name: 'Last Stand', description: 'Finish a wave with at least 90% core health.', metric: 'core_health_remaining', target: 90, reward: 100, hidden: true }
];

export type AchievementProgressMap = Readonly<Record<string, number>>;

export function getAchievementProgress(
  achievement: AchievementDefinition,
  values: Partial<Record<AchievementMetric, number>>
): number {
  const current = values[achievement.metric] ?? 0;
  return Math.min(1, Math.max(0, current / achievement.target));
}

export function isAchievementUnlocked(
  achievement: AchievementDefinition,
  values: Partial<Record<AchievementMetric, number>>
): boolean {
  return (values[achievement.metric] ?? 0) >= achievement.target;
}

export function getUnlockedAchievements(
  values: Partial<Record<AchievementMetric, number>>
): readonly AchievementDefinition[] {
  return ACHIEVEMENT_DEFINITIONS.filter((achievement) =>
    isAchievementUnlocked(achievement, values)
  );
}

export function getAchievementReward(
  achievement: AchievementDefinition
): number {
  return achievement.reward;
}
EOF

echo ""
echo "Phase 2 data files created successfully."
echo "Created:"
echo "  src/data/towers.ts"
echo "  src/data/enemies.ts"
echo "  src/data/waves.ts"
echo "  src/data/research.ts"
echo "  src/data/achievements.ts"
echo ""
echo "Next, run: npm run typecheck"
