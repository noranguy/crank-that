extends CanvasLayer

@onready var crank = $Crank
func update_health(new_health: int):
	crank.set_level(new_health)
