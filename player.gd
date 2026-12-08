extends CharacterBody3D

signal stats_changed(hp: float, max_hp: float, stamina: float, max_stamina: float, estus: int)
signal parried(attacker_pos: Vector3)
signal died
=== END
<<< FIND
var is_blocking: bool = false
var combo_step: int = 0
=== REPLACE
var is_blocking: bool = false
var parry_timer: float = 0.0
var combo_step: int = 0
=== END
<<< FIND
func _physics_process(delta: float) -> void:
    if hp <= 0.0: return
    if not is_on_floor(): velocity.y -= gravity * delta
    if stamina_regen_delay > 0.0: stamina_regen_delay -= delta
=== REPLACE
func _physics_process(delta: float) -> void:
    if hp <= 0.0: return
    if parry_timer > 0.0: parry_timer = max(0.0, parry_timer - delta)
    if not is_on_floor(): velocity.y -= gravity * delta
    if stamina_regen_delay > 0.0: stamina_regen_delay -= delta
=== END
<<< FIND
func _handle_actions() -> void:
    is_blocking = Input.is_action_pressed("block") and not is_dodging and not is_attacking and stamina > 5.0
    if shield_mesh: shield_mesh.position.z = -0.65 if is_blocking else -0.45
=== REPLACE
func _handle_actions() -> void:
    var wants_block := Input.is_action_pressed("block") and not is_dodging and not is_attacking and stamina > 5.0
    if wants_block and not is_blocking:
        parry_timer = 0.22
    is_blocking = wants_block
    if not is_blocking:
        parry_timer = 0.0
    if shield_mesh: shield_mesh.position.z = -0.65 if is_blocking else -0.45
=== END
<<< FIND
func take_damage(amount: float, attacker_pos: Vector3) -> void:
    if is_invulnerable or hp <= 0.0: return
    var dmg := amount
    if is_blocking and (-visual.global_transform.basis.z.normalized()).dot((attacker_pos - global_position).normalized()) > 0.3 and stamina >= amount * 0.6:
        _spend_stamina(amount * 0.6)
        dmg = amount * 0.15
    hp = max(0.0, hp - dmg)
=== REPLACE
func take_damage(amount: float, attacker_pos: Vector3) -> void:
    if is_invulnerable or hp <= 0.0: return
    var facing_attacker := (-visual.global_transform.basis.z.normalized()).dot((attacker_pos - global_position).normalized()) > 0.3
    if is_blocking and facing_attacker and parry_timer > 0.0:
        parry_timer = 0.0
        stamina = min(max_stamina, stamina + 25.0)
        _emit_stats()
        parried.emit(attacker_pos)
        for grp in ["boss", "enemy"]:
            for unit in get_tree().get_nodes_in_group(grp):
                if unit is Node3D and unit.global_position.distance_to(attacker_pos) < 1.5:
                    if unit.has_method("stun"):
                        unit.stun(1.5)
                    elif unit.has_method("take_damage"):
                        unit.take_damage(15.0)
        return
    var dmg := amount
    if is_blocking and facing_attacker and stamina >= amount * 0.6:
        _spend_stamina(amount * 0.6)
        dmg = amount * 0.15
    hp = max(0.0, hp - dmg)

@export var move_speed: float = 6.0
@export var dodge_speed: float = 13.0
@export var max_hp: float = 100.0
@export var max_stamina: float = 100.0
@export var estus_charges: int = 3

var hp: float = max_hp
var stamina: float = max_stamina
var is_dodging: bool = false
var is_invulnerable: bool = false
var is_attacking: bool = false
var is_blocking: bool = false
var combo_step: int = 0
var dodge_dir: Vector3 = Vector3.FORWARD
var stamina_regen_delay: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

@onready var visual: Node3D = $Visual
@onready var sword_pivot: Node3D = $Visual/SwordPivot
@onready var hitbox: Area3D = $Visual/SwordPivot/Hitbox
@onready var shield_mesh: Node3D = $Visual/ShieldMesh


func _ready() -> void:
    add_to_group("player")
    hitbox.monitoring = false
    hitbox.body_entered.connect(func(b):
        if b.is_in_group("boss") and b.has_method("take_damage"):
            var gs := get_tree().get_first_node_in_group("game_state")
            var bonus: float = gs.get_bonus_damage() if gs and gs.has_method("get_bonus_damage") else 0.0
            b.take_damage(26.0 + combo_step * 8.0 + bonus)
    )
    _emit_stats()


