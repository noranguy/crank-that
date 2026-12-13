extends Control

@onready var start = $PanelContainer/VBoxContainer/Start
@onready var quit = $PanelContainer/VBoxContainer/Quit
@onready var bg = $AudioStreamPlayer
@onready var sfx = $SFX
@onready var clickSFX = $Click

@export var hover: AudioStream
@export var confirm: AudioStream
@export var click: AudioStream

var _busy := false

func _ready() -> void:
	RunStats.award_loss()
	print("Gameloss ready")
	sfx.stream = hover
	for button in [start, quit]:
		button.mouse_entered.connect(_play_hover_sound)
	start.pressed.connect(_start)
	quit.pressed.connect(_quit)
	start.gui_input.connect(func(e): if e is InputEventMouseButton: print("gui_input: ", e.button_index, " pressed=", e.pressed))
	start.pressed.connect(func(): print("pressed signal"))

func _play_hover_sound() -> void:
	if _busy:
		return
	sfx.play()

func _play_confirm_sound() -> void: 
	clickSFX.stream = confirm
	clickSFX.play()
	await clickSFX.finished

func _play_click_sound() -> void:
	clickSFX.stream = click
	clickSFX.play()
	await clickSFX.finished
func _start() -> void:
	get_tree().change_scene_to_file("res://src/ui/intro/TitleScreen.tscn")

func _quit() -> void:
	get_tree().quit()
