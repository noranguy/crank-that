class_name Crank
extends Control

signal level_changed(new_level: int)
signal level_rejected
enum Stat { HEALTH, AGILITY, POWER, SPEED }

const TICS_PATH := "res://assets/ui/crank/%d.png"
const MAX := 11
const PALETTE: ColorPalette = preload("res://assets/tres/ui/crank.tres")

static var _textures: Array[Texture2D] = []
var cap := MAX
@export var stat: Stat = Stat.HEALTH: set = set_stat
@export var min_level: int = 1
@export_range(0, 11) var level: int = 0: set = set_level

@onready var tics = $Tics
@onready var plus = $Plus
@onready var minus = $Minus

func _ready() -> void:
	plus.pressed.connect(_add)
	minus.pressed.connect(_sub)
	if _textures.is_empty():
		for i in range(MAX + 1):
			_textures.append(load(TICS_PATH % i) as Texture2D)
	_apply_color()
	_refresh()

func set_stat(value: Stat) -> void:
	stat = value
	if is_node_ready():
		_apply_color()

func set_level(value: int) -> void:
	var new_level := clampi(value, min_level, cap)
	if new_level == level:
		if value != level:
			level_rejected.emit()
		return
	level = new_level
	if is_node_ready():
		_refresh()
	level_changed.emit(level)

func _apply_color() -> void:
	if stat < PALETTE.colors.size():
		tics.modulate = PALETTE.colors[stat]

func _refresh() -> void:
	tics.texture = _textures[level]
func _add() -> void:
	level += 1
func _sub() -> void:
	level -= 1
	
