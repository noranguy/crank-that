class_name PlayerRoom
extends Node
signal player_room_changed(room: Vector2i)

@export var dungeon: Dungeon

var current_room := Dungeon.NO_ROOM
var room_enemies: Dictionary = {}
var _enemies: Dictionary = {}  # Vector2i -> Array[Node]

@onready var player: Node2D = get_tree().get_first_node_in_group("Player")

func register_enemy(room: Vector2i, enemy: Node) -> void:
	_enemies.get_or_add(room, []).append(enemy)

func _wake_room(room: Vector2i) -> void:
	for enemy in _enemies.get(room, []):
		if is_instance_valid(enemy):
			enemy.activate()
	_enemies.erase(room)

func _physics_process(_delta: float) -> void:
	if player == null or dungeon == null:
		return
	var room := dungeon.get_room_at_global(player.global_position)
	if room == current_room:
		return
	current_room = room
	player_room_changed.emit(room)
	if room != Dungeon.NO_ROOM:
		_wake_room(room)
