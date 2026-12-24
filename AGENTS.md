# AGENTS.md — The Loot Goblin

Guidance for AI coding agents working in this repository. Read this before making changes.
Design vision, inspirations, and scope live in `brief.md`; art & asset standards live in `conventions.md` — read the file that owns your question; neither repeats the other.

## Project

2D pixel-art game built with **Godot 4.6** (GDScript, GL Compatibility renderer).

- Main scene: `res://entities/playground.tscn`
- Render: 480x270 logical pixel grid shown 4x at 1920x1080 (canvas_items stretch, integer scale, nearest-neighbor filter, 2D lighting at native 1080p) — details in `conventions.md` §1
- Godot binary in this environment: `/usr/local/bin/godot` (4.6.stable)
- There is no automated test suite. Smoke check: `godot --headless --path . --quit` (should print `[FSM] → Idle` and exit 0). Always verify changes in-engine.

## Repository layout

```
assets/                  Art packs (sprites, tilesets). Avoid modifying.
data/                    Resource data classes and instances
  AttackResource.gd        Attack tuning values
  MovementResource.gd      Movement tuning values
  entities/EntityResource.gd  Stub for future shared entity data
  entities/player/         Player .tres instances (MovementData.tres, AttackData.tres)
demos/                   Isolated sandbox scenes used to test systems (not part of main game flow)
entities/                Entity scenes and scripts
  entity.gd                Generic Entity base (stub)
  player/                  Player.gd + player.tscn
  playground.tscn          Main scene
  tilemaps/                TileMapLayer scenes (grass-01.tscn)
systems/                 Reusable systems attached as child nodes of an entity
  fsm/                     Shared FSM (fsm.gd) and State base (state.gd)
  movement/                MovementSystem + states/ (idle, move, dash)
  attack/                  AttackSystem + states/ (attack1)
  animation/               AnimationSystem (drives AnimationPlayer + sprite flip)
```

## Architecture

### Entity = CharacterBody2D + child systems (signal-driven)

An entity scene has a `CharacterBody2D` root (e.g. `Player`) with children:
`CollisionShape2D`, `Sprite2D`, `AnimationPlayer`, `MovementSystem`, `AttackSystem`,
`AnimationSystem`, `Camera2D`.

The entity root script is the only place that **reads input and owns the state machine(s)**:

- Exported data resources: `movement_data: MovementResource`, `attack_data: AttackResource`
- Signals: `walk(direction: Vector2)`, `dash(dash: bool)`, `attack()`,
  `systems_ready(movement, attack, anim)`
- Owns its state machine(s): one FSM per independent behavior axis (see **State machines**
  below). Currently there are two — `movement_fsm` and `attack_fsm` — both created in
  `_ready` and added as children.
- Typed references to its systems (`movement_system`, `attack_system`, `animation_system`)
- `_process` maps input to signals; it does not call systems directly

Systems are plain `Node` children with a `class_name`. They never read `Input`.
Each system:

1. In `_ready`: gets entity via `get_parent()`, verifies it is a `CharacterBody2D`
   (otherwise `push_error` and return), connects to the entity's signals, and pulls
   its data resource from the entity (`"attack_data" in specific_entity` pattern).
2. Waits for the entity's `systems_ready` signal. The entity emits it via
   `call_deferred("_on_all_systems_ready")` so every child system's `_ready` has run.
   **Never touch the FSM or states before `systems_ready`.**
3. In `_on_systems_ready`: takes its own FSM from the entity (`_body.movement_fsm` /
   `_body.attack_fsm`), instantiates its `State` nodes, wires their references
   (`state.movement = self`, `state.attack = self`, `state.fsm = fsm`, cross-system refs
   when needed), adds them as children of the FSM, then sets `_systems_initialized = true`.
4. Guards `_physics_process` and input handlers with
   `if not _systems_initialized or fsm == null: return`.

`MovementSystem` drives physics (`_body.velocity = velocity` + `_body.move_and_slide()`),
emits `facing_changed(dir)`, and starts the entity in `idle_state`.

### State machines (one per independent behavior axis)

`systems/fsm/fsm.gd` is the FSM implementation. The design rule is **one FSM per
independent behavior axis** — not one FSM shared by everything, and not an FSM for every
system either:

- A single FSM can be in **one state at a time**. That exclusivity is its strength (no
  invalid combinations) and its limit (it cannot express two behaviors at once).
- When two behaviors are **orthogonal** — both can be true at the same time, like
  *moving* and *attacking* — give each its own FSM. Folding both into one machine forces
  `movement_states × attack_states` combined states; two machines cost
  `movement_states + attack_states`. This is the "concurrent state machines" fix from
  *Game Programming Patterns* (State chapter): the heroine can shoot while running only
  because "what she's doing" and "what she's carrying" are two machines, not one.
  Reference: https://gameprogrammingpatterns.com/state.html
- **Systems that only react do not get an FSM.** Animation/audio/VFX observe state through
  the `state_changed` signal; they own no machine. Reserve an FSM for behavior that
  genuinely has mutually-exclusive modes (YAGNI).
- When two machines must coordinate (e.g. "no attacking while dashing"), a small `if`
  against the other machine's current state is acceptable and idiomatic.

Every FSM behaves the same way:

- `change_state(new_state)`: ignores no-op transitions, checks `can_enter()` if present,
  calls `exit()` on the old state, updates `prev_state`/`current_state`, emits
  `state_changed(current_state)`, then calls `enter()`.
- `update(delta)`: calls `tick(delta)` on every child state that defines it
  (cooldowns / independent timers), then calls `current_state.update(delta)`.
- States are `Node`s extending `State` (or `MovementState` / `AttackState`), created with
  `.new("PrettyName")` and added as FSM children. `state.name` is used by the animation
  system, so keep names stable.
- States request transitions through their system's FSM reference, e.g.
  `movement.fsm.change_state(movement.idle_state)`.

**Implementation status:** implemented. `Player._ready` creates **two** FSMs —
`movement_fsm` and `attack_fsm` — and `MovementSystem` / `AttackSystem` each bind to their
own. This is what lets the character move and attack at the same time (attack-while-moving).

Current states:

- Movement: `IdleState`, `MoveState`, `DashState` (velocity acceleration/friction,
  dash duration and cooldown). `IdleState.update` transitions to move when input exists;
  `MoveState` returns to idle when input stops.
- Attack: `AttackIdleState` (rest) and `Attack1State`. The attack machine starts in
  `AttackIdle`, moves to `Attack1` on the `attack` signal, and returns to `AttackIdle`
  when `attack_duration` expires (setting `cooldown_left`); `can_enter()` checks the
  cooldown, decremented in `tick`. `Attack1State` sets `takes_animation_priority = true`
  so the attack animation overrides movement, and it does **not** touch velocity — the
  movement machine keeps driving it, so the character slides while attacking.

### Animation

`AnimationSystem` connects to **both** machines' `state_changed` signals
(`movement_fsm` and `attack_fsm`) plus `MovementSystem.facing_changed`. It tracks the
latest state of each machine and resolves which one drives the sprite in
`_resolve_animation()`: a state with `takes_animation_priority = true` (currently only
`Attack1State`) wins — that is the **attack > move** precedence rule; otherwise the
movement machine's state is used. The chosen state's **name** is mapped to an
AnimationPlayer animation in a `match` block: `"Idle" -> "idle"`, `"Move" -> "walk"`,
`"Dash" -> "dash"`, `"Attack1" -> "attack1"`. It flips the sprite with
`sprite.flip_h = dir.x < 0`. Any new state that should animate must be added to that
`match` block (and have a matching animation in `AnimationPlayer` / `player.tscn`); a new
attack-style state that should override movement must also set
`takes_animation_priority = true`.

### Data resources

Tuning values live in `Resource` scripts under `data/` with `class_name` and `@export`
fields, instantiated as `.tres` under `data/entities/<entity>/` and assigned to the
entity root in its scene. Systems read them from the entity in `_ready`.
When adding an `@export` field to a resource, also update the corresponding `.tres`
files (missing values default to `0` / empty).

## Project conventions & guidelines

- **Language/tooling:** GDScript for Godot 4.6. Use strict static typing for parameters,
  return values, and members (see **Code style** below); `:=` for inferred locals, and
  `_`-prefixed names for unused parameters (`_delta`).
