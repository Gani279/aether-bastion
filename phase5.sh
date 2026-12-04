
#!/bin/bash
set -e

mkdir -p src/ui

# --------------------------------------------------
# HUD Controller
# --------------------------------------------------
cat > src/ui/HUDController.ts <<'EOF'
export interface HUDValues {
  readonly credits: number;
  readonly wave: number;
  readonly coreHealth: number;
  readonly maxCoreHealth: number;
  readonly enemies: number;
  readonly phase: string;
  readonly speed: number;
  readonly paused: boolean;
}

export class HUDController {
  private readonly root: HTMLElement;

  constructor(root: HTMLElement) {
    this.root = root;
  }

  render(values: HUDValues): void {
    this.root.innerHTML = `
      <div class="hud-brand">
        <span class="brand-icon">✦</span>
        <div>
          <strong>AETHER BASTION</strong>
          <small>SECTOR DEFENSE COMMAND</small>
        </div>
      </div>
      <div class="hud-stats">
        <div class="stat">
          <small>AETHER</small>
          <strong class="credit-value">${Math.floor(values.credits)}</strong>
        </div>
        <div class="stat">
          <small>WAVE</small>
          <strong>${values.wave}/25</strong>
        </div>
        <div class="stat">
          <small>HOSTILES</small>
          <strong>${values.enemies}</strong>
        </div>
        <div class="stat core-stat">
          <small>CORE INTEGRITY</small>
          <strong>${Math.max(0, Math.ceil(values.coreHealth))}/${values.maxCoreHealth}</strong>
          <div class="core-bar">
            <span style="width:${Math.max(0, values.coreHealth / values.maxCoreHealth * 100)}%"></span>
          </div>
        </div>
      </div>
      <div class="hud-status">
        <span class="status-dot"></span>
        ${values.phase.toUpperCase()}
      </div>
    `;
  }
}
EOF

# --------------------------------------------------
# Build Menu
# --------------------------------------------------
cat > src/ui/BuildMenu.ts <<'EOF'
export type BuildTowerType =
  | 'kinetic'
  | 'cryo'
  | 'tesla'
  | 'railgun'
  | 'mortar'
  | 'shield';

export interface BuildOption {
  readonly type: BuildTowerType;
  readonly name: string;
  readonly cost: number;
  readonly description: string;
  readonly color: string;
}

export const BUILD_OPTIONS: readonly BuildOption[] = [
  { type: 'kinetic', name: 'Kinetic Cannon', cost: 80, description: 'Reliable rapid-fire defense', color: '#e8edf2' },
  { type: 'cryo', name: 'Cryo Emitter', cost: 110, description: 'Slows approaching enemies', color: '#6bdcff' },
  { type: 'tesla', name: 'Tesla Arc', cost: 140, description: 'Chains electrical damage', color: '#c28cff' },
  { type: 'railgun', name: 'Railgun', cost: 180, description: 'High damage, long range', color: '#ffb45e' },
  { type: 'mortar', name: 'Mortar', cost: 160, description: 'Heavy explosive attacks', color: '#f07855' },
  { type: 'shield', name: 'Shield Generator', cost: 130, description: 'Protects nearby structures', color: '#5de0b1' }
];

export class BuildMenu {
  private readonly root: HTMLElement;
  private readonly onSelect: (type: BuildTowerType) => void;

  constructor(
    root: HTMLElement,
    onSelect: (type: BuildTowerType) => void
  ) {
    this.root = root;
    this.onSelect = onSelect;
    this.render();
  }

  render(): void {
    this.root.innerHTML = `
      <div class="panel-heading">
        <div>
          <small>CONSTRUCTION</small>
          <h3>Build Defense</h3>
        </div>
        <span class="panel-symbol">⌘</span>
      </div>
      <div class="build-list">
        ${BUILD_OPTIONS.map((option) => `
          <button class="build-option" data-tower="${option.type}">
            <span class="tower-symbol" style="--tower-color:${option.color}">◆</span>
            <span class="tower-info">
              <strong>${option.name}</strong>
              <small>${option.description}</small>
            </span>
            <span class="tower-cost">${option.cost} ✦</span>
          </button>
        `).join('')}
      </div>
      <p class="panel-hint">Select a tower, then click an empty tile.</p>
    `;

    this.root.querySelectorAll<HTMLButtonElement>('[data-tower]').forEach((button) => {
      button.addEventListener('click', () => {
        const type = button.dataset.tower;
        if (type !== undefined) {
          this.onSelect(type as BuildTowerType);
        }
      });
    });
  }

  setSelected(type: BuildTowerType | null): void {
    this.root.querySelectorAll<HTMLButtonElement>('[data-tower]').forEach((button) => {
      button.classList.toggle('selected', button.dataset.tower === type);
    });
  }
}
EOF

# --------------------------------------------------
# Tech Tree Modal
# --------------------------------------------------
cat > src/ui/TechTreeModal.ts <<'EOF'
export class TechTreeModal {
  private readonly root: HTMLElement;
  private readonly onClose: () => void;
  private unlocked = new Set<string>();

  constructor(root: HTMLElement, onClose: () => void) {
    this.root = root;
    this.onClose = onClose;
  }

  open(): void {
    this.root.classList.remove('hidden');
    this.render();
  }

  close(): void {
    this.root.classList.add('hidden');
    this.onClose();
  }

  isUnlocked(id: string): boolean {
    return this.unlocked.has(id);
  }

  private render(): void {
    const upgrades = [
      { id: 'damage', name: 'Enhanced Ballistics', description: 'Increase tower damage by 15%', cost: 180 },
      { id: 'range', name: 'Targeting Optics', description: 'Increase tower range by 12%', cost: 150 },
      { id: 'income', name: 'Aether Extraction', description: 'Earn 5 additional credits per wave', cost: 200 },
      { id: 'core', name: 'Core Reinforcement', description: 'Restore 100 core integrity', cost: 160 }
    ];

    this.root.innerHTML = `
      <div class="modal-card">
        <div class="modal-header">
          <div>
            <small>RESEARCH NETWORK</small>
            <h2>Technology Matrix</h2>
          </div>
          <button class="icon-button" data-close aria-label="Close">×</button>
        </div>
        <div class="research-grid">
          ${upgrades.map((upgrade) => {
            const unlocked = this.unlocked.has(upgrade.id);
            return `
              <article class="research-card ${unlocked ? 'unlocked' : ''}">
                <span class="research-icon">✧</span>
                <h3>${upgrade.name}</h3>
                <p>${upgrade.description}</p>
                <button data-research="${upgrade.id}" ${unlocked ? 'disabled' : ''}>
                  ${unlocked ? 'RESEARCHED' : `RESEARCH · ${upgrade.cost} ✦`}
                </button>
              </article>
            `;
          }).join('')}
        </div>
        <p class="panel-hint">Research upgrades apply immediately to this run.</p>
      </div>
    `;

    this.root.querySelector('[data-close]')?.addEventListener('click', () => this.close());

    this.root.querySelectorAll<HTMLButtonElement>('[data-research]').forEach((button) => {
      button.addEventListener('click', () => {
        const id = button.dataset.research;
        if (id !== undefined) {
          this.onResearch?.(id);
        }
      });
    });
  }

