extends Node

var health := 5
var agility := 0
var power := 0
var speed := 0

func set_stats(h: int, a: int, p: int, s: int) -> void:
	health = h
	agility = a
	power = p
	speed = s
