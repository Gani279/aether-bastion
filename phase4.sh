
#!/bin/bash
set -e

mkdir -p src/render src/audio

# --------------------------------------------------
# Shared rendering types
# --------------------------------------------------
cat > src/render/RenderTypes.ts <<'EOF'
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
EOF

# --------------------------------------------------
# Camera
# --------------------------------------------------
cat > src/render/Camera.ts <<'EOF'
import type { RenderPoint } from './RenderTypes';

export class Camera {
  private x = 0;
  private y = 0;
  private zoomLevel = 1;

  private readonly minZoom: number;
  private readonly maxZoom: number;

  constructor(minZoom = 0.45, maxZoom = 2.5) {
    this.minZoom = minZoom;
    this.maxZoom = maxZoom;
  }

  get position(): RenderPoint {
    return { x: this.x, y: this.y };
  }

  get zoom(): number {
    return this.zoomLevel;
  }

  setPosition(x: number, y: number): void {
    this.x = x;
    this.y = y;
  }

  move(dx: number, dy: number): void {
    this.x += dx;
    this.y += dy;
  }

  setZoom(value: number): void {
    this.zoomLevel = Math.max(
      this.minZoom,
      Math.min(this.maxZoom, value)
    );
  }

  zoomBy(factor: number): void {
    this.setZoom(this.zoomLevel * factor);
  }

  zoomAt(
    screenX: number,
    screenY: number,
    factor: number,
    viewportWidth: number,
    viewportHeight: number
  ): void {
    const before = this.screenToWorld(
      screenX,
      screenY,
      viewportWidth,
      viewportHeight
    );

    this.zoomBy(factor);

    const after = this.screenToWorld(
      screenX,
      screenY,
      viewportWidth,
      viewportHeight
    );

    this.x += before.x - after.x;
    this.y += before.y - after.y;
  }

  screenToWorld(
    screenX: number,
    screenY: number,
    viewportWidth: number,
    viewportHeight: number
  ): RenderPoint {
    return {
      x: (screenX - viewportWidth / 2) / this.zoomLevel + this.x,
      y: (screenY - viewportHeight / 2) / this.zoomLevel + this.y
    };
  }

  worldToScreen(
    worldX: number,
    worldY: number,
    viewportWidth: number,
    viewportHeight: number
  ): RenderPoint {
    return {
      x: (worldX - this.x) * this.zoomLevel + viewportWidth / 2,
      y: (worldY - this.y) * this.zoomLevel + viewportHeight / 2
    };
  }

  apply(
    context: CanvasRenderingContext2D,
    viewportWidth: number,
    viewportHeight: number
  ): void {
    context.translate(viewportWidth / 2, viewportHeight / 2);
    context.scale(this.zoomLevel, this.zoomLevel);
    context.translate(-this.x, -this.y);
  }

  reset(): void {
    this.x = 0;
    this.y = 0;
    this.zoomLevel = 1;
  }
}
EOF

# --------------------------------------------------
# Map Renderer
# --------------------------------------------------
cat > src/render/MapRenderer.ts <<'EOF'
import type {
  MapRenderCell,
  MapRenderData,
  StructureVisual,
  TerrainVisual
} from './RenderTypes';

const TERRAIN_COLORS: Record<TerrainVisual, string> = {
  grass: '#263c35',
  rock: '#424b59',
  water: '#173e5c',
  lava: '#71352b',
  sand: '#756344',
  metal: '#39434d',
  void: '#111827'
};

export class MapRenderer {
  private readonly gridColor = 'rgba(130, 190, 210, 0.13)';

  render(
    context: CanvasRenderingContext2D,
    map: MapRenderData
  ): void {
    const worldWidth = map.width * map.cellSize;
    const worldHeight = map.height * map.cellSize;

    context.fillStyle = '#101923';
    context.fillRect(0, 0, worldWidth, worldHeight);

    for (const cell of map.cells) {
      this.drawCell(context, cell, map.cellSize);
    }

    this.drawGrid(context, map.width, map.height, map.cellSize);
    this.drawMapBorder(context, worldWidth, worldHeight);
  }

