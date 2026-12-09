# ⚔️ Godot 3D Souls (`godot_souls`)

3D Action-RPG прототип в духе **Dark Souls** на движке **Godot 4** (Forward Plus) со строгой типизацией на **GDScript**, процедурной генерацией биомов и архитектуры, системой костров, выносливости, перекатов с фреймами неуязвимости и сражениями с боссами.

---

## ✨ Основные механики и особенности

- **Боевая система Souls-like (`player.gd`)**:
  - Серии атак мечом с расходом выносливости (`stamina`) и задержкой её восстановления.
  - Перекаты (`dodge`) с окном неуязвимости (`is_invulnerable`) и плавной анимацией через `Tween`.
  - Блокирование щитом (`block`) с направленным поглощением урона и расходом выносливости.
  - Фляги Эстуса (`estus_charges`) для восстановления здоровья.
  - Система захвата цели (`lock_on`) и динамическая камера (`camera_rig.gd`).
- **Процедурный мир и биомы**:
  - Центральный хаб **«Храм Огня»** (`mega_world.gd`) с точкой возрождения и отдыха у костра (`bonfire_point.gd`).
  - Генераторы локаций: замок (`biome_castle.gd`), подземелье (`biome_dungeon.gd`), лес (`biome_forest.gd`), лабиринт (`biome_maze.gd`), цитадель (`citadel_builder.gd`) и уровневый дизайн (`souls_level_design.gd`).
- **Враги и боссы (`boss.gd`, `enemy_mob.gd`)**:
  - ИИ противников с телеграфированием атак, преследованием и получением урона с учётом бонусов прокачки (`game_state.gd`).
- **Процедурная графика и эффекты**:
  - Генерация PBR-текстур (`pbr_textures.gd`), органических моделей (`organic_models.gd`), лавовых шейдеров (`lava_shader.gd`), атмосферных частиц (`atmosphere_vfx.gd`) и боевого VFX (`vfx_manager.gd`).
  - Полноценный RPG-интерфейс (`rpg_hud.gd`, `hud.gd`) с индикаторами HP, выносливости, зарядов Эстуса, душ и названиями локаций.

---

## 🎮 Управление

| Действие | Клавиша / Кнопка |
| :--- | :--- |
| Движение | `W` `A` `S` `D` |
| Перекат (уклонение) | `Space` |
| Атака мечом | `ЛКМ` (Левая кнопка мыши) |
| Блок щитом | `ПКМ` (Правая кнопка мыши) |
| Использовать Эстус (лечение) | `R` |
| Захват цели (Lock-on) | `Q` |

---

## 🏗 Структура проекта

```text
godot_souls/
├── project.godot             # Конфигурация проекта Godot 4 (Forward Plus) и карта ввода
├── main.tscn                 # Главная игровая сцена
├── player.gd                 # Контроллер персонажа: движение, комбо, блок, перекаты, Эстус
├── camera_rig.gd             # Управление камерой и захват цели
├── boss.gd / enemy_mob.gd    # Логика боссов и рядовых противников
├── game_state.gd             # Состояние игры, души, прокачка и сохранение последнего костра
├── bonfire_point.gd          # Механика костров и возрождения
├── mega_world.gd             # Сборка центрального хаба («Храм Огня») и контроль границ мира
├── world_builder.gd          # Общая генерация игрового пространства и окружения
├── citadel_builder.gd        # Построение цитадели и архитектурных элементов
├── architecture_builder.gd   # Генератор колонн, стен, арок и построек
├── biome_*.gd                # Модули биомов (castle, dungeon, forest, maze)
├── souls_level_design.gd     # Расстановка врагов, костров и переходов между зонами
├── humanoid_rig.gd           # Процедурный риг гуманоидных персонажей
├── char_animator.gd          # Процедурная анимация движений и ударов
├── pbr_textures.gd           # Процедурная генерация материалов и текстур
├── lava_shader.gd            # Шейдер лавы и световых эффектов
├── vfx_manager.gd            # Управление эффектами ударов, искр и попаданий
├── atmosphere_vfx.gd         # Атмосферные эффекты, туман и освещение
├── graphics_setup.gd         # Настройка рендера, теней и постобработки
└── rpg_hud.gd / hud.gd       # Игровой интерфейс (HP, стамина, Эстус, баннеры локаций)
```

---

## 🚀 Запуск проекта

1. Установите **Godot Engine 4.3+** (проект сконфигурирован с поддержкой `Forward Plus`).
2. Откройте Godot Project Manager, нажмите **Import** и выберите файл `project.godot` из корня репозитория.
3. Нажмите **F5** (или кнопку **Play**) для запуска главной сцены `res://main.tscn`.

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
