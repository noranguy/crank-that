extends Node

const SAVE_PATH := "user://progress.cfg"
var total_points := 5 
var health := 3
var agility := 0
var power := 0
var speed := 0

const WIN_POINTS := 3
const LOSS_POINTS := 1

func award_win() -> void:
	add_points(WIN_POINTS)

func award_loss() -> void:
	add_points(LOSS_POINTS)
func _ready() -> void:
	load_progress()

func add_points(amount: int) -> void:
	total_points += amount
	save_progress()

func set_stats(h: int, a: int, p: int, s: int) -> void:
	health = h
	agility = a
	power = p
	speed = s
	save_progress()

func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "total_points", total_points)
	cfg.set_value("progress", "health", health)
	cfg.set_value("progress", "agility", agility)
	cfg.set_value("progress", "power", power)
	cfg.set_value("progress", "speed", speed)
	cfg.save(SAVE_PATH)

func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return   # no save yet
	total_points = cfg.get_value("progress", "total_points", total_points)
	health = cfg.get_value("progress", "health", health)
	agility = cfg.get_value("progress", "agility", agility)
	power = cfg.get_value("progress", "power", power)
	speed = cfg.get_value("progress", "speed", speed)
