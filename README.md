# 🔥 Godot Souls — 3D Action-RPG с процедурным миром на Godot 4

![Godot 4](https://shields.io)
![GDScript](https://shields.io)
![Procedural Generation](https://shields.io)

3D Action-RPG прототип в духе **Dark Souls** на движке **Godot 4** (Forward Plus) со строгой типизацией на **GDScript**, процедурной генерацией биомов и монументальной архитектуры, системой костров, выносливости, перекатов с фреймами неуязвимости и многофазными боссами.

---

### ✨ Ключевые возможности

* **🗺 Процедурный бесшовный мир и 4 уникальных биома (`mega_world.gd` + `world_builder.gd`):**
  * **Тёмный лес (`biome_forest.gd`)**, **Цитадель и замки (`biome_castle.gd` + `citadel_builder.gd`)**, **Подземелья (`biome_dungeon.gd`)** и **Лабиринт (`biome_maze.gd`)** с процедурными PBR-текстурами (`pbr_textures.gd`) и шейдерами лавы (`lava_shader.gd`).
* **⚔️ Боевая система Souls-like (`player.gd` + `boss.gd` + `enemy_mob.gd`):**
  * Комбо-атаки, блокирование, парирование, перекаты с i-frames, захват цели (`camera_rig.gd`), управление выносливостью и боссы с несколькими фазами поведения.
* **🔥 Система костров и прогрессии (`bonfire_point.gd` + `game_state.gd`):**
  * Активация костров для сохранения точки возрождения, восполнения фляг исцеления и возрождения противников в локации.
* **✨ Атмосфера и визуальные эффекты (`atmosphere_vfx.gd` + `vfx_manager.gd`):**
  * Динамическое освещение, туман, частицы огня/искр и процедурная анимация персонажей (`humanoid_rig.gd` + `char_animator.gd`).

---

### ⚡ Запуск проекта

1. **Клонируйте репозиторий:**
   git clone https://github.com

2. **Откройте в Godot 4:**
   Запустите **Godot 4.2+**, импортируйте файл `project.godot` из папки `godot_souls` и нажмите **F5**.

---

### 👤 Автор

* **Разработчик:** Иван ([https://github.com](https://github.com))
* **Telegram для связи:** [@aoriastra](https://t.me)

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
├── REPORT_UPDATE.html
├── rpg_hud.gd
├── souls_level_design.gd
├── vfx_manager.gd
├── world_builder.gd
└── world_polish.gd
```
