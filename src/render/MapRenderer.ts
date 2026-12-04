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
