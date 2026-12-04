
#!/usr/bin/env bash
set -euo pipefail

mkdir -p src/systems

# =============================================
# 1. PATHFINDING SYSTEM
# =============================================
cat > src/systems/PathfindingSystem.ts <<'EOF'
export interface PathGridPoint {
  readonly x: number;
  readonly y: number;
}

export interface PathfindingOptions {
  readonly allowDiagonal?: boolean;
  readonly maxVisitedNodes?: number;
}

interface SearchNode {
  readonly x: number;
  readonly y: number;
  readonly g: number;
  readonly h: number;
  readonly f: number;
  readonly parent: string | null;
}

export type WalkabilityCheck = (x: number, y: number) => boolean;
export type MovementCostCheck = (x: number, y: number) => number;

export class PathfindingSystem {
  private readonly width: number;
  private readonly height: number;
  private readonly isWalkable: WalkabilityCheck;
  private readonly getMovementCost: MovementCostCheck;

  private readonly directions: readonly PathGridPoint[] = [
    { x: 0, y: -1 },
    { x: 1, y: 0 },
    { x: 0, y: 1 },
    { x: -1, y: 0 },
    { x: 1, y: -1 },
    { x: 1, y: 1 },
    { x: -1, y: 1 },
    { x: -1, y: -1 }
  ];

  constructor(
    width: number,
    height: number,
    isWalkable: WalkabilityCheck,
    getMovementCost: MovementCostCheck = () => 1
  ) {
    this.width = width;
    this.height = height;
    this.isWalkable = isWalkable;
    this.getMovementCost = getMovementCost;
  }

  private key(x: number, y: number): string {
    return `${x},${y}`;
  }

  private heuristic(
    x: number,
    y: number,
    goal: PathGridPoint,
    diagonal: boolean
  ): number {
    const dx = Math.abs(goal.x - x);
    const dy = Math.abs(goal.y - y);

    return diagonal
      ? Math.max(dx, dy) + (Math.SQRT2 - 1) * Math.min(dx, dy)
      : dx + dy;
  }

  private isInside(x: number, y: number): boolean {
    return x >= 0 && y >= 0 && x < this.width && y < this.height;
  }

