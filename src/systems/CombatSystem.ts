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
