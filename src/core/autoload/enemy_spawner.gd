extends Node
enum TYPE {SWORD, RUSTMITE, TANK}

@onready var SWORD_SCENE = preload("res://src/gameplay/entities/enemies/sword/Sword.tscn")
@onready var RUSTMITE_SCENE = preload("res://src/gameplay/entities/enemies/rustmite/Rustmite.tscn")
@onready var TANK_SCENE = preload("res://src/gameplay/entities/enemies/tank/Tank.tscn")

@export var dungeon: Dungeon
@export var player_room: PlayerRoom

var enemies : Array
func _ready() -> void:
	enemies.append(SWORD_SCENE)
	enemies.append(RUSTMITE_SCENE)
	enemies.append(TANK_SCENE)
func spawn_all() -> void:
	for room in dungeon.get_rooms_of_type(Dungeon.RoomType.COMBAT):
		spawn_enemies_in_room(room, randi_range(1, 3), TYPE.SWORD)
		spawn_enemies_in_room(room, randi_range(1, 4), TYPE.RUSTMITE)
		spawn_enemies_in_room(room, randi_range(0, 2), TYPE.TANK)
func spawn_enemies_in_room(room: Vector2i, number: int, type: TYPE ) -> void:
	var rect := dungeon.get_room_global_rect(room)
	var enemy_scene
	if type == TYPE.SWORD:
		enemy_scene = SWORD_SCENE
	elif type == TYPE.RUSTMITE:
		enemy_scene = RUSTMITE_SCENE
	elif type == TYPE.TANK:
		enemy_scene = TANK_SCENE
	else:
		return
	for i in number:
		var enemy := spawn_enemy(get_random_point_in_room(rect), enemy_scene)
		player_room.register_enemy(room, enemy)

func spawn_enemy(pos: Vector2, scene: PackedScene) -> Node2D:
	var enemy: CharacterBody2D = scene.instantiate()
	add_child(enemy)
	enemy.global_position = pos
	return enemy


func get_random_point_in_room(rect: Rect2, margin: float = 16.0) -> Vector2:
	var inner := rect.grow(-margin)
	return Vector2(
		randf_range(inner.position.x, inner.end.x),
		randf_range(inner.position.y, inner.end.y)
	)
