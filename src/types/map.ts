import type { Vector2 } from './entities';

export type TerrainType =
  | 'grass'
  | 'rock'
  | 'crystal'
  | 'water'
  | 'metal'
  | 'void';

export type StructureType =
  | 'none'
  | 'core'
  | 'tower'
  | 'relay'
  | 'wall'
  | 'portal'
  | 'resource';

export interface GridCell {
  x: number;
  y: number;
  terrain: TerrainType;
  structure: StructureType;
  walkable: boolean;
  buildable: boolean;
  movementCost: number;
  occupiedBy: string | null;
}

export interface SpawnPortal {
  id: string;
  position: Vector2;
  active: boolean;
  spawnInterval: number;
  cooldown: number;
}

export interface SectorMap {
  width: number;
  height: number;
  tileSize: number;
  cells: GridCell[][];
  corePosition: Vector2;
  portals: SpawnPortal[];
  seed: number;
  sectorLevel: number;
}

export interface GridPosition {
  x: number;
  y: number;
}
