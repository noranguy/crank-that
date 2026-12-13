extends CharacterBody2D

enum EnemyState {IDLE, CHASE,DEAD}
var state: EnemyState = EnemyState.IDLE
@onready var anim = $AnimationPlayer
@onready var hitflash = $hitflash

@onready var player = get_tree().get_first_node_in_group("Player")
@export var health = 10
@export var speed : float = 60

var dir := Vector2.ZERO
var facing := "down"
const DIRECTIONS = {
	Vector2.UP: "up", Vector2.DOWN: "down",
	Vector2.LEFT: "left", Vector2.RIGHT: "right"
}
func _ready() -> void:
	anim.play("idle/down")
	hitflash.play("RESET")

func _physics_process(delta: float) -> void:
	match state:
		EnemyState.IDLE: pass
		EnemyState.CHASE: handle_chase(delta)
		EnemyState.DEAD: handle_dead(delta)


func handle_chase(_delta:float) -> void:
	dir = (player.global_position - global_position).normalized()
	velocity = dir * speed
	_play_move_anim()
	move_and_slide()

func handle_dead(_delta:float) -> void:
	queue_free()
func _play_move_anim() -> void:
	if dir == Vector2.ZERO:
		velocity = Vector2.ZERO
		anim.play("idle/" + facing)
		return
	if abs(dir.x) > abs(dir.y):
		facing = "right" if dir.x > 0 else "left"
	else:
		facing = "down" if dir.y > 0 else "up"
	anim.play("attack/" + facing)
func activate() ->void:
	state = EnemyState.CHASE
func take_damage(damage: int) -> void:
	health -= damage
	hitflash.play("hitflash")
	if health <= 0:
		state = EnemyState.DEAD