- **Indentation:** tabs (Godot/GDScript default). UTF-8, LF line endings.
- **Naming:**
  - Files and directories: `snake_case` (`movement_system.gd`, `attack1_state.gd`)
  - `class_name`: `PascalCase` (`MovementSystem`, `IdleState`, `MovementResource`)
  - State classes: `<Name>State` in `systems/<system>/states/<name>_state.gd`
  - Nodes: `PascalCase` (`MovementSystem`, `AttackSystem`, `AnimationSystem`)
  - Signals and variables: `snake_case`
  - Resource scripts: `<Thing>Resource.gd`; data instances: `<Thing>Data.tres`
- **Keep systems decoupled:** entity emits signals; systems subscribe and act.
  Systems/states must not read `Input` directly. Cross-system coordination happens
  through state machine transitions or explicit references wired at init.
- **Initialization order matters:** keep the deferred `systems_ready` handshake when
  adding systems. Never assume another system's `_ready` or states exist early.
- **Adding a new system:**
  1. Create `systems/<name>/<name>_system.gd` with `class_name`.
  2. Add a `Node` child with that script to the entity scene (`player.tscn`), and a
     signal on the entity root if it needs input.
  3. In `_ready`, validate the parent, connect signals, pull data from the entity.
  4. In `_on_systems_ready`, get its FSM from the entity, create and wire states, add
     them to the FSM, then mark initialized. Add initialization/guards to `_physics_process`.
  5. If it introduces new states and/or data, update `AnimationSystem` and `data/`.
- **Adding a new state:** create the script under the system's `states/` folder,
  extend the system's state base, implement `_init(p_name)`, `enter`, `exit`,
  `update`, `tick`, `can_enter` only as needed, instantiate it in the system's
  `_on_systems_ready`, wire refs, and add the transition triggers in existing states.
- **Godot files:** commit `.uid` files alongside their scripts/scenes. Do not edit
  files under `.godot/` (ignored). Avoid hand-editing tilemap `PackedByteArray` data
  or large `.tscn`/`.tres` blobs unless necessary; prefer the Godot editor for scenes
  and animations.
- **Comments:** English is preferred; some older comments are in Spanish. Leave
  unrelated comments alone, but write new comments in English.
- **Git:** commit messages use `<ticket> <summary>`, e.g. `LG-6 ...`. Feature branches
  follow `feature_LG-<n>_<slug>` (e.g. `feature_LG-6_player-attack-state`). The human
  performs commits and pushes — see **Git ownership & safety** below.
- **End-of-feature deliverables:** at the end of every feature, the user will ask for two
  artifacts, and you should be ready to produce them:
  1. A **Pull Request Description** summarizing the branch's changes for the PR body.
  2. A **Release Note** describing what changed in the current branch — or, when on the
     `develop` branch, what `develop` changed compared to `main`.
- **Input actions** (defined in `project.godot`): `up/down/left/right` (WASD),
  `attack` (left mouse), `interact` (E), `dash` (Shift).
- **Physics layers:** 1 = `Player`, 5 = `Walls` (bit value 16). Player has
  `collision_mask = 16`; tilemap `physics_layer_0/collision_layer = 16`.

## Design principles

- **Start simple (YAGNI).** Write the smallest code that solves today's problem; refactor
  only when a real second use case forces it. Don't build abstraction for features that
  don't exist yet.
- **Composition over inheritance.** Entity + child-systems is the backbone of this project.
  Add a new system, state, or resource instead of deepening inheritance chains.
- **SOLID, applied to games.** One system/state = one responsibility (single). Extend by
  adding states/systems, not by editing existing ones (open). States stay interchangeable
  wherever the FSM expects a `State` (Liskov). States implement only the lifecycle hooks
  they need (interface segregation). Systems reach the entity/FSM through signals and base
  contracts, not each other's internals (dependency inversion / depend on contracts).
- **DDD, lightly.** Map the patterns onto the game rather than forcing backend shapes:
  `Entity` is the aggregate root, `MovementResource`/`AttackResource` are value objects
  (immutable tuning data), systems are domain services, states are domain behaviors. Keep
  domain logic free of presentation (animation) and input plumbing. "Repositories" only
  apply if persistence is ever added.
- **Contracts, not concrete types.** GDScript has no `interface` keyword, so express
  contracts with base classes + duck typing. The FSM already does this (`has_method("tick")`,
  `has_method("can_enter")`). Depend on the `State`/`MovementState`/`AttackState` contracts
  and probe capabilities with `has_method()` rather than `is <ConcreteClass>` when you can.

