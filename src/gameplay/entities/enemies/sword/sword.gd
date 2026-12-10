extends CharacterBody2D

@onready var anim = $AnimationPlayer
@onready var player = get_tree().get_first_node_in_group("Player")
@export var health = 3
@export var speed : float = 75.0
var facing := "right"
func _ready() -> void:
	anim.play("idle/right")

func _physics_process(delta: float) -> void:
	var direction = (player.position - position).normalized();
	velocity = direction * speed
	if direction.x > 0:
		anim.play("run/left")
	else:
		anim.play("run/right")
	move_and_slide()
