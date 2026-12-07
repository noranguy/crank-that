extends Node

@onready var player = $Player
@onready var health_ui = $Health
@onready var dungeon = $Dungeon 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.health_changed.connect(health_ui.update_health)
	health_ui.update_health(player.health)
	player.global_position = dungeon.get_start_position()
	player.get_node("Camera2D").reset_smoothing()
