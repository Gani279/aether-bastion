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
