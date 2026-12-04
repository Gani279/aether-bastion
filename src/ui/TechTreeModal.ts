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
