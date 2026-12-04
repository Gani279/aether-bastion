import type {
  HealthBarRenderItem,
  ParticleRenderItem,
  ShieldRenderItem
} from './RenderTypes';

export class EffectsRenderer {
  renderParticles(
    context: CanvasRenderingContext2D,
    particles: readonly ParticleRenderItem[]
  ): void {
    for (const particle of particles) {
      context.save();
      context.globalAlpha = Math.max(0, Math.min(1, particle.alpha));
      context.fillStyle = particle.color;
      context.translate(particle.x, particle.y);
      context.rotate(particle.rotation ?? 0);

      context.beginPath();
      context.arc(0, 0, Math.max(0, particle.radius), 0, Math.PI * 2);
      context.fill();
      context.restore();
    }
  }

  renderShields(
    context: CanvasRenderingContext2D,
    shields: readonly ShieldRenderItem[]
  ): void {
    for (const shield of shields) {
      context.save();
      context.globalAlpha = Math.max(0, Math.min(1, shield.alpha));
      context.strokeStyle = shield.color ?? '#65dfff';
      context.fillStyle = 'rgba(101, 223, 255, 0.07)';
      context.lineWidth = 2;

      context.beginPath();
      context.arc(shield.x, shield.y, shield.radius, 0, Math.PI * 2);
      context.fill();
      context.stroke();
      context.restore();
    }
  }

  renderHealthBars(
    context: CanvasRenderingContext2D,
    bars: readonly HealthBarRenderItem[]
  ): void {
    for (const bar of bars) {
      const ratio = bar.maxHealth > 0
        ? Math.max(0, Math.min(1, bar.health / bar.maxHealth))
        : 0;

      const barHeight = 4;
      const x = bar.x - bar.width / 2;
      const y = bar.y;

      context.save();
      context.fillStyle = 'rgba(0,0,0,0.7)';
      context.fillRect(x, y, bar.width, barHeight);

      context.fillStyle = ratio > 0.5
        ? '#62df9a'
        : ratio > 0.25
          ? '#f0c45c'
          : '#f16f79';

      context.fillRect(x, y, bar.width * ratio, barHeight);

      if (
        bar.shield !== undefined &&
        bar.maxShield !== undefined &&
        bar.maxShield > 0
      ) {
        const shieldRatio = Math.max(
          0,
          Math.min(1, bar.shield / bar.maxShield)
        );

        context.fillStyle = '#68dfff';
        context.fillRect(
          x,
          y - 3,
          bar.width * shieldRatio,
          2
        );
      }

      context.restore();
    }
  }
}
