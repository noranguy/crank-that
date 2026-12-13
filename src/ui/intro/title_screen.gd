extends Control

@onready var start = $PanelContainer/VBoxContainer/Start
@onready var quit = $PanelContainer/VBoxContainer/Quit
@onready var bg = $AudioStreamPlayer
@onready var sfx = $SFX
@onready var clickSFX = $Click

@onready var health = $VBoxContainer/HBoxContainer/Health
@onready var agility =$VBoxContainer/HBoxContainer/Agility
@onready var power =$VBoxContainer/HBoxContainer2/Power
@onready var speed =$VBoxContainer/HBoxContainer2/Speed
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

func _play_hover_sound() -> void:
	if _busy:
		return
	sfx.play()

func _play_click_sound() -> void: 
	clickSFX.play()
	await clickSFX.finished

func _start() -> void:
	RunStats.set_stats(health.level, agility.level, power.level, speed.level)	
	if _busy:
		return
	_busy = true
	await _play_click_sound()
	get_tree().change_scene_to_file("res://src/core/main/main.tscn")

func _quit() -> void:
	if _busy:
		return
	_busy = true
	await _play_click_sound()
	get_tree().quit()
