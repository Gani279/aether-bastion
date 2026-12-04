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