  private onResearch: ((id: string) => void) | null = null;

  setResearchHandler(handler: (id: string) => void): void {
    this.onResearch = handler;
  }

  refresh(): void {
    if (!this.root.classList.contains('hidden')) {
      this.render();
    }
  }

  markUnlocked(id: string): void {
    this.unlocked.add(id);
    this.refresh();
  }
}
EOF

# --------------------------------------------------
# Summary Screen
# --------------------------------------------------
cat > src/ui/SummaryScreen.ts <<'EOF'
export interface RunSummary {
  readonly victory: boolean;
  readonly wave: number;
  readonly enemiesDefeated: number;
  readonly towersBuilt: number;
  readonly creditsEarned: number;
}

export class SummaryScreen {
  private readonly root: HTMLElement;
  private readonly onRestart: () => void;

  constructor(root: HTMLElement, onRestart: () => void) {
    this.root = root;
    this.onRestart = onRestart;
  }

  show(summary: RunSummary): void {
    this.root.classList.remove('hidden');

    this.root.innerHTML = `
      <div class="summary-card">
        <div class="summary-symbol">${summary.victory ? '✦' : '◈'}</div>
        <small>SECTOR REPORT</small>
        <h1>${summary.victory ? 'SECTOR SECURED' : 'BASTION FALLEN'}</h1>
        <p>${summary.victory
          ? 'All hostile waves have been neutralized.'
          : 'The core has been overwhelmed. The sector is lost.'}</p>
        <div class="summary-stats">
          <div><small>WAVE REACHED</small><strong>${summary.wave}/25</strong></div>
          <div><small>HOSTILES DEFEATED</small><strong>${summary.enemiesDefeated}</strong></div>
          <div><small>TOWERS BUILT</small><strong>${summary.towersBuilt}</strong></div>
          <div><small>CREDITS EARNED</small><strong>${summary.creditsEarned}</strong></div>
        </div>
        <button class="primary-button" data-restart>DEPLOY AGAIN</button>
      </div>
    `;

    this.root.querySelector('[data-restart]')?.addEventListener('click', () => {
      this.root.classList.add('hidden');
      this.onRestart();
    });
  }

  hide(): void {
    this.root.classList.add('hidden');
  }
}
EOF

# --------------------------------------------------
# Main game integration
# --------------------------------------------------
cat > src/main.ts <<'EOF'
import { Camera } from './render/Camera';
import { MapRenderer } from './render/MapRenderer';
import { EntityRenderer } from './render/EntityRenderer';
import { EffectsRenderer } from './render/EffectsRenderer';
import { MinimapRenderer } from './render/MinimapRenderer';
import { SoundSynthesizer } from './audio/SoundSynthesizer';

import type {
  MapRenderData,
  MapRenderCell,
  TerrainVisual,
  TowerRenderItem,
  EnemyRenderItem,
  ProjectileRenderItem,
  ParticleRenderItem,
  ShieldRenderItem,
  HealthBarRenderItem
} from './render/RenderTypes';

import {
  BuildMenu,
  BUILD_OPTIONS
} from './ui/BuildMenu';

import type { BuildTowerType } from './ui/BuildMenu';

import { HUDController } from './ui/HUDController';
import { TechTreeModal } from './ui/TechTreeModal';
import { SummaryScreen } from './ui/SummaryScreen';

/// <reference types="vite/client" />

interface Tower {
  id: number;
  type: BuildTowerType;
  x: number;
  y: number;
  level: number;
  cooldown: number;
}

interface Enemy {
  id: number;
  type: string;
  x: number;
  y: number;
  health: number;
  maxHealth: number;
  speed: number;
  reward: number;
  flying: boolean;
  shield: number;
  maxShield: number;
  slowTimer: number;
}

interface Particle {
  x: number;
  y: number;
  vx: number;
  vy: number;
  life: number;
  maxLife: number;
  color: string;
  radius: number;
}

interface Projectile {
  x: number;
  y: number;
  targetId: number;
  speed: number;
  damage: number;
  color: string;
  splash: number;
}

interface GameState {
  credits: number;
  wave: number;
  coreHealth: number;
  maxCoreHealth: number;
  enemiesDefeated: number;
  creditsEarned: number;
  towersBuilt: number;
  enemies: Enemy[];
  towers: Tower[];
  projectiles: Projectile[];
  particles: Particle[];
  waveActive: boolean;
  spawnRemaining: number;
  spawnTimer: number;
  waveDelay: number;
  paused: boolean;
  speed: number;
  ended: boolean;
  damageBonus: number;
  rangeBonus: number;
  incomeBonus: number;
}

const TILE = 32;
const MAP_WIDTH = 30;
const MAP_HEIGHT = 19;
const CORE_X = 27;
const PATH_Y = 9;

const app = document.querySelector<HTMLElement>('#app') ?? document.body;

app.innerHTML = `
  <div class="game-shell">
    <header class="topbar">
      <div id="hud"></div>
      <div class="top-actions">
        <button id="research-button" class="top-button">✧ RESEARCH</button>
        <button id="sound-button" class="top-button">♫ SOUND</button>
      </div>
    </header>

    <main class="game-layout">
      <section class="battlefield">
        <canvas id="game-canvas" aria-label="Aether Bastion game battlefield"></canvas>
        <div class="canvas-overlay">
          <span class="sector-label">SECTOR 07 · THE OUTER RIM</span>
          <span class="canvas-help">WASD / ARROWS: MOVE CAMERA · SCROLL: ZOOM</span>
        </div>
        <div class="minimap-frame">
          <canvas id="minimap" width="180" height="114"></canvas>
        </div>
      </section>

      <aside class="sidebar">
        <section id="build-menu" class="panel"></section>
        <section class="panel command-panel">
          <div class="panel-heading">
            <div><small>COMMAND</small><h3>Battle Control</h3></div>
          </div>
          <button id="wave-button" class="primary-button">▶ INITIATE WAVE 1</button>
          <div class="speed-row">
            <button data-speed="1" class="speed-button active">1×</button>
            <button data-speed="2" class="speed-button">2×</button>
            <button data-speed="3" class="speed-button">3×</button>
            <button id="pause-button" class="speed-button">Ⅱ</button>
          </div>
          <button id="upgrade-button" class="secondary-button">⬆ UPGRADE SELECTED TOWER</button>
          <button id="sell-button" class="secondary-button">↗ SELL SELECTED TOWER</button>
        </section>
        <section class="panel selection-panel">
          <div class="panel-heading">
            <div><small>TACTICAL DATA</small><h3>Selection</h3></div>
          </div>
          <div id="selection-info" class="selection-info">
            Select a tower or an empty tile to begin construction.
          </div>
        </section>
        <div class="sidebar-footer">
          <span class="status-dot"></span>
          SYSTEMS ONLINE
          <span>BUILD 0.5.0</span>
        </div>
      </aside>
    </main>

    <div id="tech-modal" class="modal hidden"></div>
    <div id="summary-modal" class="summary-overlay hidden"></div>
    <div id="toast" class="toast"></div>
  </div>
`;

