extends CharacterBody2D

enum EnemyState {IDLE, CHASE, ATTACK, HIT, DEAD}
var state: EnemyState = EnemyState.IDLE
@onready var anim = $AnimationPlayer
@onready var player = get_tree().get_first_node_in_group("Player")
@onready var detection = $Detection
@onready var fx = $fx
@export var health = 3
@export var speed : float = 75.0
var facing := "right"
func _ready() -> void:
	anim.play("idle/right")

func _physics_process(delta: float) -> void:
	match state:
		EnemyState.IDLE: handle_idle(delta)
		EnemyState.CHASE: handle_chase(delta)
		EnemyState.ATTACK: handle_attack(delta)
		EnemyState.HIT: handle_hit(delta)
		EnemyState.DEAD: handle_dead(delta)

func handle_idle(delta:float) -> void:
	pass
func handle_chase(delta:float) -> void:
	var direction = (player.position - position).normalized();
	velocity = direction * speed
	if direction.x > 0:
		anim.play("run/left")
	else:
		anim.play("run/right")
	move_and_slide()
func handle_attack(delta:float) -> void:
	pass
func handle_hit(delta:float) -> void:
	pass
func handle_dead(delta:float) -> void:
	pass
func activate() ->void:
	state = EnemyState.CHASE

func _check_player_contact():
	if detection.has_overlapping_bodies():
		fx.play("detected")