  private drawCell(
    context: CanvasRenderingContext2D,
    cell: MapRenderCell,
    cellSize: number
  ): void {
    const x = cell.x * cellSize;
    const y = cell.y * cellSize;

    context.fillStyle = TERRAIN_COLORS[cell.terrain];
    context.fillRect(x, y, cellSize, cellSize);

    if (cell.blocked) {
      context.fillStyle = 'rgba(0, 0, 0, 0.22)';
      context.fillRect(x, y, cellSize, cellSize);
    }

    if (cell.resourceAmount !== undefined && cell.resourceAmount > 0) {
      this.drawResource(context, x, y, cellSize);
    }

    if (cell.structure !== undefined) {
      this.drawStructure(context, x, y, cellSize, cell.structure);
    }
  }

  private drawGrid(
    context: CanvasRenderingContext2D,
    width: number,
    height: number,
    cellSize: number
  ): void {
    context.beginPath();
    context.strokeStyle = this.gridColor;
    context.lineWidth = 1;

    for (let x = 0; x <= width; x += 1) {
      const screenX = x * cellSize;
      context.moveTo(screenX, 0);
      context.lineTo(screenX, height * cellSize);
    }

    for (let y = 0; y <= height; y += 1) {
      const screenY = y * cellSize;
      context.moveTo(0, screenY);
      context.lineTo(width * cellSize, screenY);
    }

    context.stroke();
  }

  private drawMapBorder(
    context: CanvasRenderingContext2D,
    width: number,
    height: number
  ): void {
    context.strokeStyle = '#6bd5e8';
    context.lineWidth = 3;
    context.strokeRect(0, 0, width, height);
  }

  private drawResource(
    context: CanvasRenderingContext2D,
    x: number,
    y: number,
    size: number
  ): void {
    const centerX = x + size / 2;
    const centerY = y + size / 2;

    context.save();
    context.fillStyle = '#65e6c2';
    context.shadowColor = '#65e6c2';
    context.shadowBlur = 9;

    context.beginPath();
    context.moveTo(centerX, centerY - size * 0.25);
    context.lineTo(centerX + size * 0.17, centerY);
    context.lineTo(centerX, centerY + size * 0.25);
    context.lineTo(centerX - size * 0.17, centerY);
    context.closePath();
    context.fill();
    context.restore();
  }

  private drawStructure(
    context: CanvasRenderingContext2D,
    x: number,
    y: number,
    size: number,
    structure: StructureVisual
  ): void {
    const centerX = x + size / 2;
    const centerY = y + size / 2;

    const colors: Record<StructureVisual, string> = {
      core: '#f4d35e',
      wall: '#8b9baa',
      relay: '#53d8fb',
      tower: '#b28dff',
      portal: '#ff5f8f',
      resource: '#65e6c2'
    };

    context.save();
    context.fillStyle = colors[structure];
    context.strokeStyle = 'rgba(255,255,255,0.65)';
    context.lineWidth = 1.5;

    const radius = size * 0.3;

    if (structure === 'core') {
      context.translate(centerX, centerY);
      context.rotate(Math.PI / 4);
      context.fillRect(-radius, -radius, radius * 2, radius * 2);
      context.strokeRect(-radius, -radius, radius * 2, radius * 2);
    } else if (structure === 'portal') {
      context.beginPath();
      context.arc(centerX, centerY, radius, 0, Math.PI * 2);
      context.fill();
      context.stroke();
    } else {
      context.fillRect(
        centerX - radius,
        centerY - radius,
        radius * 2,
        radius * 2
      );
      context.strokeRect(
        centerX - radius,
        centerY - radius,
        radius * 2,
        radius * 2
      );
    }

    context.restore();
  }
}
EOF

# --------------------------------------------------
# Entity Renderer
# --------------------------------------------------
cat > src/render/EntityRenderer.ts <<'EOF'
import type {
  EnemyRenderItem,
  ProjectileRenderItem,
  TowerRenderItem,
  TowerVisual
} from './RenderTypes';

const TOWER_COLORS: Record<TowerVisual, string> = {
  kinetic: '#e8edf2',
  cryo: '#6bdcff',
  tesla: '#c28cff',
  railgun: '#ffb45e',
  mortar: '#f07855',
  shield: '#5de0b1'
};

export class EntityRenderer {
  renderTowers(
    context: CanvasRenderingContext2D,
    towers: readonly TowerRenderItem[],
    cellSize: number
  ): void {
    for (const tower of towers) {
      this.drawTower(context, tower, cellSize);
    }
  }

  renderEnemies(
    context: CanvasRenderingContext2D,
    enemies: readonly EnemyRenderItem[],
    cellSize: number
  ): void {
    for (const enemy of enemies) {
      this.drawEnemy(context, enemy, cellSize);
    }
  }

