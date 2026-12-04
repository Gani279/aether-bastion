import type {
  EnemyEntity,
  EntityId,
  Particle,
  ProjectileEntity,
  ResourceNode,
  ShieldField,
  TowerEntity,
  TowerArchetype,
  Vector2
} from './entities';
import type { SectorMap } from './map';
import type { HUDState } from './ui';

export type GamePhase =
  | 'menu'
  | 'build'
  | 'combat'
  | 'victory'
  | 'defeat';

export type Difficulty = 'recruit' | 'veteran' | 'nightmare';

export interface GameConfig {
  difficulty: Difficulty;
  startingResources: number;
  startingHealth: number;
  maximumWaves: number;
  sectorSeed: number;
}

export interface CoreState {
  position: Vector2;
  health: number;
  maximumHealth: number;
  shield: number;
}

export interface EconomyState {
  aether: number;
  totalEarned: number;
  totalSpent: number;
  crystalsMined: number;
  miningRate: number;
}

export interface RunStatistics {
  enemiesKilled: number;
  towersBuilt: number;
  resourcesCollected: number;
  damageDealt: number;
  damageTaken: number;
  wavesCompleted: number;
  timeSurvived: number;
  bossesDefeated: number;
}

export interface ResearchState {
  unlocked: string[];
  levels: Record<string, number>;
  permanentBonuses: {
    damage: number;
    range: number;
    mining: number;
    health: number;
    fireRate: number;
  };
}

export interface AchievementProgress {
  id: string;
  unlocked: boolean;
  progress: number;
  unlockedAt: number | null;
}

export interface GameState {
  phase: GamePhase;
  previousPhase: GamePhase;
  tick: number;
  elapsedTime: number;
  speed: 1 | 2 | 3;
  paused: boolean;
  map: SectorMap;
  core: CoreState;
  economy: EconomyState;
  enemies: EnemyEntity[];
  towers: TowerEntity[];
  projectiles: ProjectileEntity[];
  resources: ResourceNode[];
  particles: Particle[];
  shields: ShieldField[];
  statistics: RunStatistics;
  research: ResearchState;
  achievements: AchievementProgress[];
  currentWave: number;
  maximumWaves: number;
  nextEntityId: number;
  selectedEntityId: EntityId | null;
  config: GameConfig;
}

export type GameEvent =
  | { type: 'GAME_STARTED'; seed: number }
  | { type: 'PHASE_CHANGED'; phase: GamePhase }
  | { type: 'WAVE_STARTED'; wave: number }
  | { type: 'WAVE_COMPLETED'; wave: number }
  | { type: 'ENEMY_SPAWNED'; enemyId: EntityId }
  | { type: 'ENEMY_KILLED'; enemyId: EntityId; reward: number }
  | { type: 'TOWER_BUILT'; towerId: EntityId; archetype: TowerArchetype }
  | { type: 'TOWER_DESTROYED'; towerId: EntityId }
  | { type: 'RESOURCES_CHANGED'; amount: number; reason: string }
  | { type: 'CORE_DAMAGED'; amount: number }
  | { type: 'CORE_DESTROYED' }
  | { type: 'RESEARCH_COMPLETED'; researchId: string }
  | { type: 'ACHIEVEMENT_UNLOCKED'; achievementId: string }
  | { type: 'PAUSE_CHANGED'; paused: boolean }
  | { type: 'SPEED_CHANGED'; speed: 1 | 2 | 3 }
  | { type: 'GAME_OVER'; result: 'victory' | 'defeat' };

export interface GameSnapshot {
  version: number;
  savedAt: number;
  state: GameState;
  statistics: RunStatistics;
}

export interface GameServices {
  hud: HUDState;
}