const style = document.createElement('style');
style.textContent = `
@import url('https://fonts.googleapis.com/css2?family=Orbitron:wght@400;500;600;700;800&family=Rajdhani:wght@400;500;600;700&display=swap');

:root {
  color-scheme: dark;
  font-family: 'Rajdhani', sans-serif;
  background: #080e17;
  color: #e5f0f7;
  font-synthesis: none;
}
* { box-sizing: border-box; }
body { margin: 0; min-width: 320px; min-height: 100vh; background: #080e17; }
button { font: inherit; cursor: pointer; }
.game-shell { min-height: 100vh; display: flex; flex-direction: column; background: radial-gradient(ellipse at 45% 30%, #142436 0%, #080e17 75%); }
.topbar { min-height: 82px; padding: 12px 22px; display: flex; align-items: center; justify-content: space-between; gap: 20px; border-bottom: 1px solid #263c50; background: rgba(10,18,29,.96); }
#hud { flex: 1; }
.hud-brand { display: flex; align-items: center; gap: 12px; }
.brand-icon { color: #65dfff; font-size: 31px; text-shadow: 0 0 15px #65dfff; }
.hud-brand strong { display: block; font: 700 15px Orbitron,sans-serif; letter-spacing: 2px; }
.hud-brand small,.stat small,.hud-status,.panel-heading small,.canvas-overlay,.panel-hint,.sidebar-footer,.modal-header small,.summary-card>small,.summary-stats small { color: #819bad; font-size: 10px; letter-spacing: 1.5px; }
.hud-stats { display: flex; align-items: center; gap: clamp(12px,3vw,38px); margin-left: 30px; }
.stat { min-width: 65px; }
.stat small { display: block; }
.stat strong { display: block; font: 700 19px Orbitron,sans-serif; margin-top: 4px; }
.credit-value { color: #65e6c2; }
.core-stat { min-width: 130px; }
.core-bar { height: 4px; margin-top: 5px; background: #283c4d; border-radius: 4px; overflow: hidden; }
.core-bar span { display: block; height: 100%; background: #65e6c2; transition: width .2s; }
.hud-status { white-space: nowrap; }
.status-dot { display: inline-block; width: 7px; height: 7px; border-radius: 50%; background: #65e6c2; box-shadow: 0 0 8px #65e6c2; margin-right: 6px; }
.top-actions { display: flex; gap: 8px; }
.top-button,.secondary-button,.speed-button { border: 1px solid #30495c; background: #142334; color: #b9d0df; padding: 9px 12px; border-radius: 5px; font: 600 11px Orbitron,sans-serif; }
.top-button:hover,.secondary-button:hover,.speed-button:hover { border-color: #65dfff; color: #65dfff; }
.game-layout { flex: 1; display: grid; grid-template-columns: minmax(0,1fr) 330px; min-height: 0; }
.battlefield { position: relative; min-height: 650px; overflow: hidden; background: #0b1520; border-right: 1px solid #263c50; }
#game-canvas { display: block; width: 100%; height: 100%; min-height: 650px; touch-action: none; }
.canvas-overlay { position: absolute; top: 15px; left: 17px; right: 17px; display: flex; justify-content: space-between; pointer-events: none; text-shadow: 0 1px 5px #000; }
.sector-label { color: #8ec6d7; }
.minimap-frame { position: absolute; right: 15px; bottom: 15px; padding: 5px; border: 1px solid #45677c; background: rgba(7,14,24,.85); }
#minimap { display: block; width: 180px; height: 114px; }
.sidebar { padding: 16px; background: rgba(11,20,32,.97); display: flex; flex-direction: column; gap: 14px; }
.panel { border: 1px solid #2a4053; border-radius: 7px; background: linear-gradient(145deg,rgba(23,39,55,.9),rgba(12,24,37,.95)); padding: 14px; }
.panel-heading { display: flex; align-items: center; justify-content: space-between; margin-bottom: 13px; }
.panel-heading h3 { margin: 3px 0 0; font: 600 15px Orbitron,sans-serif; }
.panel-symbol { color: #65dfff; font-size: 23px; }
.build-list { display: flex; flex-direction: column; gap: 6px; }
.build-option { width: 100%; display: flex; align-items: center; gap: 9px; text-align: left; border: 1px solid #2b4052; background: rgba(8,17,27,.5); color: #e3edf4; padding: 9px; border-radius: 5px; }
.build-option:hover,.build-option.selected { border-color: #65dfff; background: rgba(47,102,125,.2); }
.tower-symbol { color: var(--tower-color); font-size: 19px; text-shadow: 0 0 8px var(--tower-color); }
.tower-info { flex: 1; min-width: 0; }
.tower-info strong,.tower-info small { display: block; }
.tower-info strong { font-size: 13px; }
.tower-info small { color: #8299aa; font-size: 11px; }
.tower-cost { color: #65e6c2; font: 600 11px Orbitron,sans-serif; white-space: nowrap; }
.panel-hint { margin: 11px 0 0; line-height: 1.5; letter-spacing: .5px; }
.primary-button { width: 100%; border: 1px solid #4aaec2; color: #06131b; background: linear-gradient(100deg,#65dfff,#65e6c2); padding: 12px; border-radius: 5px; font: 700 11px Orbitron,sans-serif; letter-spacing: .6px; }
.primary-button:hover { filter: brightness(1.12); }
.speed-row { display: grid; grid-template-columns: repeat(4,1fr); gap: 6px; margin: 10px 0; }
.speed-button { padding: 8px 5px; }
.speed-button.active { background: #1d6476; border-color: #65dfff; color: #fff; }
.secondary-button { width: 100%; margin-top: 7px; }
.selection-info { color: #9bb0bf; font-size: 13px; line-height: 1.5; min-height: 48px; }
.sidebar-footer { margin-top: auto; display: flex; align-items: center; padding: 8px 2px; }
.sidebar-footer span:last-child { margin-left: auto; }
.modal,.summary-overlay { position: fixed; inset: 0; z-index: 10; display: grid; place-items: center; padding: 20px; background: rgba(2,7,13,.82); backdrop-filter: blur(8px); }
.hidden { display: none !important; }
.modal-card,.summary-card { width: min(620px,100%); padding: 25px; border: 1px solid #41647c; border-radius: 10px; background: #101e2c; box-shadow: 0 20px 90px #000a; }
.modal-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
.modal-header h2,.summary-card h1 { margin: 5px 0; font: 700 21px Orbitron,sans-serif; }
.icon-button { color: #d9edf6; background: transparent; border: 1px solid #40576b; border-radius: 5px; font-size: 24px; width: 36px; height: 36px; }
.research-grid { display: grid; grid-template-columns: repeat(2,1fr); gap: 10px; }
.research-card { border: 1px solid #2b465b; border-radius: 6px; padding: 14px; background: #142638; }
.research-card.unlocked { border-color: #65e6c2; }
.research-icon { color: #65dfff; font-size: 22px; }
.research-card h3 { font: 600 12px Orbitron,sans-serif; }
.research-card p { min-height: 34px; color: #9db0bf; font-size: 12px; }
.research-card button { width: 100%; padding: 8px; border: 1px solid #3c6c7d; border-radius: 4px; color: #65dfff; background: #102d3b; font-size: 10px; }
.research-card button:disabled { color: #65e6c2; border-color: #397765; }
.summary-card { text-align: center; width: min(510px,100%); }
.summary-symbol { color: #65dfff; font-size: 46px; text-shadow: 0 0 20px #65dfff; }
.summary-card p { color: #9db0bf; }
.summary-stats { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin: 24px 0; }
.summary-stats div { padding: 13px; background: #172a3b; border: 1px solid #2d4558; border-radius: 5px; }
.summary-stats small,.summary-stats strong { display: block; }
.summary-stats strong { margin-top: 7px; font: 700 19px Orbitron,sans-serif; }
.toast { position: fixed; bottom: 22px; left: 50%; transform: translateX(-50%); z-index: 20; padding: 10px 18px; border: 1px solid #4c8294; border-radius: 5px; color: #d9f6ff; background: #102b3a; opacity: 0; pointer-events: none; transition: opacity .2s; }
.toast.visible { opacity: 1; }
@media(max-width:900px) {
  .game-layout { grid-template-columns: 1fr; }
  .battlefield { min-height: 520px; }
  #game-canvas { min-height: 520px; }
  .sidebar { display: grid; grid-template-columns: repeat(2,minmax(0,1fr)); }
  .sidebar-footer { grid-column: 1/-1; }
  .topbar { flex-wrap: wrap; }
  .hud-stats { margin-left: 0; }
}
@media(max-width:560px) {
  .topbar { padding: 10px; }
  .hud-stats { width: 100%; justify-content: space-between; gap: 7px; }
  .stat strong { font-size: 14px; }
  .top-actions { width: 100%; }
  .top-button { flex: 1; }
  .sidebar { display: flex; }
  .canvas-help { display: none; }
  .research-grid { grid-template-columns: 1fr; }
}
`;
document.head.append(style);