## Code style

- **Strict types everywhere.** Annotate every parameter and return type
  (`func change_state(new_state: State) -> void:`) and every member (`var fsm: FSM`).
  Use `:=` only where the type is obvious and stable.
- **Shallow control flow.** Nest `if`/loops at most 1 level deep (2 only when unavoidable).
  Flatten with early returns and extracted guards/helpers.
- **`match` over conditional chains.** Dispatch multi-way values with `match` (see
  `AnimationSystem._on_state_changed`). Avoid long `if`/`elif` chains and ternary
  operators — they hide intent. (GDScript has no `switch`; `match` is the tool.)
- **Immutability by default.** Don't mutate shared state in place. Treat `.tres` resources
  as read-only config: `duplicate()` before any per-instance change. Keep inputs/params as
  read-only locals.
- **Collections with intent.** Prefer typed `Array[Type]` / `Dictionary[Key, Value]`. When
  a collection grows behavior or invariants, wrap it in a dedicated class instead of passing
  bare arrays between systems.
- **No error-driven flow.** GDScript has no exceptions and no `try`/`catch`. Report
  unexpected problems with `push_error`/`push_warning`; signal expected outcomes via return
  values or signals. Never print an error for normal branching.

## Security & data safety

- This project currently has **no database and no network backend**, so there is no SQL
  surface today.
- If persistence or a backend is ever added: never build queries by raw string
  concatenation — use parameterized/builder APIs. The agent may only execute **read-only**
  queries (SELECT); stop and ask before any INSERT/UPDATE/DELETE/DDL/seeding or any write
  to storage.
- Never commit secrets, tokens, or credentials. Keep `.godot/` and generated/import caches
  out of git (already ignored).

## Git ownership & safety

- **Leave git to the human.** Do not commit, and never push, unless explicitly asked.
- **Never run destructive git commands without explicit permission** — anything that
  discards, overwrites, detaches, stashes, or silently replaces local work:
  `git reset --hard`, `git checkout -- <path>`, `git restore`, `git clean`, `git stash`,
  rebases that overwrite the working side, or pulling older file contents over uncommitted
  work.
- Before any such command, explain exactly what could be lost or overwritten and confirm
  the user understands the consequences.
- If there is any risk to uncommitted work from this session or prior user work, stop and
  ask first.
- Commit/branch naming is defined in **Project conventions** above; the human makes the
  commits.

## Game development principles

- **Separate data, logic, and presentation.** Tuning values live in `Resource` `.tres`;
  behavior in systems/states; visuals in `AnimationSystem`/scenes. Never hardcode magic
  numbers in logic — put them in resources.
- **Frame-rate independence.** Use `delta` for all time-based math; never assume a fixed
  FPS. Physics in `_physics_process`; input/visual polling in `_process`.
- **Decouple through signals.** Systems talk via entity signals and their own state
  machines, not by reaching into each other's internals (beyond the references wired at init).
- **Pool spawned objects.** Projectiles, enemies, pickups, and particles should be pooled
  (reuse/free-list), not instantiated and freed every frame.
- **Avoid per-frame allocations.** Don't build new Arrays/Dictionaries/objects inside
  `_process`/`_physics_process` hot paths; reuse buffers.
- **Isolate for verification.** Use `demos/` to exercise a system without the full game; a
  system should be reason-able without the whole scene tree.
- **Verify in-engine.** There is no automated test suite. After changes, run the smoke
  check (`godot --headless --path . --quit`) and play the main scene — "it parses" is not
  "it works."

## Known rough edges / watch-outs

- Each system updates only its own FSM (`MovementSystem` updates `movement_fsm`,
  `AttackSystem` updates `attack_fsm`), so states now tick once per physics frame. The
  old double-`fsm.update` rough edge is gone with the two-FSM split.
- `AttackResource.decelerate_speed` is currently unused (the attack state no longer
  decelerates velocity; the movement machine owns it). It is kept in the resource for
  tuning; remove it if it stays unused. `MoveState` still has a leftover unused
  `walk_left` signal — don't treat it as active architecture.
- `entities/entity.gd` and `data/entities/EntityResource.gd` are placeholders for a
  future generic entity/resource base.
- `demos/` scenes may lag behind system changes and are not the source of truth.
