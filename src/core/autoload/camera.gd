class_name RoomCamera
extends Camera2D

@export var dungeon: Dungeon
@export var player_room: PlayerRoom
@export var speed := 600.0 # pan speed
@export var zoom_smoothing := 4.0   # higher = snappier zoom
@export var base_zoom := 1.0 # zoom for rooms that already fit
@export var margin := Vector2(32, 20)  # extra world pixels shown around the room

var _target_pos: Vector2
var _target_zoom := Vector2.ONE
var _first_room := true


func _ready() -> void:
	_target_pos = global_position
	_target_zoom = zoom
	player_room.player_room_changed.connect(_on_room_changed)


func _on_room_changed(room: Vector2i) -> void:
	if room == Dungeon.NO_ROOM:
		return  # corridor
	var rect := dungeon.get_room_global_rect(room)
	_target_pos = rect.get_center()
	_target_zoom = _zoom_to_fit(rect)
	if _first_room:
		global_position = _target_pos
		zoom = _target_zoom
		_first_room = false


func _zoom_to_fit(rect: Rect2) -> Vector2:
	var view := get_viewport_rect().size
	var needed := rect.size + margin * 2.0
	var fit := minf(view.x / needed.x, view.y / needed.y)
	var z = 1.0 / ceilf(1.0 / fit) # only zoom OUT
	return Vector2(z, z)

func _process(delta: float) -> void:
	global_position = global_position.move_toward(_target_pos, speed * delta)
	zoom = zoom.lerp(_target_zoom, 1.0 - exp(-zoom_smoothing * delta)) #smooth
