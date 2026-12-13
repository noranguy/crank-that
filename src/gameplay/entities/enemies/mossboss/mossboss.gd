extends CharacterBody2D

signal died

enum State { IDLE, CHASE, BEAM_CHARGE, BEAM_FIRE, DEAD }
var state: State = State.IDLE

@export var health := 30
@export var chase_speed := 70.0
@export var wander_speed := 40.0
@export var chase_time := 2.0
@export var beam_charge_time := 1.0
@export var beam_fire_time := 0.6

@onready var player = get_tree().get_first_node_in_group("Player")
@onready var anim = $AnimationPlayer
@onready var fx = $fx
@onready var beam = $Beam
@onready var beam_sprite = $Beam/AnimatedSprite2D
@onready var beam_hitbox = $Beam/Hitbox
@onready var beam_shape = $Beam/Hitbox/CollisionShape2D
@onready var sfx = $sfx

var state_timer := 0.0
var facing := "down"
var dir := Vector2.ZERO
var wander_timer := 0.0
var spawn_timer := 0.0
var spawned_this_wave := 0
var minions: Array = []
var beam_hit := false

func _ready() -> void:
	beam.visible = false
	beam_hitbox.monitoring = false
	_setup_beam_hitbox()
	anim.play("idle/down")

# size the hitbox from the beam art so they always match
func _setup_beam_hitbox() -> void:
	var tex: Texture2D = beam_sprite.sprite_frames.get_frame_texture("fire", 0)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(tex.get_width(), tex.get_height() * 0.5)
	beam_shape.shape = shape
	beam_shape.position = Vector2(tex.get_width() / 2.0, 0)

func activate() -> void:
	_start_chase()

func _physics_process(delta: float) -> void:
	state_timer -= delta
	match state:
		State.CHASE: _chase()
		State.BEAM_CHARGE: _beam_charge()
		State.BEAM_FIRE: _beam_fire()

# ---------- Chase ----------
func _start_chase() -> void:
	state = State.CHASE
	state_timer = chase_time

func _chase() -> void:
	if not is_instance_valid(player):
		return
	dir = (player.global_position - global_position).normalized()
	velocity = dir * chase_speed
	_play_move_anim()
	move_and_slide()
	if state_timer <= 0.0:
		_start_beam()

# ---------- Beam ----------
func _start_beam() -> void:
	state = State.BEAM_CHARGE
	state_timer = beam_charge_time
	velocity = Vector2.ZERO
	anim.play("idle/" + facing)
	beam.visible = true
	beam_sprite.play("charge")

func _beam_charge() -> void:
	# track the player then lock aim for the last 0.3s 
	if state_timer > 0.3 and is_instance_valid(player):
		beam.rotation = (player.global_position - global_position).angle()
	if state_timer <= 0.0:
		state = State.BEAM_FIRE
		state_timer = beam_fire_time
		beam_hit = false
		beam_sprite.play("fire")
		beam_hitbox.set_deferred("monitoring", true)

func _beam_fire() -> void:
	sfx.play()
	if not beam_hit:
		for body in beam_hitbox.get_overlapping_bodies():
			if body.is_in_group("Player"):
				body.take_damage()
				beam_hit = true   # one hit per beam
				break
	if state_timer <= 0.0:
		beam.visible = false
		beam_hitbox.set_deferred("monitoring", false)


func take_damage(damage: int) -> void:
	if state == State.DEAD:
		return

	health -= damage
	if fx.has_animation("hitflash"):
		fx.play("hitflash")
	if health <= 0:
		_die()

func _die() -> void:
	state = State.DEAD
	velocity = Vector2.ZERO
	beam.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	for m in minions:
		if is_instance_valid(m) and m.has_method("take_damage"):
			m.take_damage(9999)
	died.emit()
	if anim.has_animation("explode"):
		anim.play("explode")
		await anim.animation_finished
	queue_free()


func _play_move_anim() -> void:
	if dir == Vector2.ZERO:
		anim.play("idle/" + facing)
		return
	if abs(dir.x) > abs(dir.y):
		facing = "right" if dir.x > 0 else "left"
	else:
		facing = "down" if dir.y > 0 else "up"
	anim.play("idle/" + facing)
