import type { TowerArchetype } from './entities';

export type PanelType =
  | 'build'
  | 'research'
  | 'statistics'
  | 'settings'
  | 'summary'
  | null;

export interface Notification {
  id: string;
  message: string;
  type: 'success' | 'warning' | 'error' | 'info';
  duration: number;
  elapsed: number;
}

export interface HUDState {
  resources: number;
  wave: number;
  maximumWave: number;
  coreHealth: number;
  coreMaximumHealth: number;
  enemiesRemaining: number;
  phase: 'build' | 'combat' | 'victory' | 'defeat';
  gameSpeed: 1 | 2 | 3;
  paused: boolean;
  selectedTower: TowerArchetype | null;
  activePanel: PanelType;
  notifications: Notification[];
}

export interface PointerState {
  screenX: number;
  screenY: number;
  worldX: number;
  worldY: number;
  gridX: number;
  gridY: number;
  isDown: boolean;
}
