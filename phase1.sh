#!/usr/bin/env bash
set -euo pipefail

mkdir -p src/{types,engine}

cat > package.json <<'FILE'
{
  "name": "aether-bastion",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "tsc -b && vite build",
    "preview": "vite preview",
    "typecheck": "tsc --noEmit"
  },
  "devDependencies": {
    "typescript": "^5.9.3",
    "vite": "^7.1.12"
  }
}
FILE

cat > tsconfig.json <<'FILE'
{
  "compilerOptions": {
    "target": "ES2022",
    "useDefineForClassFields": true,
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "strict": true,
    "noImplicitOverride": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "noFallthroughCasesInSwitch": true,
    "noUncheckedIndexedAccess": true,
    "exactOptionalPropertyTypes": true,
    "skipLibCheck": true,
    "lib": ["ES2022", "DOM", "DOM.Iterable"],
    "types": [],
    "noEmit": true
  },
  "include": ["src"],
  "exclude": ["node_modules", "dist"]
}
FILE

cat > vite.config.ts <<'FILE'
import { defineConfig } from 'vite';

export default defineConfig({
  server: {
    host: '0.0.0.0',
    port: 5173,
    strictPort: true
  },
  build: {
    target: 'es2022',
    sourcemap: true,
    minify: 'esbuild'
  }
});
FILE

