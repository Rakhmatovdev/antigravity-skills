/**
 * Fixed-timestep game loop with render interpolation, pause-on-hidden-tab,
 * and an allocation-free object pool. Framework-agnostic (Canvas/WebGL/Three.js).
 */

export interface GameHooks {
  /** Deterministic simulation step; always called with the same `stepSeconds`. */
  update(stepSeconds: number): void;
  /** Render between the previous and current state; `alpha` is in [0, 1). */
  render(alpha: number): void;
}

export class FixedStepLoop {
  private accumulator = 0;
  private lastTime = 0;
  private rafId = 0;
  private running = false;
  private pausedByVisibility = false;

  constructor(
    private readonly hooks: GameHooks,
    private readonly stepSeconds = 1 / 60,
    /** Clamp long frames (tab switch, debugger) to avoid the spiral of death. */
    private readonly maxFrameSeconds = 0.25,
  ) {
    document.addEventListener('visibilitychange', this.onVisibilityChange);
  }

  start(): void {
    if (this.running) return;
    this.running = true;
    this.lastTime = performance.now();
    this.rafId = requestAnimationFrame(this.tick);
  }

  stop(): void {
    this.running = false;
    cancelAnimationFrame(this.rafId);
  }

  dispose(): void {
    this.stop();
    document.removeEventListener('visibilitychange', this.onVisibilityChange);
  }

  private readonly tick = (now: number): void => {
    if (!this.running) return;

    const frameSeconds = Math.min((now - this.lastTime) / 1000, this.maxFrameSeconds);
    this.lastTime = now;
    this.accumulator += frameSeconds;

    while (this.accumulator >= this.stepSeconds) {
      this.hooks.update(this.stepSeconds);
      this.accumulator -= this.stepSeconds;
    }

    this.hooks.render(this.accumulator / this.stepSeconds);
    this.rafId = requestAnimationFrame(this.tick);
  };

  private readonly onVisibilityChange = (): void => {
    if (document.hidden && this.running) {
      this.pausedByVisibility = true;
      this.stop();
    } else if (!document.hidden && this.pausedByVisibility) {
      this.pausedByVisibility = false;
      this.start();
    }
  };
}

/** Reuses objects (bullets, particles, enemies) to avoid per-frame GC spikes. */
export class ObjectPool<T> {
  private readonly free: T[] = [];

  constructor(
    private readonly create: () => T,
    private readonly reset: (item: T) => void,
    prewarm = 0,
  ) {
    for (let i = 0; i < prewarm; i++) this.free.push(create());
  }

  acquire(): T {
    return this.free.pop() ?? this.create();
  }

  release(item: T): void {
    this.reset(item);
    this.free.push(item);
  }

  get available(): number {
    return this.free.length;
  }
}
