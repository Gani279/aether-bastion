import type { GameEvent } from '../types/game';

type EventListener<E extends GameEvent> =
  (event: E) => void;

type ListenerMap = {
  [K in GameEvent['type']]?: Set<
    (event: Extract<GameEvent, { type: K }>) => void
  >;
};

export class EventBus {
  private readonly listeners: ListenerMap = {};

  on<K extends GameEvent['type']>(
    type: K,
    listener: (
      event: Extract<GameEvent, { type: K }>
    ) => void
  ): () => void {
    const bucket = this.getBucket(type);
    bucket.add(listener as EventListener<GameEvent>);

    return () => {
      bucket.delete(listener as EventListener<GameEvent>);
    };
  }

  once<K extends GameEvent['type']>(
    type: K,
    listener: (
      event: Extract<GameEvent, { type: K }>
    ) => void
  ): () => void {
    let unsubscribe = (): void => undefined;

    unsubscribe = this.on(type, (event) => {
      unsubscribe();
      listener(event);
    });

    return unsubscribe;
  }

  emit(event: GameEvent): void {
    const bucket = this.listeners[event.type];

    if (!bucket) return;

    for (const listener of [...bucket]) {
      listener(event as never);
    }
  }

  clear(type?: GameEvent['type']): void {
    if (type) {
      this.listeners[type]?.clear();
      return;
    }

    for (const bucket of Object.values(this.listeners)) {
      bucket?.clear();
    }
  }

  listenerCount(type: GameEvent['type']): number {
    return this.listeners[type]?.size ?? 0;
  }

  private getBucket<K extends GameEvent['type']>(
    type: K
  ): Set<EventListener<GameEvent>> {
    const existing = this.listeners[type];

    if (existing) {
      return existing as Set<EventListener<GameEvent>>;
    }

    const bucket = new Set<EventListener<GameEvent>>();
    this.listeners[type] = bucket as never;

    return bucket;
  }
}