  renderProjectiles(
    context: CanvasRenderingContext2D,
    projectiles: readonly ProjectileRenderItem[]
  ): void {
    for (const projectile of projectiles) {
      this.drawProjectile(context, projectile);
    }
  }

  private drawTower(
    context: CanvasRenderingContext2D,
    tower: TowerRenderItem,
    cellSize: number
  ): void {
    const radius = cellSize * 0.32;

    context.save();

    if (tower.selected && tower.range !== undefined) {
      context.beginPath();
      context.arc(tower.x, tower.y, tower.range, 0, Math.PI * 2);
      context.fillStyle = 'rgba(83, 216, 251, 0.09)';
      context.fill();
      context.strokeStyle = 'rgba(83, 216, 251, 0.45)';
      context.lineWidth = 1.5;
      context.stroke();
    }

    context.fillStyle = '#172331';
    context.strokeStyle = TOWER_COLORS[tower.type];
    context.lineWidth = 3;

    context.beginPath();
    context.arc(tower.x, tower.y, radius, 0, Math.PI * 2);
    context.fill();
    context.stroke();

    context.fillStyle = TOWER_COLORS[tower.type];
    context.beginPath();
    context.arc(tower.x, tower.y, radius * 0.42, 0, Math.PI * 2);
    context.fill();

    if (tower.level !== undefined && tower.level > 1) {
      context.fillStyle = '#f4d35e';
      context.font = 'bold 10px sans-serif';
      context.textAlign = 'center';
      context.fillText(String(tower.level), tower.x, tower.y + radius + 12);
    }

    context.restore();
  }

  private drawEnemy(
    context: CanvasRenderingContext2D,
    enemy: EnemyRenderItem,
    cellSize: number
  ): void {
    const radius = cellSize * (enemy.flying ? 0.22 : 0.27);
    const color = this.enemyColor(enemy.type);

    context.save();

    if (enemy.flying) {
      context.setLineDash([3, 3]);
      context.strokeStyle = 'rgba(255,255,255,0.55)';
      context.beginPath();
      context.arc(enemy.x, enemy.y, radius * 1.5, 0, Math.PI * 2);
      context.stroke();
      context.setLineDash([]);
    }

    context.fillStyle = color;
    context.strokeStyle = '#f3f6fa';
    context.lineWidth = 1.5;

    context.beginPath();
    context.arc(enemy.x, enemy.y, radius, 0, Math.PI * 2);
    context.fill();
    context.stroke();

    if (enemy.shield !== undefined && enemy.shield > 0) {
      context.beginPath();
      context.arc(enemy.x, enemy.y, radius * 1.35, 0, Math.PI * 2);
      context.strokeStyle = '#6bdcff';
      context.lineWidth = 2;
      context.stroke();
    }

    context.restore();
  }

  private drawProjectile(
    context: CanvasRenderingContext2D,
    projectile: ProjectileRenderItem
  ): void {
    const radius = projectile.radius ?? 4;

    context.save();
    context.fillStyle = projectile.color ?? '#f4d35e';
    context.shadowColor = projectile.color ?? '#f4d35e';
    context.shadowBlur = 12;

    context.beginPath();
    context.arc(projectile.x, projectile.y, radius, 0, Math.PI * 2);
    context.fill();

    if (
      projectile.targetX !== undefined &&
      projectile.targetY !== undefined
    ) {
      context.globalAlpha = 0.25;
      context.strokeStyle = projectile.color ?? '#f4d35e';
      context.beginPath();
      context.moveTo(projectile.x, projectile.y);
      context.lineTo(projectile.targetX, projectile.targetY);
      context.stroke();
    }

    context.restore();
  }

  private enemyColor(type: string): string {
    const colors: Record<string, string> = {
      swarmer: '#f16f79',
      shielded_brute: '#e9a45b',
      phase_stalker: '#ad8cff',
      emp_disruptor: '#65d7d2',
      siege_crawler: '#d77c56',
      healer_drone: '#6fe0a0',
      flying_interceptor: '#e6d66a',
      sector_boss: '#ff426d'
    };

    return colors[type] ?? '#e67e8c';
  }
}
EOF

# --------------------------------------------------
# Effects Renderer
# --------------------------------------------------
cat > src/render/EffectsRenderer.ts <<'EOF'
import type {
  HealthBarRenderItem,
  ParticleRenderItem,
  ShieldRenderItem
} from './RenderTypes';