  findPath(
    start: PathGridPoint,
    goal: PathGridPoint,
    options: PathfindingOptions = {}
  ): PathGridPoint[] {
    if (!this.isInside(start.x, start.y) || !this.isInside(goal.x, goal.y)) {
      return [];
    }

    if (start.x === goal.x && start.y === goal.y) {
      return [{ x: start.x, y: start.y }];
    }

    if (!this.isWalkable(goal.x, goal.y)) {
      return [];
    }

    const allowDiagonal = options.allowDiagonal ?? false;
    const maxVisitedNodes = options.maxVisitedNodes ?? this.width * this.height;

    const open: SearchNode[] = [];
    const bestCosts = new Map<string, number>();
    const nodes = new Map<string, SearchNode>();
    const closed = new Set<string>();

    const startKey = this.key(start.x, start.y);
    const startH = this.heuristic(start.x, start.y, goal, allowDiagonal);

    const startNode: SearchNode = {
      x: start.x,
      y: start.y,
      g: 0,
      h: startH,
      f: startH,
      parent: null
    };

    open.push(startNode);
    nodes.set(startKey, startNode);
    bestCosts.set(startKey, 0);

    let visited = 0;

    while (open.length > 0 && visited < maxVisitedNodes) {
      let bestIndex = 0;

      for (let index = 1; index < open.length; index += 1) {
        const candidate = open[index];
        const currentBest = open[bestIndex];

        if (
          candidate &&
          currentBest &&
          (candidate.f < currentBest.f ||
            (candidate.f === currentBest.f && candidate.h < currentBest.h))
        ) {
          bestIndex = index;
        }
      }

      const current = open.splice(bestIndex, 1)[0];
      if (!current) break;

      const currentKey = this.key(current.x, current.y);

      if (closed.has(currentKey)) continue;

      closed.add(currentKey);
      visited += 1;

      if (current.x === goal.x && current.y === goal.y) {
        return this.reconstructPath(current, nodes);
      }

      const availableDirections = allowDiagonal
        ? this.directions
        : this.directions.slice(0, 4);

      for (const direction of availableDirections) {
        const nextX = current.x + direction.x;
        const nextY = current.y + direction.y;
        const nextKey = this.key(nextX, nextY);

        if (
          !this.isInside(nextX, nextY) ||
          closed.has(nextKey) ||
          !this.isWalkable(nextX, nextY)
        ) {
          continue;
        }

        const isDiagonal = direction.x !== 0 && direction.y !== 0;

        if (isDiagonal) {
          const horizontalOpen = this.isWalkable(nextX, current.y);
          const verticalOpen = this.isWalkable(current.x, nextY);

          if (!horizontalOpen || !verticalOpen) continue;
        }

        const terrainCost = Math.max(0.1, this.getMovementCost(nextX, nextY));
        const stepCost = (isDiagonal ? Math.SQRT2 : 1) * terrainCost;
        const tentativeG = current.g + stepCost;
        const previousBest = bestCosts.get(nextKey);

        if (previousBest !== undefined && tentativeG >= previousBest) {
          continue;
        }

        const h = this.heuristic(nextX, nextY, goal, allowDiagonal);

        const nextNode: SearchNode = {
          x: nextX,
          y: nextY,
          g: tentativeG,
          h,
          f: tentativeG + h,
          parent: currentKey
        };

        bestCosts.set(nextKey, tentativeG);
        nodes.set(nextKey, nextNode);
        open.push(nextNode);
      }
    }

    return [];
  }

  private reconstructPath(
    goalNode: SearchNode,
    nodes: ReadonlyMap<string, SearchNode>
  ): PathGridPoint[] {
    const path: PathGridPoint[] = [];
    let current: SearchNode | undefined = goalNode;

    while (current) {
      path.push({ x: current.x, y: current.y });

      if (!current.parent) break;

      current = nodes.get(current.parent);
    }

    return path.reverse();
  }

  findNearestReachable(
    start: PathGridPoint,
    targets: readonly PathGridPoint[]
  ): PathGridPoint | null {
    let bestTarget: PathGridPoint | null = null;
    let shortestLength = Number.POSITIVE_INFINITY;

    for (const target of targets) {
      const path = this.findPath(start, target);

      if (path.length > 0 && path.length < shortestLength) {
        bestTarget = target;
        shortestLength = path.length;
      }
    }

    return bestTarget;
  }
}
EOF

# =============================================
# 2. POWER GRID SYSTEM
# =============================================
cat > src/systems/PowerGridSystem.ts <<'EOF'
export interface PowerRelayNode {
  readonly id: string;
  readonly x: number;
  readonly y: number;
  readonly radius: number;
  readonly active: boolean;
  readonly capacity: number;
}

export interface PowerConsumerNode {
  readonly id: string;
  readonly x: number;
  readonly y: number;
  readonly demand: number;
  readonly priority: number;
  readonly active: boolean;
}

export interface PowerAllocation {
  readonly consumerId: string;
  readonly powered: boolean;
  readonly suppliedBy: string | null;
  readonly allocatedPower: number;
}

export interface PowerGridResult {
  readonly totalCapacity: number;
  readonly totalDemand: number;
  readonly totalAllocated: number;
  readonly unusedCapacity: number;
  readonly allocations: readonly PowerAllocation[];
}

function distance(
  first: { readonly x: number; readonly y: number },
  second: { readonly x: number; readonly y: number }
): number {
  return Math.hypot(first.x - second.x, first.y - second.y);
}