cat > index.html <<'FILE'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="theme-color" content="#080d18" />
    <meta name="description" content="Aether Bastion — Defend the last frontier." />
    <title>Aether Bastion</title>
    <style>
      * { box-sizing: border-box; }
      html, body { margin: 0; min-height: 100%; background: #080d18; }
      body {
        color: #dceaff;
        font-family: Inter, system-ui, -apple-system, sans-serif;
        overflow: hidden;
      }
      #app { width: 100vw; height: 100vh; }
      canvas { display: block; }
    </style>
  </head>
  <body>
    <div id="app">
      <main style="display:grid;place-items:center;height:100vh;color:#79d9ff">
        <div>
          <h1>AETHER BASTION</h1>
          <p>Initializing tactical systems...</p>
        </div>
      </main>
    </div>
    <script type="module" src="/src/main.ts"></script>
  </body>
</html>
FILE

cat > src/types/entities.ts <<'FILE'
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
FILE

cat > src/types/map.ts <<'FILE'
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
FILE

cat > src/types/ui.ts <<'FILE'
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
FILE

cat > src/types/game.ts <<'FILE'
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
FILE

cat > src/engine/EventBus.ts <<'FILE'
import type { GameEvent } from '../types/game';

type EventListener<E extends GameEvent> =
  (event: E) => void;

type ListenerMap = {
  [K in GameEvent['type']]?: Set<
    (event: Extract<GameEvent, { type: K }>) => void
  >;
};

export class EventBus {
  private readonly listeners: ListenerMap = {};

  on<K extends GameEvent['type']>(
    type: K,
    listener: (
      event: Extract<GameEvent, { type: K }>
    ) => void
  ): () => void {
    const bucket = this.getBucket(type);
    bucket.add(listener as EventListener<GameEvent>);

    return () => {
      bucket.delete(listener as EventListener<GameEvent>);
    };
  }

  once<K extends GameEvent['type']>(
    type: K,
    listener: (
      event: Extract<GameEvent, { type: K }>
    ) => void
  ): () => void {
    let unsubscribe = (): void => undefined;

    unsubscribe = this.on(type, (event) => {
      unsubscribe();
      listener(event);
    });

    return unsubscribe;
  }

  emit(event: GameEvent): void {
    const bucket = this.listeners[event.type];

    if (!bucket) return;

    for (const listener of [...bucket]) {
      listener(event as never);
    }
  }

  clear(type?: GameEvent['type']): void {
    if (type) {
      this.listeners[type]?.clear();
      return;
    }

    for (const bucket of Object.values(this.listeners)) {
      bucket?.clear();
    }
  }

  listenerCount(type: GameEvent['type']): number {
    return this.listeners[type]?.size ?? 0;
  }

  private getBucket<K extends GameEvent['type']>(
    type: K
  ): Set<EventListener<GameEvent>> {
    const existing = this.listeners[type];

    if (existing) {
      return existing as Set<EventListener<GameEvent>>;
    }

    const bucket = new Set<EventListener<GameEvent>>();
    this.listeners[type] = bucket as never;

    return bucket;
  }
}
FILE

cat > src/engine/ObjectPool.ts <<'FILE'
export interface Poolable {
  active: boolean;
}

export class ObjectPool<T extends Poolable> {
  private readonly available: T[] = [];
  private readonly activeItems = new Set<T>();
  private readonly factory: () => T;
  private readonly reset: (item: T) => void;
  private readonly maximumSize: number;

  constructor(
    factory: () => T,
    reset: (item: T) => void,
    initialSize = 32,
    maximumSize = 2048
  ) {
    if (initialSize < 0 || maximumSize < initialSize) {
      throw new RangeError('Invalid object pool capacity');
    }

    this.factory = factory;
    this.reset = reset;
    this.maximumSize = maximumSize;

    for (let index = 0; index < initialSize; index++) {
      this.available.push(factory());
    }
  }

  acquire(): T {
    const item = this.available.pop() ?? this.factory();

    item.active = true;
    this.activeItems.add(item);

    return item;
  }

  release(item: T): void {
    if (!this.activeItems.delete(item)) return;

    item.active = false;
    this.reset(item);

    if (this.available.length < this.maximumSize) {
      this.available.push(item);
    }
  }

  releaseAll(): void {
    for (const item of [...this.activeItems]) {
      this.release(item);
    }
  }

  get activeCount(): number {
    return this.activeItems.size;
  }

  get availableCount(): number {
    return this.available.length;
  }

  forEachActive(callback: (item: T) => void): void {
    for (const item of this.activeItems) {
      callback(item);
    }
  }
}
FILE

cat > src/engine/SpatialGrid.ts <<'FILE'
import type { Vector2 } from '../types/entities';

export interface SpatialItem {
  id: string;
  position: Vector2;
}

export class SpatialGrid<T extends SpatialItem> {
  private readonly buckets = new Map<string, Set<T>>();
  private readonly itemBuckets = new Map<T, string>();
  private readonly cellSize: number;

  constructor(cellSize = 64) {
    if (cellSize <= 0) {
      throw new RangeError('Cell size must be positive');
    }

    this.cellSize = cellSize;
  }

  insert(item: T): void {
    this.remove(item);

    const key = this.getKey(
      this.toCell(item.position.x),
      this.toCell(item.position.y)
    );

    let bucket = this.buckets.get(key);

    if (!bucket) {
      bucket = new Set<T>();
      this.buckets.set(key, bucket);
    }

    bucket.add(item);
    this.itemBuckets.set(item, key);
  }

  remove(item: T): void {
    const oldKey = this.itemBuckets.get(item);

    if (oldKey === undefined) return;

    const bucket = this.buckets.get(oldKey);

    bucket?.delete(item);

    if (bucket?.size === 0) {
      this.buckets.delete(oldKey);
    }

    this.itemBuckets.delete(item);
  }

  update(item: T): void {
    const key = this.getKey(
      this.toCell(item.position.x),
      this.toCell(item.position.y)
    );

    if (this.itemBuckets.get(item) === key) return;

    this.insert(item);
  }

  queryRadius(center: Vector2, radius: number): T[] {
    if (radius < 0) {
      throw new RangeError('Radius cannot be negative');
    }

    const minimumX = this.toCell(center.x - radius);
    const maximumX = this.toCell(center.x + radius);
    const minimumY = this.toCell(center.y - radius);
    const maximumY = this.toCell(center.y + radius);

    const radiusSquared = radius * radius;
    const results: T[] = [];

    for (let x = minimumX; x <= maximumX; x++) {
      for (let y = minimumY; y <= maximumY; y++) {
        const bucket = this.buckets.get(this.getKey(x, y));

        if (!bucket) continue;

        for (const item of bucket) {
          const dx = item.position.x - center.x;
          const dy = item.position.y - center.y;

          if (dx * dx + dy * dy <= radiusSquared) {
            results.push(item);
          }
        }
      }
    }

    return results;
  }

  queryBounds(
    minimum: Vector2,
    maximum: Vector2
  ): T[] {
    const results: T[] = [];
    const seen = new Set<T>();

    for (
      let x = this.toCell(minimum.x);
      x <= this.toCell(maximum.x);
      x++
    ) {
      for (
        let y = this.toCell(minimum.y);
        y <= this.toCell(maximum.y);
        y++
      ) {
        const bucket = this.buckets.get(this.getKey(x, y));

        if (!bucket) continue;

        for (const item of bucket) {
          if (
            item.position.x >= minimum.x &&
            item.position.x <= maximum.x &&
            item.position.y >= minimum.y &&
            item.position.y <= maximum.y &&
            !seen.has(item)
          ) {
            seen.add(item);
            results.push(item);
          }
        }
      }
    }

    return results;
  }

  clear(): void {
    this.buckets.clear();
    this.itemBuckets.clear();
  }

  get size(): number {
    return this.itemBuckets.size;
  }

  private toCell(value: number): number {
    return Math.floor(value / this.cellSize);
  }

  private getKey(x: number, y: number): string {
    return `${x},${y}`;
  }
}
FILE

cat > src/engine/GameLoop.ts <<'FILE'
export interface GameLoopCallbacks {
  update: (deltaTime: number) => void;
  render: (interpolation: number) => void;
}

export interface GameLoopOptions {
  fixedDelta?: number;
  maximumFrameDelta?: number;
  maximumSteps?: number;
}

export class GameLoop {
  private readonly callbacks: GameLoopCallbacks;
  private readonly fixedDelta: number;
  private readonly maximumFrameDelta: number;
  private readonly maximumSteps: number;

  private accumulator = 0;
  private previousTime = 0;
  private animationId: number | null = null;
  private running = false;
  private boundFrame: (time: number) => void;

  constructor(
    callbacks: GameLoopCallbacks,
    options: GameLoopOptions = {}
  ) {
    this.callbacks = callbacks;
    this.fixedDelta = options.fixedDelta ?? 1 / 60;
    this.maximumFrameDelta = options.maximumFrameDelta ?? 0.25;
    this.maximumSteps = options.maximumSteps ?? 8;

    if (
      this.fixedDelta <= 0 ||
      this.maximumFrameDelta <= 0 ||
      this.maximumSteps < 1
    ) {
      throw new RangeError('Invalid game loop configuration');
    }

    this.boundFrame = this.frame.bind(this);
  }

  start(): void {
    if (this.running) return;

    this.running = true;
    this.previousTime = performance.now();
    this.accumulator = 0;

    this.animationId = requestAnimationFrame(this.boundFrame);
  }

  stop(): void {
    this.running = false;

    if (this.animationId !== null) {
      cancelAnimationFrame(this.animationId);
      this.animationId = null;
    }
  }

  setCallbacks(callbacks: GameLoopCallbacks): void {
    this.callbacks.update = callbacks.update;
    this.callbacks.render = callbacks.render;
  }

  get isRunning(): boolean {
    return this.running;
  }

  get interpolation(): number {
    return this.accumulator / this.fixedDelta;
  }

  private frame(currentTime: number): void {
    if (!this.running) return;

    const elapsed = Math.min(
      Math.max(0, (currentTime - this.previousTime) / 1000),
      this.maximumFrameDelta
    );

    this.previousTime = currentTime;
    this.accumulator += elapsed;

    let steps = 0;

    while (
      this.accumulator >= this.fixedDelta &&
      steps < this.maximumSteps
    ) {
      this.callbacks.update(this.fixedDelta);
      this.accumulator -= this.fixedDelta;
      steps++;
    }

    if (steps === this.maximumSteps) {
      this.accumulator = Math.min(
        this.accumulator,
        this.fixedDelta
      );
    }

    this.callbacks.render(
      this.accumulator / this.fixedDelta
    );

    this.animationId = requestAnimationFrame(this.boundFrame);
  }
}
FILE

cat > src/engine/SaveManager.ts <<'FILE'
import type {
  GameSnapshot,
  GameState,
  RunStatistics
} from '../types/game';

const SAVE_KEY = 'aether-bastion-save';
const SAVE_VERSION = 1;

export type SaveResult =
  | { success: true; snapshot: GameSnapshot }
  | {
      success: false;
      reason: 'unavailable' | 'corrupt' | 'unsupported-version';
    };

export class SaveManager {
  private readonly storage: Storage | null;

  constructor(storage: Storage | null = SaveManager.getStorage()) {
    this.storage = storage;
  }

  save(
    state: GameState,
    statistics: RunStatistics
  ): boolean {
    if (!this.storage) return false;

    const snapshot: GameSnapshot = {
      version: SAVE_VERSION,
      savedAt: Date.now(),
      state,
      statistics
    };

    try {
      this.storage.setItem(
        SAVE_KEY,
        JSON.stringify(snapshot)
      );

      return true;
    } catch {
      return false;
    }
  }

  load(): SaveResult {
    if (!this.storage) {
      return { success: false, reason: 'unavailable' };
    }

    try {
      const raw = this.storage.getItem(SAVE_KEY);

      if (!raw) {
        return { success: false, reason: 'unavailable' };
      }

      const parsed: unknown = JSON.parse(raw);

      if (!this.isSnapshot(parsed)) {
        return { success: false, reason: 'corrupt' };
      }

      if (parsed.version !== SAVE_VERSION) {
        return {
          success: false,
          reason: 'unsupported-version'
        };
      }

      return { success: true, snapshot: parsed };
    } catch {
      return { success: false, reason: 'corrupt' };
    }
  }

  delete(): boolean {
    if (!this.storage) return false;

    try {
      this.storage.removeItem(SAVE_KEY);
      return true;
    } catch {
      return false;
    }
  }

  exists(): boolean {
    if (!this.storage) return false;

    try {
      return this.storage.getItem(SAVE_KEY) !== null;
    } catch {
      return false;
    }
  }

  private isSnapshot(
    value: unknown
  ): value is GameSnapshot {
    if (
      typeof value !== 'object' ||
      value === null
    ) {
      return false;
    }

    const candidate = value as Record<string, unknown>;

    return (
      typeof candidate['version'] === 'number' &&
      typeof candidate['savedAt'] === 'number' &&
      typeof candidate['state'] === 'object' &&
      candidate['state'] !== null &&
      typeof candidate['statistics'] === 'object' &&
      candidate['statistics'] !== null
    );
  }

  private static getStorage(): Storage | null {
    try {
      return typeof localStorage !== 'undefined'
        ? localStorage
        : null;
    } catch {
      return null;
    }
  }
}
FILE

cat > src/main.ts <<'FILE'
import { EventBus } from './engine/EventBus';
import { GameLoop } from './engine/GameLoop';
import { SaveManager } from './engine/SaveManager';

const app = document.querySelector<HTMLDivElement>('#app');

if (!app) {
  throw new Error('Application root element not found');
}

const events = new EventBus();
const saves = new SaveManager();

const canvas = document.createElement('canvas');
const context = canvas.getContext('2d');

if (!context) {
  throw new Error('Canvas 2D rendering is unavailable');
}

app.innerHTML = '';
app.appendChild(canvas);

const resize = (): void => {
  const pixelRatio = Math.min(window.devicePixelRatio || 1, 2);

  canvas.width = Math.floor(window.innerWidth * pixelRatio);
  canvas.height = Math.floor(window.innerHeight * pixelRatio);
  canvas.style.width = `${window.innerWidth}px`;
  canvas.style.height = `${window.innerHeight}px`;

  context.setTransform(pixelRatio, 0, 0, pixelRatio, 0, 0);
};

window.addEventListener('resize', resize);
resize();

let elapsed = 0;

const loop = new GameLoop({
  update: (deltaTime) => {
    elapsed += deltaTime;
  },
  render: () => {
    const width = window.innerWidth;
    const height = window.innerHeight;

    context.clearRect(0, 0, width, height);

    const background = context.createLinearGradient(
      0, 0, width, height
    );

    background.addColorStop(0, '#080d18');
    background.addColorStop(1, '#101c30');

    context.fillStyle = background;
    context.fillRect(0, 0, width, height);

    context.strokeStyle = 'rgba(82, 160, 211, 0.09)';
    context.lineWidth = 1;

    const gridSize = 48;

    for (let x = 0; x < width; x += gridSize) {
      context.beginPath();
      context.moveTo(x, 0);
      context.lineTo(x, height);
      context.stroke();
    }

    for (let y = 0; y < height; y += gridSize) {
      context.beginPath();
      context.moveTo(0, y);
      context.lineTo(width, y);
      context.stroke();
    }

    const pulse = 0.5 + Math.sin(elapsed * 2) * 0.5;

    context.textAlign = 'center';
    context.textBaseline = 'middle';

    context.font = '700 36px system-ui';
    context.fillStyle = '#8bdfff';
    context.shadowColor = '#38aaff';
    context.shadowBlur = 18 + pulse * 12;

    context.fillText('AETHER BASTION', width / 2, height / 2 - 45);

    context.shadowBlur = 0;
    context.font = '14px system-ui';
    context.fillStyle = '#91a8c7';

    context.fillText(
      'TACTICAL DEFENSE SYSTEMS INITIALIZING',
      width / 2,
      height / 2 + 5
    );

    context.font = '12px system-ui';
    context.fillStyle = '#4c7297';

    context.fillText(
      'PHASE 1 • ENGINE FOUNDATION',
      width / 2,
      height / 2 + 40
    );

    context.fillStyle = '#3ed7bd';
    context.fillText(
      `SAVE SYSTEM: ${saves.exists() ? 'AVAILABLE' : 'READY'}`,
      width / 2,
      height / 2 + 75
    );
  }
});

events.on('GAME_STARTED', (event) => {
  console.info('Game started with sector seed:', event.seed);
});

loop.start();

if (import.meta.hot) {
  import.meta.hot.dispose(() => {
    loop.stop();
    events.clear();
    window.removeEventListener('resize', resize);
  });
}

console.info('Aether Bastion engine initialized.');
FILE

echo "Phase 1 files created successfully."
