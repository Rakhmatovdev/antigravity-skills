---
name: game-development
description: >-
  Architect and build smooth, high-FPS 2D and 3D games across Web (HTML5 Canvas,
  WebGL/WebGPU, Three.js, Phaser), Flutter (Flame), Rust (Bevy/Macroquad),
  Python (Pygame), Godot (GDScript/C#), and Unity (C#). Activate on game loops,
  physics, rendering, shaders, AI/pathfinding, game UI/HUD, or game feel tasks.
---

# Game Development & Real-Time Interactive Systems Workflow

## 1. Deterministic Game Loop & State Architecture

- **Frame-Rate Independence:**
  - Never tie movement, cooldowns, or animations to raw frame count. Scale continuous kinematics by `dt` (clamped, e.g. `min(dt, 0.05)` to prevent tunneling after tab-switch pauses).
  - Run physics and collision steps inside a **fixed-timestep accumulator** (e.g., `1/60s` or `1/120s`) and interpolate render transforms for silky motion on `60Hz–240Hz` displays.
- **Clean Architecture (ECS / Composition):**
  - Prefer Entity-Component-System (ECS) or modular component composition over deep inheritance trees.
  - Separate **Game State** (`Boot -> Menu -> Playing -> Paused -> GameOver/Victory`) using an explicit Finite State Machine so input, physics, and pause/reset transitions never leak state.

## 2. Frame Budget & Zero-GC Performance (`< 16.6ms` @ 60 FPS)

- **Zero Allocations in the Hot Loop:** Never instantiate objects, closures, vectors, strings, or DOM nodes per frame inside `update()` / `render()`. Pre-allocate scratch vectors and use **Object Pools** for projectiles, particles, damage numbers, and enemies.
- **Collision & Pathfinding Efficiency:**
  - Use broad-phase spatial partitioning (Uniform Grid, Quadtree, or BVH) before narrow-phase AABB/circle/polygon tests — avoid $O(N^2)$ all-pairs loops.
  - Throttle A* / flow-field pathfinding across frames or cache paths until targets move significantly.
- **Rendering Throughput:** Batch sprites via texture atlases/instancing, cull off-screen entities (frustum/viewport culling), preload audio & textures with a progress bar before gameplay starts, and respect device pixel ratio caps on mobile GPUs.

## 3. Game Feel ("Juice"), Controls & Audio

- **Responsive Controls:** Support forgiving player mechanics where appropriate — **coyote time** (`~80–120ms` ledge grace), **input buffering** (`~100ms` pre-land jump/attack queue), crisp acceleration/deceleration curves, and remappable/multi-modal inputs (Keyboard + Mouse + Gamepad / Touch virtual joystick).
- **Tactile Feedback:** Layer subtle hit-flashes, micro-screenshake (trauma decay with an option to disable), directional particles, easing curves, and pitch-varied (`±5%`) layered sound effects so repeated actions never sound robotic.
- **HUD, Audio & Persistence:** Keep HUD legible against any background, separate Master/Music/SFX volume buses, handle browser audio-autoplay unlock cleanly on first user gesture, and version save data (`JSON` / binary) with corruption fallback.

## References

- [fixed-timestep-loop.ts](references/fixed-timestep-loop.ts) — fixed-timestep loop with interpolation, pause on hidden tab, and a generic object pool.
