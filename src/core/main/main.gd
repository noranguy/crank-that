extends Node

@onready var player = $Player
@onready var health_ui = $Health
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	player.health_changed.connect(health_ui.update_health)
	health_ui.update_health(player.health)
