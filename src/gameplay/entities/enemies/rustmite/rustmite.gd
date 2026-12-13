extends CharacterBody2D
# crank to 11, it gets faster and bigger explosion
enum EnemyState {IDLE, PATROL, CHASE, FUSE, DEAD, EXPLODE}
var state: EnemyState = EnemyState.IDLE

@onready var anim = $AnimationPlayer
@onready var sfx = $sfx
@onready var player = get_tree().get_first_node_in_group("Player")
@onready var detection = $Detection
@onready var hitflah = $hitflash
@onready var fx = $fx

@export var health = 1
@export var speed : float = 75.0
@export var wander_speed : float = 35.0

const WANDER_TIME = 1.5
const PAUSE_CHANCE = 0.3
const EXPLOSION_TIME = 2.0

var dir := Vector2.ZERO
var facing := "down"
var wander_timer := 0.0
var explosion_timer := 0.0

const DIRECTIONS = {
	Vector2.UP: "up", Vector2.DOWN: "down",
	Vector2.LEFT: "left", Vector2.RIGHT: "right"
}

func _ready() -> void:
	detection.body_entered.connect(_on_detection_body_entered)
	detection.body_exited.connect(_on_detection_body_exited)
	anim.play("idle/down")

func _physics_process(delta: float) -> void:
	match state:
		EnemyState.IDLE: pass
		EnemyState.PATROL: handle_patrol(delta)
		EnemyState.CHASE: handle_chase(delta)
		EnemyState.FUSE: handle_fuse(delta)
		EnemyState.DEAD: handle_death(delta)
		EnemyState.EXPLODE: pass

# states
func handle_idle(_delta:float) ->void:
	velocity = Vector2.ZERO
	
func handle_patrol(delta: float) -> void:
	wander_timer -= delta
	if wander_timer <= 0.0:
		_pick_wander_direction()

	velocity = dir * wander_speed
	_play_move_anim()
	move_and_slide()

func handle_chase(_delta: float) -> void:
	if not is_instance_valid(player):
		state = EnemyState.PATROL
		return

	dir = (player.global_position - global_position).normalized()
	velocity = dir * speed
	_play_move_anim()
	move_and_slide()

	if _player_in_range():
		_start_fuse()

func handle_fuse(delta: float) -> void:
	# keep chasing while the fuse burns (delete this block to make it stand still)
	if _player_in_range():
		dir = (player.global_position - global_position).normalized()
		velocity = dir * speed
		_play_move_anim()
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		anim.play("idle/"+facing)

	explosion_timer -= delta
	if explosion_timer <= 0.0:
		explode()

func handle_death(_delta: float) -> void:
	queue_free()
# helpers

func _pick_wander_direction() -> void:
	wander_timer = WANDER_TIME
	if randf() < PAUSE_CHANCE:
		dir = Vector2.ZERO
	else:
		dir = DIRECTIONS.keys().pick_random()

func _play_move_anim() -> void:
	if dir == Vector2.ZERO:
		velocity = Vector2.ZERO
		anim.play("idle/" + facing)
		return
	if abs(dir.x) > abs(dir.y):
		facing = "right" if dir.x > 0 else "left"
	else:
		facing = "down" if dir.y > 0 else "up"
	anim.play("run/" + facing)

func _start_fuse() -> void:
	explosion_timer = EXPLOSION_TIME
	state = EnemyState.FUSE
	sfx.play()
	fx.play("detected")

func explode() -> void:
	state = EnemyState.EXPLODE
	velocity = Vector2.ZERO
	if _player_in_range():
		player.take_damage()
	if anim.has_animation("explode"):
		anim.play("explode")
		await anim.animation_finished
	queue_free()
func take_damage(damage: int) -> void:
	hitflah.play("hitflash")
	health -= damage
	if health <= 0:
		state = EnemyState.DEAD
func activate() -> void:
	state = EnemyState.PATROL

# detect

func _on_detection_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and state in [EnemyState.PATROL, EnemyState.IDLE]:
		state = EnemyState.CHASE
		speed = 100

func _on_detection_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player") and state == EnemyState.CHASE:
		state = EnemyState.IDLE
		speed = 75

func _player_in_range() -> bool:
	for body in detection.get_overlapping_bodies():
		if body.is_in_group("Player"):
			return true
	return false