const canvas = document.querySelector<HTMLCanvasElement>('#game-canvas');
const minimapCanvas = document.querySelector<HTMLCanvasElement>('#minimap');

if (canvas === null || minimapCanvas === null) {
  throw new Error('Game canvas elements could not be initialized.');
}

const context = canvas.getContext('2d');
const minimapContext = minimapCanvas.getContext('2d');

if (context === null || minimapContext === null) {
  throw new Error('Canvas rendering is not supported by this browser.');
}

const hudRoot = document.querySelector<HTMLElement>('#hud');
const buildRoot = document.querySelector<HTMLElement>('#build-menu');
const selectionRoot = document.querySelector<HTMLElement>('#selection-info');
const techRoot = document.querySelector<HTMLElement>('#tech-modal');
const summaryRoot = document.querySelector<HTMLElement>('#summary-modal');
const toastRoot = document.querySelector<HTMLElement>('#toast');

if (
  hudRoot === null ||
  buildRoot === null ||
  selectionRoot === null ||
  techRoot === null ||
  summaryRoot === null ||
  toastRoot === null
) {
  throw new Error('Game interface could not be initialized.');
}

const hud = new HUDController(hudRoot);
const camera = new Camera();
const mapRenderer = new MapRenderer();
const entityRenderer = new EntityRenderer();
const effectsRenderer = new EffectsRenderer();
const minimapRenderer = new MinimapRenderer();
const audio = new SoundSynthesizer();

let state: GameState;
let selectedBuild: BuildTowerType | null = null;
let selectedTowerId: number | null = null;
let nextEntityId = 1;
let lastFrame = 0;
let animationId = 0;
let toastTimer = 0;
let lastHudUpdate = 0;

const buildMenu = new BuildMenu(buildRoot, (type) => {
  selectedBuild = type;
  selectedTowerId = null;
  buildMenu.setSelected(type);
  showToast(`${BUILD_OPTIONS.find((option) => option.type === type)?.name ?? 'Tower'} selected. Choose an empty tile.`);
  updateSelection();
});

const summary = new SummaryScreen(summaryRoot, restartGame);

const techTree = new TechTreeModal(techRoot, () => {
  updateSelection();
});

techTree.setResearchHandler((id) => {
  const costs: Record<string, number> = {
    damage: 180,
    range: 150,
    income: 200,
    core: 160
  };

  const cost = costs[id] ?? 0;
  if (state.credits < cost) {
    showToast('Insufficient Aether credits.');
    return;
  }

  if (techTree.isUnlocked(id)) {
    return;
  }

  state.credits -= cost;
  techTree.markUnlocked(id);

  if (id === 'damage') state.damageBonus += 0.15;
  if (id === 'range') state.rangeBonus += 0.12;
  if (id === 'income') state.incomeBonus += 5;
  if (id === 'core') state.coreHealth = Math.min(state.maxCoreHealth, state.coreHealth + 100);

  audio.playBuild();
  showToast('Research completed.');
  updateHud();
});

