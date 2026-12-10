extends Node

@onready var SWORD_SCENE = preload("res://src/gameplay/entities/enemies/sword/Sword.tscn")
@export var dungeon: Dungeon
@export var player_room: PlayerRoom

func spawn_enemies_in_room(room: Vector2i, number: int) -> void:
	var rect := dungeon.get_room_global_rect(room)
	for i in number:
		var enemy := spawn_enemy(get_random_point_in_room(rect))
		player_room.register_enemy(room, enemy)

func spawn_all() -> void:
	for room in dungeon.get_rooms_of_type(Dungeon.RoomType.COMBAT):
		spawn_enemies_in_room(room, randi_range(1, 2))

func spawn_enemy(pos: Vector2) -> Node2D:
	var enemy: CharacterBody2D = SWORD_SCENE.instantiate()
	add_child(enemy)
	enemy.global_position = pos
	return enemy


func get_random_point_in_room(rect: Rect2, margin: float = 16.0) -> Vector2:
	var inner := rect.grow(-margin)
	return Vector2(
		randf_range(inner.position.x, inner.end.x),
		randf_range(inner.position.y, inner.end.y)
	)
