export type EntityId = string;

export interface Vector2 {
  x: number;
  y: number;
}

export interface Transform extends Vector2 {
  rotation: number;
}

export interface HealthComponent {
  current: number;
  maximum: number;
  regeneration: number;
}

export type EnemyArchetype =
  | 'swarmer'
  | 'brute'
  | 'stalker'
  | 'disruptor'
  | 'crawler'
  | 'healer'
  | 'interceptor'
  | 'boss';

export type TowerArchetype =
  | 'kinetic'
  | 'cryo'
  | 'tesla'
  | 'railgun'
  | 'mortar'
  | 'shield';

export interface EnemyEntity {
  kind: 'enemy';
  id: EntityId;
  archetype: EnemyArchetype;
  position: Vector2;
  previousPosition: Vector2;
  health: HealthComponent;
  shield: number;
  speed: number;
  damage: number;
  reward: number;
  path: Vector2[];
  pathIndex: number;
  attackCooldown: number;
  slowMultiplier: number;
  slowDuration: number;
  phaseTimer: number;
  isFlying: boolean;
}

export interface TowerEntity {
  kind: 'tower';
  id: EntityId;
  archetype: TowerArchetype;
  position: Vector2;
  health: HealthComponent;
  range: number;
  damage: number;
  fireRate: number;
  cooldown: number;
  level: number;
  targetId: EntityId | null;
  powered: boolean;
  active: boolean;
}

export interface ProjectileEntity {
  kind: 'projectile';
  id: EntityId;
  position: Vector2;
  previousPosition: Vector2;
  velocity: Vector2;
  damage: number;
  radius: number;
  lifetime: number;
  targetId: EntityId | null;
  effect: 'kinetic' | 'cryo' | 'tesla' | 'railgun' | 'mortar';
  splashRadius: number;
}

export interface ResourceNode {
  id: EntityId;
  position: Vector2;
  resource: 'aether';
  remaining: number;
  maximum: number;
  miningRate: number;
  occupiedBy: EntityId | null;
}

export interface PowerRelay {
  id: EntityId;
  position: Vector2;
  radius: number;
  active: boolean;
  health: HealthComponent;
}

export interface Particle {
  position: Vector2;
  velocity: Vector2;
  lifetime: number;
  maxLifetime: number;
  size: number;
  color: string;
}

export interface ShieldField {
  id: EntityId;
  position: Vector2;
  radius: number;
  strength: number;
  maximumStrength: number;
  regeneration: number;
}

export type GameEntity =
  | EnemyEntity
  | TowerEntity
  | ProjectileEntity;
