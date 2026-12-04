import type {
  GameSnapshot,
  GameState,
  RunStatistics
} from '../types/game';

const SAVE_KEY = 'aether-bastion-save';
const SAVE_VERSION = 1;

export type SaveResult =
  | { success: true; snapshot: GameSnapshot }
  | {
      success: false;
      reason: 'unavailable' | 'corrupt' | 'unsupported-version';
    };

export class SaveManager {
  private readonly storage: Storage | null;

  constructor(storage: Storage | null = SaveManager.getStorage()) {
    this.storage = storage;
  }

  save(
    state: GameState,
    statistics: RunStatistics
  ): boolean {
    if (!this.storage) return false;

    const snapshot: GameSnapshot = {
      version: SAVE_VERSION,
      savedAt: Date.now(),
      state,
      statistics
    };

    try {
      this.storage.setItem(
        SAVE_KEY,
        JSON.stringify(snapshot)
      );

      return true;
    } catch {
      return false;
    }
  }

  load(): SaveResult {
    if (!this.storage) {
      return { success: false, reason: 'unavailable' };
    }

    try {
      const raw = this.storage.getItem(SAVE_KEY);

      if (!raw) {
        return { success: false, reason: 'unavailable' };
      }

      const parsed: unknown = JSON.parse(raw);

      if (!this.isSnapshot(parsed)) {
        return { success: false, reason: 'corrupt' };
      }

      if (parsed.version !== SAVE_VERSION) {
        return {
          success: false,
          reason: 'unsupported-version'
        };
      }

      return { success: true, snapshot: parsed };
    } catch {
      return { success: false, reason: 'corrupt' };
    }
  }

  delete(): boolean {
    if (!this.storage) return false;

    try {
      this.storage.removeItem(SAVE_KEY);
      return true;
    } catch {
      return false;
    }
  }

  exists(): boolean {
    if (!this.storage) return false;

    try {
      return this.storage.getItem(SAVE_KEY) !== null;
    } catch {
      return false;
    }
  }

  private isSnapshot(
    value: unknown
  ): value is GameSnapshot {
    if (
      typeof value !== 'object' ||
      value === null
    ) {
      return false;
    }

    const candidate = value as Record<string, unknown>;

    return (
      typeof candidate['version'] === 'number' &&
      typeof candidate['savedAt'] === 'number' &&
      typeof candidate['state'] === 'object' &&
      candidate['state'] !== null &&
      typeof candidate['statistics'] === 'object' &&
      candidate['statistics'] !== null
    );
  }

  private static getStorage(): Storage | null {
    try {
      return typeof localStorage !== 'undefined'
        ? localStorage
        : null;
    } catch {
      return null;
    }
  }
}
