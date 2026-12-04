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