export class EffectsRenderer {
  renderParticles(
    context: CanvasRenderingContext2D,
    particles: readonly ParticleRenderItem[]
  ): void {
    for (const particle of particles) {
      context.save();
      context.globalAlpha = Math.max(0, Math.min(1, particle.alpha));
      context.fillStyle = particle.color;
      context.translate(particle.x, particle.y);
      context.rotate(particle.rotation ?? 0);

      context.beginPath();
      context.arc(0, 0, Math.max(0, particle.radius), 0, Math.PI * 2);
      context.fill();
      context.restore();
    }
  }

  renderShields(
    context: CanvasRenderingContext2D,
    shields: readonly ShieldRenderItem[]
  ): void {
    for (const shield of shields) {
      context.save();
      context.globalAlpha = Math.max(0, Math.min(1, shield.alpha));
      context.strokeStyle = shield.color ?? '#65dfff';
      context.fillStyle = 'rgba(101, 223, 255, 0.07)';
      context.lineWidth = 2;

      context.beginPath();
      context.arc(shield.x, shield.y, shield.radius, 0, Math.PI * 2);
      context.fill();
      context.stroke();
      context.restore();
    }
  }

  renderHealthBars(
    context: CanvasRenderingContext2D,
    bars: readonly HealthBarRenderItem[]
  ): void {
    for (const bar of bars) {
      const ratio = bar.maxHealth > 0
        ? Math.max(0, Math.min(1, bar.health / bar.maxHealth))
        : 0;

      const barHeight = 4;
      const x = bar.x - bar.width / 2;
      const y = bar.y;

      context.save();
      context.fillStyle = 'rgba(0,0,0,0.7)';
      context.fillRect(x, y, bar.width, barHeight);

      context.fillStyle = ratio > 0.5
        ? '#62df9a'
        : ratio > 0.25
          ? '#f0c45c'
          : '#f16f79';

      context.fillRect(x, y, bar.width * ratio, barHeight);

      if (
        bar.shield !== undefined &&
        bar.maxShield !== undefined &&
        bar.maxShield > 0
      ) {
        const shieldRatio = Math.max(
          0,
          Math.min(1, bar.shield / bar.maxShield)
        );

        context.fillStyle = '#68dfff';
        context.fillRect(
          x,
          y - 3,
          bar.width * shieldRatio,
          2
        );
      }

      context.restore();
    }
  }
}
EOF

# --------------------------------------------------
# Minimap Renderer
# --------------------------------------------------
cat > src/render/MinimapRenderer.ts <<'EOF'
import type {
  EnemyRenderItem,
  MapRenderData,
  TowerRenderItem
} from './RenderTypes';

export class MinimapRenderer {
  render(
    context: CanvasRenderingContext2D,
    map: MapRenderData,
    towers: readonly TowerRenderItem[],
    enemies: readonly EnemyRenderItem[],
    x: number,
    y: number,
    width: number,
    height: number
  ): void {
    if (map.width <= 0 || map.height <= 0 || width <= 0 || height <= 0) {
      return;
    }

    context.save();

    context.fillStyle = 'rgba(7, 14, 24, 0.9)';
    context.fillRect(x, y, width, height);

    const scaleX = width / map.width;
    const scaleY = height / map.height;

    for (const cell of map.cells) {
      context.fillStyle = this.terrainColor(cell.terrain);
      context.fillRect(
        x + cell.x * scaleX,
        y + cell.y * scaleY,
        Math.max(1, scaleX),
        Math.max(1, scaleY)
      );
    }

    for (const tower of towers) {
      context.fillStyle = '#65dfff';
      context.fillRect(
        x + (tower.x / map.cellSize) * scaleX - 1,
        y + (tower.y / map.cellSize) * scaleY - 1,
        3,
        3
      );
    }

    for (const enemy of enemies) {
      context.fillStyle = '#ff617a';
      context.beginPath();
      context.arc(
        x + (enemy.x / map.cellSize) * scaleX,
        y + (enemy.y / map.cellSize) * scaleY,
        2,
        0,
        Math.PI * 2
      );
      context.fill();
    }

    context.strokeStyle = '#8bdff0';
    context.lineWidth = 1.5;
    context.strokeRect(x, y, width, height);

    context.restore();
  }

  private terrainColor(terrain: string): string {
    const colors: Record<string, string> = {
      grass: '#355348',
      rock: '#626b78',
      water: '#245d7d',
      lava: '#9c4939',
      sand: '#8b7952',
      metal: '#52616d',
      void: '#151d2a'
    };

    return colors[terrain] ?? '#263747';
  }
}
EOF