func _physics_process(delta: float) -> void:
    if hp <= 0.0: return
    if not is_on_floor(): velocity.y -= gravity * delta
    if stamina_regen_delay > 0.0: stamina_regen_delay -= delta
    elif stamina < max_stamina and not is_dodging and not is_attacking:
        stamina = min(max_stamina, stamina + (12.0 if is_blocking else 28.0) * delta)
        _emit_stats()

    _handle_actions()
    if is_dodging:
        velocity.x = dodge_dir.x * dodge_speed
        velocity.z = dodge_dir.z * dodge_speed
    elif not is_attacking:
        var dir := _get_move_dir()
        var spd := move_speed * (0.55 if is_blocking else 1.0)
        velocity.x = dir.x * spd
        velocity.z = dir.z * spd
        if dir.length() > 0.1:
            visual.rotation.y = lerp_angle(visual.rotation.y, atan2(-dir.x, -dir.z), 12.0 * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, 20.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, 20.0 * delta)
    move_and_slide()


func _get_move_dir() -> Vector3:
    var inp := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var cam := get_viewport().get_camera_3d()
    var basis := cam.global_transform.basis if cam else global_transform.basis
    return (Vector3(basis.x.x, 0, basis.x.z).normalized() * inp.x + Vector3(basis.z.x, 0, basis.z.z).normalized() * inp.y).normalized()


func _handle_actions() -> void:
    is_blocking = Input.is_action_pressed("block") and not is_dodging and not is_attacking and stamina > 5.0
    if shield_mesh: shield_mesh.position.z = -0.65 if is_blocking else -0.45
    if Input.is_action_just_pressed("dodge") and not is_dodging and not is_attacking and stamina >= 25.0:
        _start_dodge()
    elif Input.is_action_just_pressed("attack") and not is_dodging and not is_attacking and stamina >= 20.0:
        _start_attack()
    elif Input.is_action_just_pressed("heal") and not is_dodging and not is_attacking and estus_charges > 0 and hp < max_hp:
        estus_charges -= 1
        hp = min(max_hp, hp + 45.0)
        _emit_stats()


func _start_dodge() -> void:
    _spend_stamina(25.0)
    is_dodging = true
    is_invulnerable = true
    var d := _get_move_dir()
    dodge_dir = d if d.length() > 0.1 else -visual.global_transform.basis.z.normalized()
    visual.rotation.y = atan2(-dodge_dir.x, -dodge_dir.z)
    create_tween().tween_property(visual, "rotation:x", -TAU, 0.38)
    await get_tree().create_timer(0.28).timeout
    is_invulnerable = false
    await get_tree().create_timer(0.12).timeout
    visual.rotation.x = 0.0
    is_dodging = false


func _start_attack() -> void:
    _spend_stamina(20.0)
    is_attacking = true
    combo_step = (combo_step + 1) % 2
    hitbox.monitoring = true
    var ang := -1.1 if combo_step == 1 else 1.1
    sword_pivot.rotation.y = ang
    var tw := create_tween()
    tw.tween_property(sword_pivot, "rotation:y", -ang, 0.24)
    await tw.finished
    hitbox.monitoring = false
    sword_pivot.rotation.y = 0.0
    is_attacking = false


func take_damage(amount: float, attacker_pos: Vector3) -> void:
    if is_invulnerable or hp <= 0.0: return
    var dmg := amount
    if is_blocking and (-visual.global_transform.basis.z.normalized()).dot((attacker_pos - global_position).normalized()) > 0.3 and stamina >= amount * 0.6:
        _spend_stamina(amount * 0.6)
        dmg = amount * 0.15
    hp = max(0.0, hp - dmg)
    _emit_stats()
    if hp <= 0.0: died.emit()


func _spend_stamina(cost: float) -> void:
    stamina = max(0.0, stamina - cost)
    stamina_regen_delay = 0.85
    _emit_stats()


func _emit_stats() -> void:
    stats_changed.emit(hp, max_hp, stamina, max_stamina, estus_charges)
