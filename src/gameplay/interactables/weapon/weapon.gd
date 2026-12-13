extends Node2D

const bullet = preload("res://src/gameplay/interactables/weapon/Bullet.tscn")

@onready var muzzle: Marker2D = $Marker2D
@onready var sfx: AudioStreamPlayer2D = $AudioStreamPlayer2D
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees <270:
		scale.y = -scale.x #bad script handaling dw about it
	else:
		scale.y = scale.x
	if Input.is_action_just_pressed("fire"):
		sfx.play()
		var bullet_instance = bullet.instantiate()
		get_tree().root.add_child(bullet_instance)
		bullet_instance.global_position = muzzle.global_position
		bullet_instance.rotation = rotation
