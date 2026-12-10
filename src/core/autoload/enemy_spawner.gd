extends Node2D

@onready var SWORD_SCENE = preload("res://src/gameplay/entities/enemies/sword/sword.tscn")
func spawn_enemies_in_room(number: int, rect: Rect2) -> void:
	for i in number:
		spawn_enemy(get_random_point_in_room(rect))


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
