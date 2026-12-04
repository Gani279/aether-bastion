export interface RenderPoint {
  readonly x: number;
  readonly y: number;
}

export type TerrainVisual =
  | 'grass'
  | 'rock'
  | 'water'
  | 'lava'
  | 'sand'
  | 'metal'
  | 'void';

export type StructureVisual =
  | 'core'
  | 'wall'
  | 'relay'
  | 'tower'
  | 'portal'
  | 'resource';

export interface MapRenderCell {
  readonly x: number;
  readonly y: number;
  readonly terrain: TerrainVisual;
  readonly structure?: StructureVisual;
  readonly resourceAmount?: number;
  readonly blocked?: boolean;
}

export interface MapRenderData {
  readonly width: number;
  readonly height: number;
  readonly cellSize: number;
  readonly cells: readonly MapRenderCell[];
}

export type TowerVisual =
  | 'kinetic'
  | 'cryo'
  | 'tesla'
  | 'railgun'
  | 'mortar'
  | 'shield';

export interface TowerRenderItem {
  readonly id: string;
  readonly x: number;
  readonly y: number;
  readonly type: TowerVisual;
  readonly range?: number;
  readonly level?: number;
  readonly selected?: boolean;
}

export interface EnemyRenderItem {
  readonly id: string;
  readonly x: number;
  readonly y: number;
  readonly type: string;
  readonly health: number;
  readonly maxHealth: number;
  readonly shield?: number;
  readonly maxShield?: number;
  readonly flying?: boolean;
}

export interface ProjectileRenderItem {
  readonly x: number;
  readonly y: number;
  readonly targetX?: number;
  readonly targetY?: number;
  readonly color?: string;
  readonly radius?: number;
}

export interface ParticleRenderItem {
  readonly x: number;
  readonly y: number;
  readonly radius: number;
  readonly color: string;
  readonly alpha: number;
  readonly rotation?: number;
}

export interface ShieldRenderItem {
  readonly x: number;
  readonly y: number;
  readonly radius: number;
  readonly alpha: number;
  readonly color?: string;
}

export interface HealthBarRenderItem {
  readonly x: number;
  readonly y: number;
  readonly width: number;
  readonly health: number;
  readonly maxHealth: number;
  readonly shield?: number;
  readonly maxShield?: number;
}
