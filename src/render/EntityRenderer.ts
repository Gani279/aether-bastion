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
