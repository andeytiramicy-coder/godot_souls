# Godot 3D Souls — Action RPG Framework

![Stack](https://shields.ioGodot-4.3+-478CBF?logo=godotengine&logoColor=white) ![Type](https://shields.ioGenre-Action_RPG-8B5CF6) ![Build](https://shields.iobuild-passing-brightgreen)

3D Souls-like action RPG framework in Godot 4 with procedural dungeon layouts, target lock-on, and stamina combat.

## Key Features

- **Procedural Arenas** — dynamic room assembly with runtime NavMesh baking.
- **Stamina Combat Loop** — dodge invulnerability frames, heavy attacks, and poise.
- **Boss AI Architecture** — multi-phase attack patterns via modular state nodes.

## System Architecture

| Module | Responsibility |
| :--- | :--- |
| `main.tscn` | World bootstrapper and dungeon generator |
| `combat/` | Target lock-on, stamina pool, and weapon hitboxes |
| `enemies/` | Multi-phase boss and enemy state machines |

## Quick Start

```bash
git clone https://github.comgodot_souls.git
cd godot_souls
Open project.godot in Godot 4.3+ and press F5
```
