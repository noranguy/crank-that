extends CharacterBody2D

signal health_changed(new_health: int)

@onready var anim = $AnimationPlayer
const SPEED = 300.0
var alive : bool = true

@export var health = 3
var max_health = 11
var facing := "right"
var last_horizontal := "right"
func _ready():
	update_health_display()
	anim.play("RESET")
	
func _get_input():
	var input_direction = Input.get_vector("left", "right","up", "down")
	velocity = input_direction * SPEED
	if input_direction != Vector2.ZERO:
		if input_direction.x != 0:
			last_horizontal = "right" if input_direction.x > 0 else "left"
		if abs(input_direction.x) > abs(input_direction.y):
			facing = last_horizontal
		else:
			facing = "down" if input_direction.y > 0 else "up"
		anim.play("run/"+facing)
	else:
		anim.play("idle/"+last_horizontal)
func _physics_process(_delta: float) -> void:
	_get_input()
	move_and_slide()
func take_damage():
	if health >0:
		health -= 1;
		update_health_display()
func update_health_display():
	health_changed.emit(health)
	print(health)
