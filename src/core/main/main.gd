extends Node

@onready var player = $Player
@onready var sword = $Sword
@onready var health_ui = $Health
@onready var dungeon = $Dungeon 
@onready var enemy_spawner = $EnemySpawner
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.health_changed.connect(health_ui.update_health)
	health_ui.update_health(player.health)
	player.global_position = dungeon.get_start_position()
	player.get_node("Camera2D").reset_smoothing()
	dungeon.print_combat_positions()
	enemy_spawner.spawn_enemies_in_room(3, dungeon.get_combat_room_rects()[0])
