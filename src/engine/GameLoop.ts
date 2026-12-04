export interface GameLoopCallbacks {
  update: (deltaTime: number) => void;
  render: (interpolation: number) => void;
}

export interface GameLoopOptions {
  fixedDelta?: number;
  maximumFrameDelta?: number;
  maximumSteps?: number;
}

export class GameLoop {
  private readonly callbacks: GameLoopCallbacks;
  private readonly fixedDelta: number;
  private readonly maximumFrameDelta: number;
  private readonly maximumSteps: number;

  private accumulator = 0;
  private previousTime = 0;
  private animationId: number | null = null;
  private running = false;
  private boundFrame: (time: number) => void;

  constructor(
    callbacks: GameLoopCallbacks,
    options: GameLoopOptions = {}
  ) {
    this.callbacks = callbacks;
    this.fixedDelta = options.fixedDelta ?? 1 / 60;
    this.maximumFrameDelta = options.maximumFrameDelta ?? 0.25;
    this.maximumSteps = options.maximumSteps ?? 8;

    if (
      this.fixedDelta <= 0 ||
      this.maximumFrameDelta <= 0 ||
      this.maximumSteps < 1
    ) {
      throw new RangeError('Invalid game loop configuration');
    }

    this.boundFrame = this.frame.bind(this);
  }

  start(): void {
    if (this.running) return;

    this.running = true;
    this.previousTime = performance.now();
    this.accumulator = 0;

    this.animationId = requestAnimationFrame(this.boundFrame);
  }

  stop(): void {
    this.running = false;

    if (this.animationId !== null) {
      cancelAnimationFrame(this.animationId);
      this.animationId = null;
    }
  }

  setCallbacks(callbacks: GameLoopCallbacks): void {
    this.callbacks.update = callbacks.update;
    this.callbacks.render = callbacks.render;
  }

  get isRunning(): boolean {
    return this.running;
  }

  get interpolation(): number {
    return this.accumulator / this.fixedDelta;
  }

  private frame(currentTime: number): void {
    if (!this.running) return;

    const elapsed = Math.min(
      Math.max(0, (currentTime - this.previousTime) / 1000),
      this.maximumFrameDelta
    );

    this.previousTime = currentTime;
    this.accumulator += elapsed;

    let steps = 0;

    while (
      this.accumulator >= this.fixedDelta &&
      steps < this.maximumSteps
    ) {
      this.callbacks.update(this.fixedDelta);
      this.accumulator -= this.fixedDelta;
      steps++;
    }

    if (steps === this.maximumSteps) {
      this.accumulator = Math.min(
        this.accumulator,
        this.fixedDelta
      );
    }

    this.callbacks.render(
      this.accumulator / this.fixedDelta
    );

    this.animationId = requestAnimationFrame(this.boundFrame);
  }
}