export class PowerGridSystem {
  calculate(
    relays: readonly PowerRelayNode[],
    consumers: readonly PowerConsumerNode[]
  ): PowerGridResult {
    const activeRelays = relays.filter((relay) => relay.active);
    const relayCapacity = new Map<string, number>();

    for (const relay of activeRelays) {
      relayCapacity.set(relay.id, Math.max(0, relay.capacity));
    }

    const orderedConsumers = [...consumers]
      .filter((consumer) => consumer.active)
      .sort((a, b) => b.priority - a.priority);

    const allocations: PowerAllocation[] = [];
    let totalDemand = 0;
    let totalAllocated = 0;

    for (const consumer of orderedConsumers) {
      const demand = Math.max(0, consumer.demand);
      totalDemand += demand;

      const nearbyRelays = activeRelays
        .filter((relay) =>
          distance(relay, consumer) <= Math.max(0, relay.radius)
        )
        .sort((a, b) => distance(a, consumer) - distance(b, consumer));

      let selectedRelay: PowerRelayNode | undefined;

      for (const relay of nearbyRelays) {
        const remaining = relayCapacity.get(relay.id) ?? 0;

        if (remaining >= demand) {
          selectedRelay = relay;
          break;
        }
      }

      if (!selectedRelay) {
        allocations.push({
          consumerId: consumer.id,
          powered: demand === 0,
          suppliedBy: null,
          allocatedPower: 0
        });
        continue;
      }

      const remaining = relayCapacity.get(selectedRelay.id) ?? 0;
      relayCapacity.set(selectedRelay.id, remaining - demand);
      totalAllocated += demand;

      allocations.push({
        consumerId: consumer.id,
        powered: true,
        suppliedBy: selectedRelay.id,
        allocatedPower: demand
      });
    }

    const totalCapacity = activeRelays.reduce(
      (total, relay) => total + Math.max(0, relay.capacity),
      0
    );

    return {
      totalCapacity,
      totalDemand,
      totalAllocated,
      unusedCapacity: Math.max(0, totalCapacity - totalAllocated),
      allocations
    };
  }

  isCovered(
    position: { readonly x: number; readonly y: number },
    relays: readonly PowerRelayNode[]
  ): boolean {
    return relays.some(
      (relay) =>
        relay.active &&
        distance(position, relay) <= Math.max(0, relay.radius)
    );
  }
}
EOF

# =============================================
# 3. COMBAT SYSTEM
# =============================================
cat > src/systems/CombatSystem.ts <<'EOF'
export interface CombatPosition {
  readonly x: number;
  readonly y: number;
}

export interface CombatTarget {
  readonly id: string;
  readonly position: CombatPosition;
  readonly health: number;
  readonly shield: number;
  readonly isFlying: boolean;
}

export interface CombatWeapon {
  readonly id: string;
  readonly position: CombatPosition;
  readonly range: number;
  readonly damage: number;
  readonly fireRate: number;
  readonly cooldown: number;
  readonly targeting: 'first' | 'strongest' | 'nearest';
  readonly canTargetAir: boolean;
  readonly canTargetGround: boolean;
}

export interface DamageResult {
  readonly healthDamage: number;
  readonly shieldDamage: number;
  readonly eliminated: boolean;
  readonly remainingHealth: number;
  readonly remainingShield: number;
}

export interface ProjectileSpawn {
  readonly origin: CombatPosition;
  readonly targetId: string;
  readonly targetPosition: CombatPosition;
  readonly damage: number;
  readonly speed: number;
  readonly splashRadius: number;
  readonly effect: 'kinetic' | 'cryo' | 'tesla' | 'railgun' | 'mortar';
}

export interface CombatModifiers {
  readonly damageMultiplier?: number;
  readonly armourPenetration?: number;
  readonly shieldBonusDamage?: number;
}

function distanceSquared(
  first: CombatPosition,
  second: CombatPosition
): number {
  const dx = first.x - second.x;
  const dy = first.y - second.y;
  return dx * dx + dy * dy;
}