function createMap(): MapRenderData {
  const cells: MapRenderCell[] = [];

  for (let y = 0; y < MAP_HEIGHT; y += 1) {
    for (let x = 0; x < MAP_WIDTH; x += 1) {
      let terrain: TerrainVisual = 'grass';

      if ((x * 7 + y * 13) % 19 === 0) terrain = 'rock';
      if ((x * 11 + y * 5) % 37 === 0) terrain = 'sand';
      if (y === PATH_Y || y === PATH_Y - 1) terrain = 'metal';
      if (x === 1 && y === PATH_Y) terrain = 'void';

      const cell: MapRenderCell = {
        x,
        y,
        terrain,
        ...(x === 1 && y === PATH_Y ? { structure: 'portal' as const } : {}),
        ...(x === CORE_X && y === PATH_Y ? { structure: 'core' as const } : {}),
        ...(x > 3 && x < CORE_X - 2 && y !== PATH_Y && (x * 3 + y * 7) % 31 === 0
          ? { resourceAmount: 1 }
          : {})
      };

      cells.push(cell);
    }
  }

  return {
    width: MAP_WIDTH,
    height: MAP_HEIGHT,
    cellSize: TILE,
    cells
  };
}

const map = createMap();

function newGameState(): GameState {
  return {
    credits: 500,
    wave: 0,
    coreHealth: 1000,
    maxCoreHealth: 1000,
    enemiesDefeated: 0,
    creditsEarned: 500,
    towersBuilt: 0,
    enemies: [],
    towers: [],
    projectiles: [],
    particles: [],
    waveActive: false,
    spawnRemaining: 0,
    spawnTimer: 0,
    waveDelay: 0,
    paused: false,
    speed: 1,
    ended: false,
    damageBonus: 0,
    rangeBonus: 0,
    incomeBonus: 0
  };
}

state = newGameState();

function resizeCanvas(): void {
  const rect = canvas.getBoundingClientRect();
  const ratio = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = Math.max(1, Math.floor(rect.width * ratio));
  canvas.height = Math.max(1, Math.floor(rect.height * ratio));
  context.setTransform(ratio, 0, 0, ratio, 0, 0);
}

function showToast(message: string): void {
  toastRoot.textContent = message;
  toastRoot.classList.add('visible');
  window.clearTimeout(toastTimer);
  toastTimer = window.setTimeout(() => {
    toastRoot.classList.remove('visible');
  }, 2200);
}

function updateHud(): void {
  hud.render({
    credits: state.credits,
    wave: state.wave,
    coreHealth: state.coreHealth,
    maxCoreHealth: state.maxCoreHealth,
    enemies: state.enemies.length,
    phase: state.ended ? 'Sector ended' : state.waveActive ? 'Combat active' : 'Build phase',
    speed: state.speed,
    paused: state.paused
  });
}

function updateSelection(): void {
  if (selectedTowerId !== null) {
    const tower = state.towers.find((item) => item.id === selectedTowerId);
    if (tower !== undefined) {
      const option = BUILD_OPTIONS.find((item) => item.type === tower.type);
      selectionRoot.textContent = `${option?.name ?? tower.type} · Level ${tower.level}. Upgrade cost: ${Math.floor((option?.cost ?? 80) * tower.level * 0.75)} credits.`;
      return;
    }
  }

  if (selectedBuild !== null) {
    const option = BUILD_OPTIONS.find((item) => item.type === selectedBuild);
    selectionRoot.textContent = `${option?.name ?? 'Tower'} selected. Cost: ${option?.cost ?? 0} credits. Click an empty tile on the battlefield to construct it.`;
    return;
  }

  selectionRoot.textContent = 'Select a tower or choose a defense structure to build.';
}

function getTowerStats(type: BuildTowerType): {
  range: number;
  damage: number;
  cooldown: number;
  color: string;
  splash: number;
} {
  const stats: Record<BuildTowerType, {
    range: number;
    damage: number;
    cooldown: number;
    color: string;
    splash: number;
  }> = {
    kinetic: { range: 145, damage: 16, cooldown: 0.55, color: '#e8edf2', splash: 0 },
    cryo: { range: 125, damage: 7, cooldown: 0.8, color: '#6bdcff', splash: 0 },
    tesla: { range: 135, damage: 22, cooldown: 1.1, color: '#c28cff', splash: 0 },
    railgun: { range: 230, damage: 65, cooldown: 1.8, color: '#ffb45e', splash: 0 },
    mortar: { range: 190, damage: 38, cooldown: 1.6, color: '#f07855', splash: 55 },
    shield: { range: 115, damage: 0, cooldown: 1, color: '#5de0b1', splash: 0 }
  };
  return stats[type];
}

function cellIsBuildable(gridX: number, gridY: number): boolean {
  if (
    gridX < 0 ||
    gridY < 0 ||
    gridX >= MAP_WIDTH ||
    gridY >= MAP_HEIGHT ||
    gridY === PATH_Y ||
    gridY === PATH_Y - 1 ||
    gridX <= 2 ||
    gridX >= CORE_X
  ) {
    return false;
  }

  return !state.towers.some((tower) =>
    Math.floor(tower.x / TILE) === gridX &&
    Math.floor(tower.y / TILE) === gridY
  );
}

function buildTower(type: BuildTowerType, gridX: number, gridY: number): void {
  const option = BUILD_OPTIONS.find((item) => item.type === type);
  if (option === undefined) return;

  if (!cellIsBuildable(gridX, gridY)) {
    showToast('That tile cannot be used for construction.');
    return;
  }

  if (state.credits < option.cost) {
    showToast('Not enough Aether credits.');
    return;
  }

  state.credits -= option.cost;
  state.towers.push({
    id: nextEntityId++,
    type,
    x: gridX * TILE + TILE / 2,
    y: gridY * TILE + TILE / 2,
    level: 1,
    cooldown: 0
  });

  state.towersBuilt += 1;
  selectedTowerId = state.towers[state.towers.length - 1]?.id ?? null;
  selectedBuild = null;
  buildMenu.setSelected(null);
  audio.playBuild();
  showToast(`${option.name} constructed.`);
  updateHud();
  updateSelection();
}

function upgradeSelectedTower(): void {
  const tower = state.towers.find((item) => item.id === selectedTowerId);
  if (tower === undefined) {
    showToast('Select a tower first.');
    return;
  }

  const option = BUILD_OPTIONS.find((item) => item.type === tower.type);
  const cost = Math.floor((option?.cost ?? 80) * tower.level * 0.75);

  if (state.credits < cost) {
    showToast('Insufficient credits for upgrade.');
    return;
  }

  state.credits -= cost;
  tower.level += 1;
  audio.playBuild();
  showToast(`Tower upgraded to level ${tower.level}.`);
  updateHud();
  updateSelection();
}

