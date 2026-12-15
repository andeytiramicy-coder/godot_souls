# ⚔️ Godot Souls — 3D Action-RPG

[![Godot Engine](https://shields.io)](https://godotengine.org)
[![GDScript](https://shields.io)](https://godotengine.org)
[![Genre](https://shields.io)](https://github.com)
[![License](https://shields.io)](LICENSE)

[🇷🇺 Русская версия (README.ru.md)](README.ru.md)

**Godot Souls** is a dark-fantasy 3D Souls-like Action-RPG built on **Godot 4** using strictly typed **GDScript**. The project features procedural 3D architecture and biome generation, third-person stamina-based combat, boss encounters, bonfire checkpoints, and custom shaders/VFX.

---

## 🎮 Key Features

### ⚔️ Souls-like Combat & Character System
- **Third-Person Player Controller (`player.gd`, `camera_rig.gd`):** Lock-on camera rig, dodge rolling, stamina management, light/heavy melee attacks, and healing flasks.
- **Procedural Humanoid Rig & Animation (`humanoid_rig.gd`, `char_animator.gd`):** Code-driven skeletal assembly and state-based combat animations.
- **Enemies & Boss Encounters (`enemy_mob.gd`, `boss.gd`):** AI state machines with aggro detection, attack telegraphs, combo patterns, and multi-phase boss fights.
- **Bonfire Checkpoints & State (`bonfire_point.gd`, `game_state.gd`):** Resting mechanics, enemy respawning, soul/currency tracking, and progression persistence.
- **RPG HUD (`hud.gd`, `rpg_hud.gd`):** Health, stamina, boss health bars, soul counters, and interaction prompts.

### 🏰 Procedural World, Biomes & Architecture
- **Seamless Mega-World (`mega_world.gd`, `world_builder.gd`, `souls_level_design.gd`):** Interconnected dark-fantasy regions with verticality, shortcuts, and atmospheric level design.
- **Architectural Generators (`architecture_builder.gd`, `citadel_builder.gd`):** Procedural gothic structures, arches, pillars, battlements, bridges, and grand citadels.
- **Distinct Biomes:**
  - **Castle (`biome_castle.gd`):** Fortified walls, courtyards, and stone keeps.
  - **Dungeon (`biome_dungeon.gd`):** Underground corridors, cells, and torch-lit chambers.
  - **Forest (`biome_forest.gd`):** Dark woodlands with procedural organic foliage and trees (`organic_models.gd`).
  - **Maze (`biome_maze.gd`):** Labyrinthine ruins with traps and hidden loot.

### ✨ Shaders, PBR Materials & Atmosphere
- **Procedural PBR Textures (`pbr_textures.gd`):** Runtime-generated albedo, normal, and roughness maps for stone, metal, and terrain.
- **Custom Shaders & Lighting (`lava_shader.gd`, `graphics_setup.gd`, `world_polish.gd`):** Animated molten lava, volumetric fog, post-processing, and dynamic shadows.
- **Atmosphere & Combat VFX (`atmosphere_vfx.gd`, `vfx_manager.gd`):** Particle embers, weapon trails, hit sparks, bonfire flames, and ambient dust.

---

## 🕹️ Controls

| Action | Input |
| :--- | :--- |
| **Move** | `W A S D` |
| **Camera / Look** | `Mouse` |
| **Lock-On Target** | `Middle Click` / `Q` |
| **Light Attack** | `Left Click` |
| **Heavy Attack** | `Shift + Left Click` / `Right Click` |
| **Dodge / Roll** | `Space` |
| **Use Healing Flask** | `R` |
| **Interact / Rest at Bonfire** | `E` |

---

## 🚀 Getting Started

1. Install **Godot Engine 4.x** (Standard GDScript edition).
2. Clone the repository:
   git clone https://github.com
3. Open **Godot Project Manager**, click **Import**, and select `project.godot`.
4. Press `F5` to launch `main.tscn`.

---

## 📄 License

Distributed under the **MIT License**. See [LICENSE](LICENSE) for details.

## 📂 Архитектура проекта

```text
godot_souls/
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
├── citadel_builder.gd
├── enemy_mob.gd
├── game_state.gd
├── graphics_setup.gd
├── hud.gd
├── humanoid_rig.gd
├── lava_shader.gd
├── main.tscn
├── mega_world.gd
├── organic_models.gd
├── pbr_textures.gd
├── player.gd
├── project.godot
├── README.md
├── README.ru.md
├── REPORT_UPDATE.html
├── rpg_hud.gd
├── souls_level_design.gd
├── vfx_manager.gd
├── world_builder.gd
└── world_polish.gd
```