export class CombatSystem {
  selectTarget<T extends CombatTarget>(
    weapon: CombatWeapon,
    targets: readonly T[]
  ): T | null {
    const rangeSquared = weapon.range * weapon.range;

    const candidates = targets.filter((target) => {
      if (target.health <= 0) return false;

      if (target.isFlying && !weapon.canTargetAir) return false;
      if (!target.isFlying && !weapon.canTargetGround) return false;

      return distanceSquared(weapon.position, target.position) <= rangeSquared;
    });

    if (candidates.length === 0) return null;

    switch (weapon.targeting) {
      case 'nearest':
        return [...candidates].sort(
          (a, b) =>
            distanceSquared(weapon.position, a.position) -
            distanceSquared(weapon.position, b.position)
        )[0] ?? null;

      case 'strongest':
        return [...candidates].sort(
          (a, b) => (b.health + b.shield) - (a.health + a.shield)
        )[0] ?? null;

      case 'first':
        return candidates[0] ?? null;
    }
  }

  calculateDamage(
    target: Pick<CombatTarget, 'health' | 'shield'>,
    rawDamage: number,
    modifiers: CombatModifiers = {}
  ): DamageResult {
    const damageMultiplier = Math.max(0, modifiers.damageMultiplier ?? 1);
    const shieldBonusDamage = Math.max(0, modifiers.shieldBonusDamage ?? 1);
    const damage = Math.max(0, rawDamage * damageMultiplier);

    const shieldDamage = Math.min(
      Math.max(0, target.shield),
      damage * shieldBonusDamage
    );

    const remainingDamage = Math.max(0, damage - shieldDamage);
    const healthDamage = Math.min(
      Math.max(0, target.health),
      remainingDamage
    );

    const remainingShield = Math.max(0, target.shield - shieldDamage);
    const remainingHealth = Math.max(0, target.health - healthDamage);

    return {
      healthDamage,
      shieldDamage,
      eliminated: remainingHealth <= 0,
      remainingHealth,
      remainingShield
    };
  }

  createProjectile(
    weapon: CombatWeapon,
    target: CombatTarget,
    speed: number,
    effect: ProjectileSpawn['effect'],
    splashRadius = 0,
    damageMultiplier = 1
  ): ProjectileSpawn {
    return {
      origin: { x: weapon.position.x, y: weapon.position.y },
      targetId: target.id,
      targetPosition: {
        x: target.position.x,
        y: target.position.y
      },
      damage: Math.max(0, weapon.damage * damageMultiplier),
      speed: Math.max(0, speed),
      splashRadius: Math.max(0, splashRadius),
      effect
    };
  }

  isWeaponReady(cooldown: number): boolean {
    return cooldown <= 0;
  }

  getNextCooldown(fireRate: number): number {
    return fireRate > 0 ? 1 / fireRate : Number.POSITIVE_INFINITY;
  }

  getSplashTargets<T extends CombatTarget>(
    impactPosition: CombatPosition,
    radius: number,
    targets: readonly T[]
  ): readonly T[] {
    const radiusSquared = radius * radius;

    return targets.filter(
      (target) =>
        target.health > 0 &&
        distanceSquared(impactPosition, target.position) <= radiusSquared
    );
  }
}
EOF

# =============================================
# 4. WAVE DIRECTOR
# =============================================
cat > src/systems/WaveDirector.ts <<'EOF'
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
EOF

# =============================================
# 5. ECONOMY SYSTEM
# =============================================
cat > src/systems/EconomySystem.ts <<'EOF'
export interface EconomySnapshot {
  readonly balance: number;
  readonly lifetimeEarned: number;
  readonly lifetimeSpent: number;
  readonly incomePerSecond: number;
}

export interface EconomyTransaction {
  readonly success: boolean;
  readonly amount: number;
  readonly balance: number;
  readonly reason: string;
}