function sellSelectedTower(): void {
  const index = state.towers.findIndex((item) => item.id === selectedTowerId);
  if (index < 0) {
    showToast('Select a tower first.');
    return;
  }

  const tower = state.towers[index];
  if (tower === undefined) return;

  const option = BUILD_OPTIONS.find((item) => item.type === tower.type);
  const refund = Math.floor((option?.cost ?? 80) * 0.55 * tower.level);

  state.credits += refund;
  state.towers.splice(index, 1);
  selectedTowerId = null;
  showToast(`Tower sold. +${refund} credits.`);
  updateHud();
  updateSelection();
}

function startWave(): void {
  if (state.ended || state.waveActive || state.wave >= 25) return;

  state.wave += 1;
  state.waveActive = true;
  state.spawnRemaining = 5 + state.wave * 2;
  state.spawnTimer = 0;
  state.waveDelay = 0;
  audio.playWaveStart();

  const button = document.querySelector<HTMLButtonElement>('#wave-button');
  if (button !== null) {
    button.textContent = `WAVE ${state.wave} IN PROGRESS`;
  }

  showToast(`Hostile wave ${state.wave} detected.`);
  updateHud();
}

function spawnEnemy(): void {
  const wave = state.wave;
  const roll = Math.random();

  let type = 'swarmer';
  let health = 48 + wave * 12;
  let speed = 34 + Math.min(wave, 15);
  let reward = 12 + Math.floor(wave * 0.8);
  let flying = false;
  let shield = 0;

  if (wave >= 3 && roll > 0.66) {
    type = 'shielded_brute';
    health *= 2.2;
    speed *= 0.55;
    reward *= 2;
    shield = 35 + wave * 5;
  } else if (wave >= 5 && roll > 0.48) {
    type = 'phase_stalker';
    health *= 0.8;
    speed *= 1.55;
    reward *= 1.5;
  } else if (wave >= 7 && roll > 0.35) {
    type = 'emp_disruptor';
    health *= 1.25;
    speed *= 0.85;
    reward *= 1.5;
  } else if (wave >= 9 && roll > 0.25) {
    type = 'siege_crawler';
    health *= 3;
    speed *= 0.4;
    reward *= 2.5;
  } else if (wave >= 11 && roll > 0.17) {
    type = 'healer_drone';
    health *= 0.9;
    speed *= 0.9;
    reward *= 1.8;
    flying = true;
  } else if (wave >= 13 && roll > 0.1) {
    type = 'flying_interceptor';
    health *= 1.2;
    speed *= 1.8;
    reward *= 2;
    flying = true;
  }

  if (wave % 5 === 0 && state.spawnRemaining === 1) {
    type = 'sector_boss';
    health *= 7;
    speed *= 0.5;
    reward *= 8;
    shield += 150;
  }

  state.enemies.push({
    id: nextEntityId++,
    type,
    x: 2 * TILE,
    y: PATH_Y * TILE + TILE / 2 + (Math.random() - 0.5) * 5,
    health,
    maxHealth: health,
    speed,
    reward: Math.floor(reward),
    flying,
    shield,
    maxShield: shield,
    slowTimer: 0
  });
}

function damageEnemy(enemy: Enemy, damage: number): void {
  let remainingDamage = damage;

  if (enemy.shield > 0) {
    const absorbed = Math.min(enemy.shield, remainingDamage);
    enemy.shield -= absorbed;
    remainingDamage -= absorbed;
  }

  enemy.health -= remainingDamage;

  if (enemy.health <= 0) {
    state.credits += enemy.reward;
    state.creditsEarned += enemy.reward;
    state.enemiesDefeated += 1;
    createExplosion(enemy.x, enemy.y, '#ff9a74', 9);
    audio.playHit();
  }
}

function createExplosion(x: number, y: number, color: string, count: number): void {
  for (let index = 0; index < count; index += 1) {
    const angle = Math.random() * Math.PI * 2;
    const speed = 20 + Math.random() * 75;
    state.particles.push({
      x,
      y,
      vx: Math.cos(angle) * speed,
      vy: Math.sin(angle) * speed,
      life: 0.35 + Math.random() * 0.5,
      maxLife: 0.85,
      color,
      radius: 1.5 + Math.random() * 3
    });
  }
}

function fireTower(tower: Tower, target: Enemy): void {
  const stats = getTowerStats(tower.type);
  if (tower.type === 'shield') return;

  const damage = (stats.damage + state.damageBonus * stats.damage) *
    (1 + (tower.level - 1) * 0.45);

  state.projectiles.push({
    x: tower.x,
    y: tower.y,
    targetId: target.id,
    speed: tower.type === 'railgun' ? 650 : 420,
    damage,
    color: stats.color,
    splash: stats.splash
  });

  if (tower.type === 'cryo') {
    target.slowTimer = 1.8;
  }

  if (tower.type === 'tesla') {
    const nearby = state.enemies
      .filter((enemy) => enemy.id !== target.id)
      .filter((enemy) => Math.hypot(enemy.x - target.x, enemy.y - target.y) < 65)
      .slice(0, 2);

    for (const enemy of nearby) {
      damageEnemy(enemy, damage * 0.4);
    }
  }

  if (tower.type === 'mortar') {
    createExplosion(target.x, target.y, '#f07855', 4);
  }

  audio.playShoot();
}

