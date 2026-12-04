import {
  MAX_WAVES,
  getWaveDefinition,
  type EnemyGroup,
  type WaveDefinition
} from '../data/waves';

export interface SpawnCommand {
  readonly archetype: EnemyGroup['archetype'];
  readonly portalIndex: number;
  readonly wave: number;
}

interface ScheduledGroup {
  readonly group: EnemyGroup;
  readonly wave: number;
  remaining: number;
  timer: number;
}

export interface WaveDirectorState {
  readonly currentWave: number;
  readonly active: boolean;
  readonly completed: boolean;
  readonly remainingToSpawn: number;
  readonly preparationRemaining: number;
}

export class WaveDirector {
  private currentWave = 0;
  private active = false;
  private completed = false;
  private preparationRemaining = 0;
  private readonly scheduledGroups: ScheduledGroup[] = [];
  private readonly spawnQueue: SpawnCommand[] = [];

  get maxWaves(): number {
    return MAX_WAVES;
  }

  get currentDefinition(): WaveDefinition | undefined {
    return getWaveDefinition(this.currentWave);
  }

  beginNextWave(): boolean {
    if (this.active || this.completed) return false;

    const nextWave = this.currentWave + 1;
    const definition = getWaveDefinition(nextWave);

    if (!definition) {
      this.completed = true;
      return false;
    }

    this.currentWave = nextWave;
    this.preparationRemaining = definition.preparationTime;
    this.scheduledGroups.length = 0;
    this.spawnQueue.length = 0;

    for (const group of definition.groups) {
      this.scheduledGroups.push({
        group,
        wave: nextWave,
        remaining: group.count,
        timer: 0
      });
    }

    this.active = true;
    return true;
  }

  update(deltaSeconds: number): readonly SpawnCommand[] {
    const delta = Math.max(0, Math.min(deltaSeconds, 0.25));
    const spawned: SpawnCommand[] = [];

    if (!this.active) return spawned;

    if (this.preparationRemaining > 0) {
      this.preparationRemaining = Math.max(
        0,
        this.preparationRemaining - delta
      );
      return spawned;
    }

    for (const scheduled of this.scheduledGroups) {
      if (scheduled.remaining <= 0) continue;

      scheduled.timer -= delta;

      while (scheduled.timer <= 0 && scheduled.remaining > 0) {
        const portalIndex = scheduled.group.portalIndex ?? 0;

        const command: SpawnCommand = {
          archetype: scheduled.group.archetype,
          portalIndex,
          wave: scheduled.wave
        };

        spawned.push(command);
        this.spawnQueue.push(command);

        scheduled.remaining -= 1;
        scheduled.timer += Math.max(0.05, scheduled.group.spawnInterval);
      }
    }

    return spawned;
  }

  acknowledgeSpawn(count = 1): void {
    const safeCount = Math.max(0, Math.floor(count));
    this.spawnQueue.splice(0, safeCount);
  }

  finishWaveIfClear(aliveEnemyCount: number): boolean {
    if (!this.active || aliveEnemyCount > 0) return false;

    const allGroupsSpawned = this.scheduledGroups.every(
      (group) => group.remaining <= 0
    );

    if (!allGroupsSpawned) return false;

    this.active = false;

    if (this.currentWave >= MAX_WAVES) {
      this.completed = true;
    }

    return true;
  }

  getState(): WaveDirectorState {
    const remainingToSpawn = this.scheduledGroups.reduce(
      (total, group) => total + group.remaining,
      0
    );

    return {
      currentWave: this.currentWave,
      active: this.active,
      completed: this.completed,
      remainingToSpawn,
      preparationRemaining: this.preparationRemaining
    };
  }

  reset(): void {
    this.currentWave = 0;
    this.active = false;
    this.completed = false;
    this.preparationRemaining = 0;
    this.scheduledGroups.length = 0;
    this.spawnQueue.length = 0;
  }
}
