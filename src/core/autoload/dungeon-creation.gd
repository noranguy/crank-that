extends Node2D

@export var _dimensions : Vector2i = Vector2i(5,5)
@export var _start : Vector2i = Vector2i(-1,0) # random x by default 
@export var _crit_path_length : int = 7
@export var _branches : int = 3
@export var _branch_length : Vector2i = Vector2i(1,4)
var dungeon : Array
var _branch_candidates : Array[Vector2i]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_init_dungeon() 
	_place_entrance()
	_generate_path(_start,_crit_path_length, "C")
	_generate_branches()
	_print_dungeon()

func _init_dungeon() -> void:
	# making 2d array to store room of dungeon
	for x in _dimensions.x:
		dungeon.append([])
		for y in _dimensions.y:
			dungeon[x].append(0)
func _place_entrance() -> void:
	if _start.x < 0 or _start.x >= _dimensions.x:
		_start.x = randi_range(0, _dimensions.x-1)
	if _start.y < 0 or _start.y >= _dimensions.y:
		_start.y = randi_range(0, _dimensions.y-1)
	dungeon[_start.x][_start.y] = "S"
func _generate_path(from: Vector2i, l : int, marker : String) -> bool:
	if l == 0: 
		return true
	var current : Vector2i = from
	var dir : Vector2i
	match randi_range(0,3):
		0: dir = Vector2i.UP
		1: dir = Vector2i.RIGHT
		2: dir = Vector2i.LEFT
		3: dir = Vector2i.DOWN
	for i in 4:
		if(current.x +dir.x >=0 and current.x +dir.x <_dimensions.x and 
		current.y+dir.y >=0 and current.y +dir.y <_dimensions.y and 
		not dungeon[current.x+dir.x][current.y+dir.y]):
			current += dir
			dungeon[current.x][current.y] = marker
			if(l >1): # last room in not a branch
				_branch_candidates.append(current)
			if _generate_path(current, l-1, marker):
				return true
			else:
				# failed meaning reversing changes, not enough empty rooms
				_branch_candidates.erase(current)
				dungeon[current.x][current.y] = 0
				current -= dir
		# changing directions, reversing x and y and using negative
		dir = Vector2(dir.y, -dir.x)
	return false
func _generate_branches() -> void:
	var branches_created : int  = 0
	var candidate : Vector2i
	while branches_created < _branches and _branch_candidates.size():
		candidate = _branch_candidates[randi_range(0, _branch_candidates.size()-1)]
		if _generate_path(candidate, randi_range(_branch_length.x, _branch_length.y),str(branches_created+1)):
			branches_created += 1
		else:
			_branch_candidates.erase(candidate)
func _print_dungeon() -> void:
	var dungeon_as_string : String = ""
	for y in range(_dimensions.y -1, -1, -1):
		for x in _dimensions.x:
			if dungeon[x][y]:
				dungeon_as_string += "[" + str(dungeon[x][y]) + "]"
			else:
				dungeon_as_string += "   "
		dungeon_as_string += '\n'
	print(dungeon_as_string)