function updateGame(delta: number): void {
  if (state.paused || state.ended) return;

  const dt = delta * state.speed;

  if (state.waveActive) {
    state.spawnTimer -= dt;

    if (state.spawnRemaining > 0 && state.spawnTimer <= 0) {
      spawnEnemy();
      state.spawnRemaining -= 1;
      state.spawnTimer = Math.max(0.35, 1.15 - state.wave * 0.015);
    }
  }

  for (const enemy of state.enemies) {
    if (enemy.slowTimer > 0) {
      enemy.slowTimer -= dt;
    }

    const slowFactor = enemy.slowTimer > 0 ? 0.48 : 1;
    enemy.x += enemy.speed * slowFactor * dt;

    if (enemy.type === 'healer_drone' && Math.random() < dt * 0.7) {
      const ally = state.enemies.find((item) =>
        item.id !== enemy.id &&
        Math.hypot(item.x - enemy.x, item.y - enemy.y) < 85 &&
        item.health < item.maxHealth
      );

      if (ally !== undefined) {
        ally.health = Math.min(ally.maxHealth, ally.health + 8);
      }
    }

    if (enemy.x >= CORE_X * TILE) {
      enemy.health = 0;
      state.coreHealth -= enemy.type === 'sector_boss' ? 110 : 18;
      createExplosion(CORE_X * TILE, enemy.y, '#ff526d', 8);
    }
  }

  state.enemies = state.enemies.filter((enemy) => enemy.health > 0);

  for (const tower of state.towers) {
    tower.cooldown -= dt;

    if (tower.type === 'shield') continue;
    if (tower.cooldown > 0) continue;

    const stats = getTowerStats(tower.type);
    const range = stats.range * (1 + state.rangeBonus) * (1 + (tower.level - 1) * 0.08);

    const target = state.enemies
      .filter((enemy) => Math.hypot(enemy.x - tower.x, enemy.y - tower.y) <= range)
      .sort((a, b) => b.x - a.x)[0];

    if (target !== undefined) {
      fireTower(tower, target);
      tower.cooldown = stats.cooldown / (1 + (tower.level - 1) * 0.12);
    }
  }

  for (const projectile of state.projectiles) {
    const target = state.enemies.find((enemy) => enemy.id === projectile.targetId);

    if (target === undefined) {
      projectile.targetId = -1;
      continue;
    }

    const dx = target.x - projectile.x;
    const dy = target.y - projectile.y;
    const distance = Math.hypot(dx, dy);
    const travel = projectile.speed * dt;

    if (distance <= travel + 5) {
      damageEnemy(target, projectile.damage);

      if (projectile.splash > 0) {
        for (const enemy of state.enemies) {
          if (
            enemy.id !== target.id &&
            Math.hypot(enemy.x - target.x, enemy.y - target.y) <= projectile.splash
          ) {
            damageEnemy(enemy, projectile.damage * 0.55);
          }
        }
      }

      projectile.targetId = -1;
    } else if (distance > 0) {
      projectile.x += (dx / distance) * travel;
      projectile.y += (dy / distance) * travel;
    }
  }

  state.projectiles = state.projectiles.filter((projectile) => projectile.targetId >= 0);

  for (const particle of state.particles) {
    particle.x += particle.vx * dt;
    particle.y += particle.vy * dt;
    particle.vx *= Math.max(0, 1 - dt * 2);
    particle.vy *= Math.max(0, 1 - dt * 2);
    particle.life -= dt;
  }

  state.particles = state.particles.filter((particle) => particle.life > 0);

  if (
    state.waveActive &&
    state.spawnRemaining === 0 &&
    state.enemies.length === 0
  ) {
    state.waveActive = false;
    state.credits += 65 + state.wave * 8 + state.incomeBonus;
    state.creditsEarned += 65 + state.wave * 8 + state.incomeBonus;
    state.coreHealth = Math.min(state.maxCoreHealth, state.coreHealth + 15);
    state.waveDelay = 1.2;

    showToast(`Wave ${state.wave} cleared. Aether reserves replenished.`);
    audio.playVictory();

    if (state.wave >= 25) {
      endGame(true);
    } else {
      const button = document.querySelector<HTMLButtonElement>('#wave-button');
      if (button !== null) button.textContent = `▶ INITIATE WAVE ${state.wave + 1}`;
    }
  }

  if (state.coreHealth <= 0) {
    state.coreHealth = 0;
    endGame(false);
  }
}

function endGame(victory: boolean): void {
  if (state.ended) return;
  state.ended = true;
  state.waveActive = false;
  audio.setMuted(false);

  if (victory) {
    audio.playVictory();
  } else {
    audio.playDefeat();
  }

  summary.show({
    victory,
    wave: state.wave,
    enemiesDefeated: state.enemiesDefeated,
    towersBuilt: state.towersBuilt,
    creditsEarned: state.creditsEarned
  });

  saveGame();
}

function saveGame(): void {
  try {
    localStorage.setItem('aether-bastion-save', JSON.stringify({
      wave: state.wave,
      credits: state.credits,
      coreHealth: state.coreHealth,
      enemiesDefeated: state.enemiesDefeated,
      towersBuilt: state.towersBuilt
    }));
  } catch {
    showToast('Local save unavailable in this browser.');
  }
}

function restartGame(): void {
  state = newGameState();
  nextEntityId = 1;
  selectedBuild = null;
  selectedTowerId = null;
  buildMenu.setSelected(null);
  techTree.close();
  camera.reset();

  const waveButton = document.querySelector<HTMLButtonElement>('#wave-button');
  if (waveButton !== null) waveButton.textContent = '▶ INITIATE WAVE 1';

  updateSelection();
  updateHud();
  showToast('New sector deployment initialized.');
}

function renderGame(): void {
  const rect = canvas.getBoundingClientRect();
  const width = rect.width;
  const height = rect.height;

  context.clearRect(0, 0, width, height);
  context.fillStyle = '#0b1520';
  context.fillRect(0, 0, width, height);

  context.save();
  camera.apply(context, width, height);

  mapRenderer.render(context, map);

  const towers: TowerRenderItem[] = state.towers.map((tower) => {
    const stats = getTowerStats(tower.type);
    return {
      id: String(tower.id),
      x: tower.x,
      y: tower.y,
      type: tower.type,
      range: stats.range * (1 + state.rangeBonus) * (1 + (tower.level - 1) * 0.08),
      level: tower.level,
      selected: tower.id === selectedTowerId
    };
  });

  const enemies: EnemyRenderItem[] = state.enemies.map((enemy) => ({
    id: String(enemy.id),
    x: enemy.x,
    y: enemy.y,
    type: enemy.type,
    health: enemy.health,
    maxHealth: enemy.maxHealth,
    shield: enemy.shield,
    maxShield: enemy.maxShield,
    flying: enemy.flying
  }));

  const projectiles: ProjectileRenderItem[] = state.projectiles.map((projectile) => ({
    x: projectile.x,
    y: projectile.y,
    color: projectile.color,
    radius: 3
  }));

  const particles: ParticleRenderItem[] = state.particles.map((particle) => ({
    x: particle.x,
    y: particle.y,
    radius: particle.radius,
    color: particle.color,
    alpha: Math.max(0, particle.life / particle.maxLife)
  }));

  const shields: ShieldRenderItem[] = state.towers
    .filter((tower) => tower.type === 'shield')
    .map((tower) => ({
      x: tower.x,
      y: tower.y,
      radius: 115,
      alpha: 0.22,
      color: '#5de0b1'
    }));

  const healthBars: HealthBarRenderItem[] = state.enemies.map((enemy) => ({
    x: enemy.x,
    y: enemy.y - 18,
    width: 25,
    health: enemy.health,
    maxHealth: enemy.maxHealth,
    shield: enemy.shield,
    maxShield: enemy.maxShield
  }));

  entityRenderer.renderTowers(context, towers, TILE);
  entityRenderer.renderEnemies(context, enemies, TILE);
  entityRenderer.renderProjectiles(context, projectiles);
  effectsRenderer.renderShields(context, shields);
  effectsRenderer.renderHealthBars(context, healthBars);
  effectsRenderer.renderParticles(context, particles);

  if (selectedBuild !== null) {
    const pointer = pointerWorld;
    if (pointer !== null) {
      const gridX = Math.floor(pointer.x / TILE);
      const gridY = Math.floor(pointer.y / TILE);
      context.fillStyle = cellIsBuildable(gridX, gridY)
        ? 'rgba(101,223,255,.23)'
        : 'rgba(255,80,100,.2)';
      context.fillRect(gridX * TILE, gridY * TILE, TILE, TILE);
    }
  }

  context.restore();

  minimapContext.clearRect(0, 0, minimapCanvas.width, minimapCanvas.height);
  minimapRenderer.render(
    minimapContext,
    map,
    towers,
    enemies,
    0,
    0,
    minimapCanvas.width,
    minimapCanvas.height
  );
}