export class EconomySystem {
  private balance: number;
  private lifetimeEarned = 0;
  private lifetimeSpent = 0;
  private incomePerSecond: number;
  private incomeAccumulator = 0;

  constructor(initialBalance = 250, incomePerSecond = 0) {
    this.balance = Math.max(0, initialBalance);
    this.incomePerSecond = Math.max(0, incomePerSecond);
  }

  earn(amount: number, reason = 'Reward'): EconomyTransaction {
    const safeAmount = Math.max(0, Math.floor(amount));

    if (safeAmount <= 0) {
      return {
        success: false,
        amount: 0,
        balance: this.balance,
        reason: 'Invalid reward amount'
      };
    }

    this.balance += safeAmount;
    this.lifetimeEarned += safeAmount;

    return {
      success: true,
      amount: safeAmount,
      balance: this.balance,
      reason
    };
  }

  spend(amount: number, reason = 'Purchase'): EconomyTransaction {
    const safeAmount = Math.max(0, Math.floor(amount));

    if (safeAmount <= 0) {
      return {
        success: false,
        amount: 0,
        balance: this.balance,
        reason: 'Invalid purchase amount'
      };
    }

    if (safeAmount > this.balance) {
      return {
        success: false,
        amount: 0,
        balance: this.balance,
        reason: 'Insufficient resources'
      };
    }

    this.balance -= safeAmount;
    this.lifetimeSpent += safeAmount;

    return {
      success: true,
      amount: safeAmount,
      balance: this.balance,
      reason
    };
  }

  update(deltaSeconds: number): number {
    const delta = Math.max(0, Math.min(deltaSeconds, 1));
    this.incomeAccumulator += this.incomePerSecond * delta;

    const wholeIncome = Math.floor(this.incomeAccumulator);

    if (wholeIncome > 0) {
      this.incomeAccumulator -= wholeIncome;
      this.earn(wholeIncome, 'Passive income');
    }

    return wholeIncome;
  }

  setIncomePerSecond(value: number): void {
    this.incomePerSecond = Math.max(0, value);
  }

  addIncomeBonus(amount: number): void {
    this.incomePerSecond = Math.max(0, this.incomePerSecond + amount);
  }

  canAfford(amount: number): boolean {
    return Number.isFinite(amount) && amount >= 0 && this.balance >= amount;
  }

  getBalance(): number {
    return this.balance;
  }

  getSnapshot(): EconomySnapshot {
    return {
      balance: this.balance,
      lifetimeEarned: this.lifetimeEarned,
      lifetimeSpent: this.lifetimeSpent,
      incomePerSecond: this.incomePerSecond
    };
  }

  restore(snapshot: EconomySnapshot): void {
    this.balance = Math.max(0, snapshot.balance);
    this.lifetimeEarned = Math.max(0, snapshot.lifetimeEarned);
    this.lifetimeSpent = Math.max(0, snapshot.lifetimeSpent);
    this.incomePerSecond = Math.max(0, snapshot.incomePerSecond);
    this.incomeAccumulator = 0;
  }

  reset(initialBalance = 250): void {
    this.balance = Math.max(0, initialBalance);
    this.lifetimeEarned = 0;
    this.lifetimeSpent = 0;
    this.incomeAccumulator = 0;
  }
}
EOF

# =============================================
# 6. PARTICLE SYSTEM
# =============================================
cat > src/systems/ParticleSystem.ts <<'EOF'
export interface ParticleVector {
  x: number;
  y: number;
}

export type ParticleEffect =
  | 'explosion'
  | 'impact'
  | 'spark'
  | 'smoke'
  | 'energy'
  | 'heal';

export interface ParticleSpawnOptions {
  readonly position: ParticleVector;
  readonly count: number;
  readonly effect: ParticleEffect;
  readonly speed?: number;
  readonly lifetime?: number;
  readonly size?: number;
  readonly spread?: number;
  readonly gravity?: number;
}

