extends Control

@onready var start = $PanelContainer/VBoxContainer/Start
@onready var quit = $PanelContainer/VBoxContainer/Quit
@onready var bg = $AudioStreamPlayer
@onready var sfx = $SFX
@onready var clickSFX = $Click
@onready var stats_display = $StatsDisplay

@onready var health = $VBoxContainer/HBoxContainer/Health
@onready var agility =$VBoxContainer/HBoxContainer/Agility
@onready var power =$VBoxContainer/HBoxContainer2/Power
@onready var speed =$VBoxContainer/HBoxContainer2/Speed

@onready var cranks: Array = [health, agility, power, speed]

@export var hover: AudioStream
@export var confirm: AudioStream
@export var click: AudioStream
@export var error: AudioStream


var _busy := false

func _ready() -> void:
	sfx.stream = hover
	for button in [start, quit]:
		button.mouse_entered.connect(_play_hover_sound)
	start.pressed.connect(_start)
	quit.pressed.connect(_quit)
	
	health.level = RunStats.health
	agility.level = RunStats.agility
	power.level = RunStats.power
	speed.level = RunStats.speed
	
	if points_left() < 0:
		for c in cranks:
			c.level = c.min_level
	for c in cranks:
		c.level_changed.connect(_on_crank_changed)
		c.level_rejected.connect(_play_error_sound)
	_update_caps()

func _play_hover_sound() -> void:
	if _busy:
		return
	sfx.play()

func _play_confirm_sound() -> void: 
	clickSFX.stream = confirm
	clickSFX.play()
	await clickSFX.finished
func _play_error_sound() -> void:
	clickSFX.stream = error
	clickSFX.play()
	await clickSFX.finished
func _play_click_sound() -> void:
	clickSFX.stream = click
	clickSFX.play()
	await clickSFX.finished
func _start() -> void:
	RunStats.set_stats(health.level, agility.level, power.level, speed.level)	
	if _busy:
		return
	_busy = true
	await _play_confirm_sound()
	get_tree().change_scene_to_file("res://src/core/main/main.tscn")

func _quit() -> void:
	if _busy:
		return
	_busy = true
	await _play_confirm_sound()
	get_tree().quit()
func points_left() -> int:
	var spent := 0
	for c in cranks:
		spent += c.level - c.min_level
	return RunStats.total_points - spent
func _on_crank_changed(new_level: int) -> void:
	_update_caps(new_level)
	_play_click_sound()
func _update_caps(_new_level: int = 0) -> void:
	var left := points_left()
	for c in cranks:
		c.cap = mini(Crank.MAX, c.level + left)
	stats_display.text = "POINTS: %d  HP: %d AGI: %d POW: %d SPD: %d" % [
		left, health.level, agility.level, power.level, speed.level]