let pointerWorld: { x: number; y: number } | null = null;

function frame(timestamp: number): void {
  const delta = lastFrame === 0
    ? 0
    : Math.min((timestamp - lastFrame) / 1000, 0.05);

  lastFrame = timestamp;

  updateGame(delta);
  renderGame();

  if (timestamp - lastHudUpdate > 180) {
    updateHud();
    lastHudUpdate = timestamp;
  }

  animationId = requestAnimationFrame(frame);
}

canvas.addEventListener('pointermove', (event) => {
  const rect = canvas.getBoundingClientRect();
  pointerWorld = camera.screenToWorld(
    event.clientX - rect.left,
    event.clientY - rect.top,
    rect.width,
    rect.height
  );
});

canvas.addEventListener('pointerleave', () => {
  pointerWorld = null;
});

canvas.addEventListener('pointerdown', (event) => {
  void audio.unlock();

  const rect = canvas.getBoundingClientRect();
  const world = camera.screenToWorld(
    event.clientX - rect.left,
    event.clientY - rect.top,
    rect.width,
    rect.height
  );

  const gridX = Math.floor(world.x / TILE);
  const gridY = Math.floor(world.y / TILE);

  const existingTower = state.towers.find((tower) =>
    Math.floor(tower.x / TILE) === gridX &&
    Math.floor(tower.y / TILE) === gridY
  );

  if (existingTower !== undefined) {
    selectedTowerId = existingTower.id;
    selectedBuild = null;
    buildMenu.setSelected(null);
    updateSelection();
    return;
  }

  if (selectedBuild !== null) {
    buildTower(selectedBuild, gridX, gridY);
  } else {
    selectedTowerId = null;
    updateSelection();
  }
});

canvas.addEventListener('wheel', (event) => {
  event.preventDefault();
  const rect = canvas.getBoundingClientRect();
  camera.zoomAt(
    event.clientX - rect.left,
    event.clientY - rect.top,
    event.deltaY < 0 ? 1.1 : 0.9,
    rect.width,
    rect.height
  );
}, { passive: false });

let dragging = false;
let lastPointerX = 0;
let lastPointerY = 0;

canvas.addEventListener('pointerdown', (event) => {
  if (event.button === 1 || event.shiftKey) {
    dragging = true;
    lastPointerX = event.clientX;
    lastPointerY = event.clientY;
    canvas.setPointerCapture(event.pointerId);
  }
});

canvas.addEventListener('pointermove', (event) => {
  if (!dragging) return;

  camera.move(
    -(event.clientX - lastPointerX) / camera.zoom,
    -(event.clientY - lastPointerY) / camera.zoom
  );

  lastPointerX = event.clientX;
  lastPointerY = event.clientY;
});

canvas.addEventListener('pointerup', () => {
  dragging = false;
});

canvas.addEventListener('pointercancel', () => {
  dragging = false;
});

window.addEventListener('keydown', (event) => {
  if (event.target instanceof HTMLInputElement) return;

  const step = 45 / camera.zoom;

  switch (event.key.toLowerCase()) {
    case 'w':
    case 'arrowup':
      camera.move(0, -step);
      break;
    case 's':
    case 'arrowdown':
      camera.move(0, step);
      break;
    case 'a':
    case 'arrowleft':
      camera.move(-step, 0);
      break;
    case 'd':
    case 'arrowright':
      camera.move(step, 0);
      break;
    case ' ':
      event.preventDefault();
      state.paused = !state.paused;
      updatePauseButton();
      break;
    case 'escape':
      selectedBuild = null;
      selectedTowerId = null;
      buildMenu.setSelected(null);
      updateSelection();
      break;
  }
});

function updatePauseButton(): void {
  const button = document.querySelector<HTMLButtonElement>('#pause-button');
  if (button !== null) {
    button.textContent = state.paused ? '▶' : 'Ⅱ';
    button.classList.toggle('active', state.paused);
  }
}

document.querySelector('#wave-button')?.addEventListener('click', () => {
  void audio.unlock();
  startWave();
});

document.querySelector('#upgrade-button')?.addEventListener('click', upgradeSelectedTower);
document.querySelector('#sell-button')?.addEventListener('click', sellSelectedTower);

document.querySelector('#pause-button')?.addEventListener('click', () => {
  state.paused = !state.paused;
  updatePauseButton();
});

document.querySelectorAll<HTMLButtonElement>('[data-speed]').forEach((button) => {
  button.addEventListener('click', () => {
    const speed = Number(button.dataset.speed);
    if (speed !== 1 && speed !== 2 && speed !== 3) return;

    state.speed = speed;
    document.querySelectorAll('[data-speed]').forEach((item) => {
      item.classList.toggle('active', item === button);
    });
  });
});

document.querySelector('#research-button')?.addEventListener('click', () => {
  techTree.open();
});

document.querySelector('#sound-button')?.addEventListener('click', () => {
  void audio.unlock();
  audio.setMuted(!audio.isMuted);
  const button = document.querySelector<HTMLButtonElement>('#sound-button');
  if (button !== null) {
    button.textContent = audio.isMuted ? '♫ SOUND OFF' : '♫ SOUND ON';
  }
});

window.addEventListener('resize', resizeCanvas);

window.addEventListener('beforeunload', () => {
  cancelAnimationFrame(animationId);
  audio.dispose();
  saveGame();
});

resizeCanvas();
camera.setPosition(
  (MAP_WIDTH * TILE) / 2,
  (MAP_HEIGHT * TILE) / 2
);
updateHud();
updateSelection();
animationId = requestAnimationFrame(frame);

console.info('Aether Bastion initialized.');
EOF

echo ""
echo "Phase 5 files created."
echo "Running TypeScript checks..."
npm run typecheck
echo ""
echo "Running production build..."
npm run build
echo ""
echo "Phase 5 completed."
