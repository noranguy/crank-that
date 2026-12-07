extends CanvasLayer

@onready var tics = $Tics
func update_health(new_health: int):
	var tic_to_load = clampi(new_health, 0, 11)
	var texture = load("res://assets/ui/health/" + str(tic_to_load) + ".png")
	tics.texture = texture
