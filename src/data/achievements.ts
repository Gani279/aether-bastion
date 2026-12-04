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
