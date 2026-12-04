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
