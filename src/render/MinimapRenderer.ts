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