export interface ParticleState {
  readonly id: number;
  readonly effect: ParticleEffect;
  readonly position: ParticleVector;
  readonly velocity: ParticleVector;
  readonly lifetime: number;
  readonly maximumLifetime: number;
  readonly size: number;
  readonly gravity: number;
  readonly rotation: number;
  readonly rotationSpeed: number;
}

export interface ParticleSystemOptions {
  readonly maximumParticles?: number;
  readonly random?: () => number;
}

export class ParticleSystem {
  private readonly particles: ParticleState[] = [];
  private readonly maximumParticles: number;
  private readonly random: () => number;
  private nextId = 1;

  constructor(options: ParticleSystemOptions = {}) {
    this.maximumParticles = Math.max(
      100,
      options.maximumParticles ?? 1500
    );
    this.random = options.random ?? Math.random;
  }

  private randomRange(min: number, max: number): number {
    return min + this.random() * (max - min);
  }

  emit(options: ParticleSpawnOptions): number {
    const count = Math.max(0, Math.floor(options.count));
    const speed = Math.max(0, options.speed ?? 90);
    const lifetime = Math.max(0.05, options.lifetime ?? 0.7);
    const size = Math.max(1, options.size ?? 3);
    const spread = Math.max(0, options.spread ?? Math.PI * 2);
    const gravity = options.gravity ?? 0;

    let created = 0;

    for (let index = 0; index < count; index += 1) {
      if (this.particles.length >= this.maximumParticles) break;

      const angle = this.randomRange(-spread / 2, spread / 2);
      const particleSpeed = this.randomRange(speed * 0.35, speed);

      const particle: ParticleState = {
        id: this.nextId,
        effect: options.effect,
        position: {
          x: options.position.x,
          y: options.position.y
        },
        velocity: {
          x: Math.cos(angle) * particleSpeed,
          y: Math.sin(angle) * particleSpeed
        },
        lifetime,
        maximumLifetime: lifetime,
        size: this.randomRange(size * 0.65, size * 1.35),
        gravity,
        rotation: this.randomRange(0, Math.PI * 2),
        rotationSpeed: this.randomRange(-4, 4)
      };

      this.particles.push(particle);
      this.nextId += 1;
      created += 1;
    }

    return created;
  }

  update(deltaSeconds: number): void {
    const delta = Math.max(0, Math.min(deltaSeconds, 0.1));

    for (let index = this.particles.length - 1; index >= 0; index -= 1) {
      const particle = this.particles[index];
      if (!particle) continue;

      const nextLifetime = particle.lifetime - delta;

      if (nextLifetime <= 0) {
        this.particles.splice(index, 1);
        continue;
      }

      particle.lifetime = nextLifetime;
      particle.position.x += particle.velocity.x * delta;
      particle.position.y += particle.velocity.y * delta;
      particle.velocity.y += particle.gravity * delta;
      particle.rotation += particle.rotationSpeed * delta;
    }
  }

  getParticles(): readonly ParticleState[] {
    return this.particles;
  }

  getParticleCount(): number {
    return this.particles.length;
  }

  getOpacity(particle: ParticleState): number {
    return Math.max(
      0,
      Math.min(1, particle.lifetime / particle.maximumLifetime)
    );
  }

  clear(): void {
    this.particles.length = 0;
  }
}
EOF

echo ""
echo "Phase 3 systems created successfully."
echo "Created:"
echo "  src/systems/PathfindingSystem.ts"
echo "  src/systems/PowerGridSystem.ts"
echo "  src/systems/CombatSystem.ts"
echo "  src/systems/WaveDirector.ts"
echo "  src/systems/EconomySystem.ts"
echo "  src/systems/ParticleSystem.ts"
echo ""
echo "Next run:"
echo "  npm run typecheck"
echo "  npm run build"
