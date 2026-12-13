extends CharacterBody2D

signal health_changed(new_health: int)

enum STATE {IDLE, RUN, DASH, DEAD}
@onready var anim = $AnimationPlayer
@onready var hurtbox = $Hurtbox
@onready var fx = $FX
@onready var sfx_walk = $SFX/Walk
@onready var sfx_dodge = $SFX/Dodge
@onready var sfx_damage = $SFX/Damage
@onready var weapon = $Weapon

const SPEED = 300.0
const DASH_SPEED = 500.0
const DASH_TIME = 0.2 # make this an ability to change length
const DASH_COOLDOWN = 0.3 # make ability to change cooldown
const INVINCIBLE_TIME = 0.5

var state : STATE = STATE.IDLE
var facing := "right"
var alive : bool = true
var dash_timer := 0.0
var dash_cooldown_timer := 0.0
var dash_direction := Vector2.ZERO

var invincible_timer := 0.0

var max_health = 11
var health = 5
var power = 0
var agility := DASH_COOLDOWN
var speed := SPEED
func _ready():
	_apply_stats()
	update_health_display()
	anim.play("RESET")
	
func _physics_process(delta: float) -> void:
	if state == STATE.DEAD:
		return   # nothing runs once dead, including move_and_slide()

	dash_cooldown_timer = max(dash_cooldown_timer - delta, 0.0)
	invincible_timer = max(invincible_timer - delta, 0.0)
	_check_enemy_contact()
	match state:
		STATE.IDLE:
			_state_idle()
		STATE.RUN:
			_state_run()
		STATE.DASH:
			_state_dash(delta)
	if is_inside_tree():
		move_and_slide()
func _state_idle():
	velocity = Vector2.ZERO
	anim.play("idle/"+facing)
	if _try_dash():
		return
	if _get_move_input() != Vector2.ZERO:
		_change_state(STATE.RUN)
func _state_run():
	var dir = _get_move_input()
	if dir == Vector2.ZERO:
		sfx_walk.stop()
		_change_state(STATE.IDLE)
		return

	_update_facing(dir)
	velocity = dir * speed
	anim.play("run/" + facing)
	if not sfx_walk.playing:
		sfx_walk.play()
	_try_dash()
func _state_dash(delta: float):
	velocity = dash_direction * DASH_SPEED
	dash_timer -= delta
	if dash_timer <= 0.0:
		_set_dash_collision(false)
		dash_cooldown_timer = agility
		_change_state(STATE.RUN if _get_move_input() != Vector2.ZERO else STATE.IDLE)
func _state_dead():
	velocity = Vector2.ZERO
func _set_dash_collision(dashing: bool):
	set_collision_mask_value(2, not dashing)   # player ignores enemies
	set_collision_layer_value(1, not dashing)  # enemies ignore player
func _change_state(new_state: STATE):
	state = new_state

func _try_dash() -> bool:
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0.0:
		var dir = _get_move_input()
		dash_direction = dir if dir != Vector2.ZERO else _facing_to_vector()
		_update_facing(dash_direction)
		dash_timer = DASH_TIME
		anim.play("dash/" + facing)
		sfx_walk.stop()
		sfx_dodge.play()
		_set_dash_collision(true)
		_change_state(STATE.DASH)
		return true
	return false

func _get_move_input() -> Vector2:
	return Input.get_vector("left", "right", "up", "down")

func _update_facing(dir: Vector2):
	if dir.x != 0:
		if dir.x >0:
			facing = "right"
			weapon.position = Vector2(20,0)

		else:
			facing = "left"
			weapon.position = Vector2(-20,0)
	elif dir.y != 0:
		facing = "down" if dir.y > 0 else "up"
func _facing_to_vector() -> Vector2:
	match facing:
		"right": return Vector2.RIGHT
		"left": return Vector2.LEFT
		"up": return Vector2.UP
		_: return Vector2.DOWN
		
# Health and damage
func take_damage():
	if state == STATE.DEAD or state == STATE.DASH or invincible_timer > 0.0:
		return
	health -= 1
	invincible_timer = INVINCIBLE_TIME
	sfx_damage.play()
	fx.play("hitflash")
	update_health_display()
	if health <= 0:
		_die()
func _die() -> void:
	if state == STATE.DEAD:
		return
	state = STATE.DEAD
	velocity = Vector2.ZERO
	sfx_walk.stop()
	hurtbox.set_deferred("monitoring", false)
	await get_tree().create_timer(0.8).timeout
	get_tree().change_scene_to_file("res://src/ui/GameScene/GameOver.tscn")
func update_health_display():
	health_changed.emit(health)
	print(health)
func _check_enemy_contact():
	if invincible_timer > 0.0 or state == STATE.DASH:
		return
	if hurtbox.has_overlapping_bodies():
		take_damage()
func _apply_stats() -> void:
	health = max(1, RunStats.health)
	speed = SPEED * (1.0 + RunStats.speed * 0.1)
	agility = DASH_COOLDOWN * (1.0 - RunStats.agility * 0.1)
	power = RunStats.power
