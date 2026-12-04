import type { Vector2 } from '../types/entities';

export interface SpatialItem {
  id: string;
  position: Vector2;
}

export class SpatialGrid<T extends SpatialItem> {
  private readonly buckets = new Map<string, Set<T>>();
  private readonly itemBuckets = new Map<T, string>();
  private readonly cellSize: number;

  constructor(cellSize = 64) {
    if (cellSize <= 0) {
      throw new RangeError('Cell size must be positive');
    }

    this.cellSize = cellSize;
  }

  insert(item: T): void {
    this.remove(item);

    const key = this.getKey(
      this.toCell(item.position.x),
      this.toCell(item.position.y)
    );

    let bucket = this.buckets.get(key);

    if (!bucket) {
      bucket = new Set<T>();
      this.buckets.set(key, bucket);
    }

    bucket.add(item);
    this.itemBuckets.set(item, key);
  }

  remove(item: T): void {
    const oldKey = this.itemBuckets.get(item);

    if (oldKey === undefined) return;

    const bucket = this.buckets.get(oldKey);

    bucket?.delete(item);

    if (bucket?.size === 0) {
      this.buckets.delete(oldKey);
    }

    this.itemBuckets.delete(item);
  }

  update(item: T): void {
    const key = this.getKey(
      this.toCell(item.position.x),
      this.toCell(item.position.y)
    );

    if (this.itemBuckets.get(item) === key) return;

    this.insert(item);
  }

  queryRadius(center: Vector2, radius: number): T[] {
    if (radius < 0) {
      throw new RangeError('Radius cannot be negative');
    }

    const minimumX = this.toCell(center.x - radius);
    const maximumX = this.toCell(center.x + radius);
    const minimumY = this.toCell(center.y - radius);
    const maximumY = this.toCell(center.y + radius);

    const radiusSquared = radius * radius;
    const results: T[] = [];

    for (let x = minimumX; x <= maximumX; x++) {
      for (let y = minimumY; y <= maximumY; y++) {
        const bucket = this.buckets.get(this.getKey(x, y));

        if (!bucket) continue;

        for (const item of bucket) {
          const dx = item.position.x - center.x;
          const dy = item.position.y - center.y;

          if (dx * dx + dy * dy <= radiusSquared) {
            results.push(item);
          }
        }
      }
    }

    return results;
  }

  queryBounds(
    minimum: Vector2,
    maximum: Vector2
  ): T[] {
    const results: T[] = [];
    const seen = new Set<T>();

    for (
      let x = this.toCell(minimum.x);
      x <= this.toCell(maximum.x);
      x++
    ) {
      for (
        let y = this.toCell(minimum.y);
        y <= this.toCell(maximum.y);
        y++
      ) {
        const bucket = this.buckets.get(this.getKey(x, y));

        if (!bucket) continue;

        for (const item of bucket) {
          if (
            item.position.x >= minimum.x &&
            item.position.x <= maximum.x &&
            item.position.y >= minimum.y &&
            item.position.y <= maximum.y &&
            !seen.has(item)
          ) {
            seen.add(item);
            results.push(item);
          }
        }
      }
    }

    return results;
  }

  clear(): void {
    this.buckets.clear();
    this.itemBuckets.clear();
  }

  get size(): number {
    return this.itemBuckets.size;
  }

  private toCell(value: number): number {
    return Math.floor(value / this.cellSize);
  }

  private getKey(x: number, y: number): string {
    return `${x},${y}`;
  }
}
