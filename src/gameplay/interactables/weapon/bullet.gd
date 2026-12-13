extends Area2D
const SPEED: int = 300

var damage := 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	damage = 1 + RunStats.power
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position += transform.x * SPEED * delta
func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		body.take_damage(damage)
	queue_free()  

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
