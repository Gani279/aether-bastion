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
  lifetime: number;
  readonly maximumLifetime: number;
  readonly size: number;
  readonly gravity: number;
  rotation: number;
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
