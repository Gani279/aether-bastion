export interface Poolable {
  active: boolean;
}

export class ObjectPool<T extends Poolable> {
  private readonly available: T[] = [];
  private readonly activeItems = new Set<T>();
  private readonly factory: () => T;
  private readonly reset: (item: T) => void;
  private readonly maximumSize: number;

  constructor(
    factory: () => T,
    reset: (item: T) => void,
    initialSize = 32,
    maximumSize = 2048
  ) {
    if (initialSize < 0 || maximumSize < initialSize) {
      throw new RangeError('Invalid object pool capacity');
    }

    this.factory = factory;
    this.reset = reset;
    this.maximumSize = maximumSize;

    for (let index = 0; index < initialSize; index++) {
      this.available.push(factory());
    }
  }

  acquire(): T {
    const item = this.available.pop() ?? this.factory();

    item.active = true;
    this.activeItems.add(item);

    return item;
  }

  release(item: T): void {
    if (!this.activeItems.delete(item)) return;

    item.active = false;
    this.reset(item);

    if (this.available.length < this.maximumSize) {
      this.available.push(item);
    }
  }

  releaseAll(): void {
    for (const item of [...this.activeItems]) {
      this.release(item);
    }
  }

  get activeCount(): number {
    return this.activeItems.size;
  }

  get availableCount(): number {
    return this.available.length;
  }

  forEachActive(callback: (item: T) => void): void {
    for (const item of this.activeItems) {
      callback(item);
    }
  }
}
