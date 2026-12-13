extends Node

@onready var player = $Player
@onready var HUD = $HUD
@onready var dungeon = $Dungeon 
@onready var enemy_spawner = $EnemySpawner
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.health_changed.connect(HUD.update_health)
	HUD.update_health(player.health)
	player.global_position = dungeon.get_start_position()
	dungeon.print_combat_positions()
	enemy_spawner.spawn_all()
	enemy_spawner.boss_defeated.connect(_on_boss_defeated)
	
func _on_boss_defeated() -> void:
	get_tree().change_scene_to_file("res://src/ui/GameScene/GameWin.tscn")
