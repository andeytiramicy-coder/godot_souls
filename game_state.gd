extends Node

signal souls_changed(amount: int)
signal stats_upgraded
signal bonfire_activated(pos: Vector3, title: String)
signal zone_entered(zone_name: String)

var souls: int = 150
var vigor: int = 1
var endurance: int = 1
var strength: int = 1
var weapon_bonus: float = 0.0
var killed_bosses: Array[String] = []
var last_bonfire_pos: Vector3 = Vector3(0.0, 1.2, 6.0)
var last_bonfire_name: String = "Храм Огня"
var current_zone: String = ""


func _ready() -> void:
	add_to_group("game_state")


func add_souls(amount: int) -> void:
	souls += amount
	souls_changed.emit(souls)


func get_upgrade_cost() -> int:
	var lvl := vigor + endurance + strength - 2
	return 100 + (lvl - 1) * 75


func get_max_hp() -> float:
	return 100.0 + (vigor - 1) * 25.0


func get_max_stamina() -> float:
	return 100.0 + (endurance - 1) * 20.0


func get_bonus_damage() -> float:
	return (strength - 1) * 6.0 + weapon_bonus


func upgrade_stat(stat_name: String) -> bool:
	var cost := get_upgrade_cost()
	if souls < cost:
		return false
	souls -= cost
	match stat_name:
		"vigor":
			vigor += 1
		"endurance":
			endurance += 1
		"strength":
			strength += 1
		_:
			souls += cost
			return false
	souls_changed.emit(souls)
	stats_upgraded.emit()
	return true


func set_bonfire(pos: Vector3, title: String) -> void:
	last_bonfire_pos = pos + Vector3(0.0, 1.2, 2.5)
	last_bonfire_name = title
	bonfire_activated.emit(pos, title)


func mark_boss_killed(boss_id: String, reward_souls: int) -> void:
	if boss_id not in killed_bosses:
		killed_bosses.append(boss_id)
		add_souls(reward_souls)


func enter_zone(zone_name: String) -> void:
	if current_zone != zone_name:
		current_zone = zone_name
		zone_entered.emit(zone_name)
