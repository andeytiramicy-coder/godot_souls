# Godot Souls — 3D Action RPG Framework

![Godot Engine](https://img.shields.io/badge/godot_souls-active-2EA043)
![GDScript](https://img.shields.io/badge/godot_souls-active-2EA043)
![Architecture](https://img.shields.io/badge/godot_souls-active-2EA043)
![License](https://img.shields.io/badge/godot_souls-active-2EA043)

> **Modular 3D Souls-Like Action RPG foundation built for Godot 4.** Combines deterministic procedural dungeon assembly, dynamic runtime NavMesh baking, stamina-driven melee combat with invulnerability frames, soft/hard target lock-on, and multi-phase boss state machines.

---

## Key Features

- **Procedural 3D Dungeon Generation:** Assembles multi-room layouts, corridors, doorways, and vertical arenas from modular `PackedScene` room tiles using seeded spatial graph placement and overlap collision validation.
- **Dynamic Runtime NavMesh Baking:** Generates and updates `NavigationRegion3D` meshes immediately after procedural level stitching so enemies and bosses traverse newly connected rooms without pre-baked static geometry.
- **Stamina-Driven Combat & Hitboxes:** Implements light/heavy attack combos, dodge-rolling with configurable i-frames (`Area3D` hurtbox toggling), poise/stagger thresholds, and stamina regeneration cooldowns.
- **Z-Targeting & Camera Lock-On:** Smoothly interpolates spring-arm camera framing around locked targets (`RayCast3D` line-of-sight checks), supports seamless target switching by screen angle, and switches player movement between free-look and strafing modes.
- **Multi-Phase Boss AI State Machines:** Drives complex boss encounters via hierarchical finite state machines (FSM) with HP-threshold phase transitions, telegraph animations, combo chaining, and distance-weighted attack selection.
- **Data-Driven Weapon & Entity Stats:** Decouples weapon movesets, damage scaling, stamina costs, and boss phase parameters into reusable Godot `Resource` definitions for rapid balancing.

---

## Architecture

| Subsystem | Core Nodes / Classes | Responsibility & Data Flow |
| :--- | :--- | :--- |
| **World & Dungeon Builder** | `Node3D`, `GridMap`, `PackedScene` | Places room modules from seed, resolves doorway sockets, spawns enemy/boss encounter triggers, and emits `level_generated`. |
| **Navigation & Pathfinding** | `NavigationRegion3D`, `NavigationAgent3D` | Rebakes `NavigationMesh` geometry at runtime post-generation and computes obstacle-avoiding paths for hostile AI agents. |
| **Player Locomotion** | `CharacterBody3D`, `SpringArm3D` | Handles grounded/airborne physics, camera-relative movement, sprint drains, and dodge-roll impulse vectors. |
| **Combat & Hit Detection** | `Area3D`, `CollisionShape3D`, `AnimationTree` | Synchronizes weapon `HitBox` activation frames with `HurtBox` receivers, calculates damage/poise reduction, and enforces i-frame windows. |
| **Stamina & Attribute Pool** | `Node` / Custom `Resource` | Tracks HP, Stamina, Poise, and Estus/healing charges; broadcasts `stat_changed` signals to HUD bars and blocks actions when depleted. |
| **Target Lock-On Controller** | `Camera3D`, `Marker3D`, `RayCast3D` | Queries enemies in frustum/radius, validates unobstructed visibility, rotates camera pivot toward target anchor, and renders reticle UI. |
| **Boss State Machine** | `Node` (FSM), `AnimationPlayer` | Evaluates distance, cooldowns, and health ratios to transition across `Idle`, `Chase`, `ComboAttack`, `Staggered`, and `PhaseTransition` states. |
| **HUD & Encounter UI** | `CanvasLayer`, `ProgressBar`, `Control` | Displays player vitality/stamina gauges, boss health bars with phase markers, lock-on reticles, and death/victory banners. |

---

## Quick Start

### 1. Prerequisites

- **Godot Engine 4.2+** (Standard GDScript build; Forward+ or Mobile renderer supported).
- **Git** (optional, for version control and cloning).

### 2. Opening the Project

1. Launch **Godot 4** Project Manager.
2. Click **Import** and select `C:\Projects\godot_souls\project.godot`.
3. Click **Import & Edit** to let Godot import 3D meshes, materials, and script class caches.

### 3. Running & Testing

Press **F5** (or click **Run Project**) in the Godot Editor to boot the main scene, generate a seeded dungeon, and spawn the player character.

| Input Action | Keyboard / Mouse | Gamepad | Combat / Movement Function |
| :--- | :--- | :--- | :--- |
| `move_forward/back/left/right` | `W` `A` `S` `D` | Left Stick | Directional movement / strafing when locked |
| `camera_look` | Mouse Move | Right Stick | Orbit camera / flick to switch locked target |
| `dodge_roll` | `Space` | `B` / `Circle` | Consume stamina to dodge with i-frames |
| `sprint` | `Shift` (Hold) | `B` / `Circle` (Hold) | High-speed run with continuous stamina drain |
| `light_attack` | `Left Click` | `RB` / `R1` | Fast combo slash sequence |
| `heavy_attack` | `Right Click` | `RT` / `R2` | High-poise-damage charged strike |
| `target_lock` | `Middle Click` / `Q` | `R3` (Right Stick Click) | Toggle Z-target lock-on to nearest enemy |
| `heal` | `R` | `X` / `Square` | Consume healing flask charge |

### 4. Customizing Dungeon Seeds & Boss Phases

```gdscript
# Example: Configuring procedural generation and boss phase thresholds via exported properties
@export var generation_seed: int = 42069
@export var max_room_count: int = 14
@export var phase_two_hp_ratio: float = 0.55
@export var phase_three_hp_ratio: float = 0.25
```

---

## Project Structure

```text
godot_souls/
├── .backups/
│   ├── main.tscn.190209.bak
│   ├── main.tscn.190537.bak
│   ├── main.tscn.190853.bak
│   ├── main.tscn.191518.bak
│   ├── main.tscn.192049.bak
│   ├── main.tscn.192519.bak
│   ├── main.tscn.192938.bak
│   ├── mega_world.gd.192626.bak
│   ├── mega_world.gd.192926.bak
│   ├── organic_models.gd.191609.bak
│   ├── player.gd.182911.bak
│   ├── player.gd.190526.bak
│   ├── README.md.112112.bak
│   ├── README.md.112757.bak
│   ├── README.md.174901.bak
│   ├── README.md.205512.bak
│   ├── README.ru.md.112806.bak
│   ├── rpg_hud.gd.182946.bak
│   ├── souls_level_design.gd.192134.bak
│   └── souls_level_design.gd.192210.bak
├── .gitignore
├── architecture_builder.gd
├── atmosphere_vfx.gd
├── biome_castle.gd
├── biome_dungeon.gd
├── biome_forest.gd
├── biome_maze.gd
├── bonfire_point.gd
├── boss.gd
├── camera_rig.gd
├── char_animator.gd
├── char_animator.gd.bak
├── citadel_builder.gd
├── enemy_mob.gd
├── game_state.gd
├── graphics_setup.gd
├── graphics_setup.gd.bak
├── hud.gd
├── humanoid_rig.gd
├── lava_shader.gd
├── main.tscn
├── main.tscn.bak
├── mega_world.gd
├── organic_models.gd
├── pbr_textures.gd
├── player.gd
├── project.godot
├── PROJECT_CONTEXT.txt
├── README.md
├── README.ru.md
├── REPORT_UPDATE.html
├── rpg_hud.gd
├── souls_level_design.gd
├── study_code.txt
├── tasks.txt
├── vfx_manager.gd
├── world_builder.gd
└── world_polish.gd
```

---

## Development Guidelines

- **Signal-Driven Decoupling:** UI gauges, audio cues, and camera shake handlers subscribe to entity signals (`damaged`, `stamina_depleted`, `phase_changed`) rather than polling node paths every frame.
- **Physics Frame Determinism:** All `CharacterBody3D` velocity updates, `NavigationAgent3D` path queries, and hitbox overlaps execute inside `_physics_process(delta)` for frame-rate-independent combat feel.
- **NavMesh Rebuild Order:** Ensure room collision shapes are finalized in the scene tree before invoking `NavigationRegion3D.bake_navigation_mesh()` during procedural level initialization.