# --------------------------------------------------
# Procedural Audio
# --------------------------------------------------
cat > src/audio/SoundSynthesizer.ts <<'EOF'
export type SoundWaveform = OscillatorType;

export class SoundSynthesizer {
  private audioContext: AudioContext | null = null;
  private masterGain: GainNode | null = null;
  private masterVolume = 0.35;
  private muted = false;

  async unlock(): Promise<void> {
    if (typeof window === 'undefined') {
      return;
    }

    if (this.audioContext === null) {
      this.audioContext = new AudioContext();
      this.masterGain = this.audioContext.createGain();
      this.masterGain.gain.value = this.masterVolume;
      this.masterGain.connect(this.audioContext.destination);
    }

    if (this.audioContext.state === 'suspended') {
      await this.audioContext.resume();
    }
  }

  setVolume(volume: number): void {
    this.masterVolume = Math.max(0, Math.min(1, volume));

    if (this.masterGain !== null) {
      this.masterGain.gain.setTargetAtTime(
        this.muted ? 0 : this.masterVolume,
        this.audioContext?.currentTime ?? 0,
        0.03
      );
    }
  }

  setMuted(muted: boolean): void {
    this.muted = muted;

    if (this.masterGain !== null) {
      this.masterGain.gain.setTargetAtTime(
        muted ? 0 : this.masterVolume,
        this.audioContext?.currentTime ?? 0,
        0.03
      );
    }
  }

  get isMuted(): boolean {
    return this.muted;
  }

  playBuild(): void {
    this.playTone(520, 0.12, 'sine', 0.2, 760);
    this.playTone(780, 0.09, 'triangle', 0.1, 980, 0.04);
  }

  playShoot(): void {
    this.playTone(180, 0.07, 'square', 0.08, 90);
  }

  playHit(): void {
    this.playTone(130, 0.1, 'sawtooth', 0.12, 65);
  }

  playExplosion(): void {
    this.playTone(95, 0.35, 'sawtooth', 0.2, 28);
    this.playTone(55, 0.28, 'triangle', 0.15, 22, 0.03);
  }

  playWaveStart(): void {
    this.playTone(330, 0.18, 'sine', 0.16, 440);
    this.playTone(440, 0.2, 'sine', 0.16, 660, 0.16);
    this.playTone(660, 0.25, 'triangle', 0.14, 880, 0.32);
  }

  playVictory(): void {
    this.playTone(440, 0.18, 'sine', 0.16, 550);
    this.playTone(550, 0.18, 'sine', 0.16, 660, 0.18);
    this.playTone(660, 0.35, 'triangle', 0.18, 880, 0.36);
  }

  playDefeat(): void {
    this.playTone(300, 0.25, 'triangle', 0.17, 220);
    this.playTone(220, 0.35, 'sawtooth', 0.12, 110, 0.24);
  }

  dispose(): void {
    if (this.audioContext !== null) {
      void this.audioContext.close();
      this.audioContext = null;
      this.masterGain = null;
    }
  }

  private playTone(
    startFrequency: number,
    duration: number,
    waveform: SoundWaveform,
    volume: number,
    endFrequency: number,
    delay = 0
  ): void {
    if (
      this.audioContext === null ||
      this.masterGain === null ||
      this.muted
    ) {
      return;
    }

    const startTime = this.audioContext.currentTime + delay;
    const endTime = startTime + duration;

    const oscillator = this.audioContext.createOscillator();
    const gain = this.audioContext.createGain();

    oscillator.type = waveform;
    oscillator.frequency.setValueAtTime(startFrequency, startTime);
    oscillator.frequency.exponentialRampToValueAtTime(
      Math.max(1, endFrequency),
      endTime
    );

    gain.gain.setValueAtTime(0.0001, startTime);
    gain.gain.exponentialRampToValueAtTime(
      Math.max(0.0002, volume),
      startTime + Math.min(0.02, duration / 4)
    );
    gain.gain.exponentialRampToValueAtTime(0.0001, endTime);

    oscillator.connect(gain);
    gain.connect(this.masterGain);

    oscillator.start(startTime);
    oscillator.stop(endTime + 0.02);
  }
}
EOF

echo ""
echo "Phase 4 files created successfully."
echo "Running TypeScript checks..."
npm run typecheck
echo ""
echo "Running production build..."
npm run build
echo ""
echo "Phase 4 completed."
