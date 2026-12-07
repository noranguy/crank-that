extends Node2D

@export var _dimensions : Vector2i = Vector2i(5,5)
@export var _start : Vector2i = Vector2i(-1,0) # random x by default 
@export var _crit_path_length : int = 7
@export var _branches : int = 3
@export var _branch_length : Vector2i = Vector2i(1,4)

@onready var floor_layer : TileMapLayer = $Floor
@onready var wall_layer : TileMapLayer = $Walls

const ROOM_SIZE := Vector2i(9,7)
const GAP := Vector2i(4,3)
const CORRIDOR_WIDTH = 3
const WALL_THICKNESS = 3

const FLOOR_TILE := Vector2i(6, 3)
var floor_cells : Dictionary = {}
var wall_cells : Dictionary = {}

var dungeon : Array
var _branch_candidates : Array[Vector2i]

var connections : Dictionary = {} # Vector2i -> Array[Vector2i]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_init_dungeon()
	_place_entrance()
	_generate_path(_start, _crit_path_length, "C")
	_generate_branches()
	_print_dungeon()
	_build_tile_grid()
	_build_walls()
	_draw_dungeon()

func _connect_rooms(a: Vector2i, b:Vector2i) -> void:
	if not connections.has(a): connections[a] = []
	if not connections.has(b): connections[b] = []
	connections[a].append(b)
	connections[b].append(a)
func _disconnect_rooms(a: Vector2i, b:Vector2i) -> void:
	connections[a].erase(b)
	connections[b].erase(a)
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
		var next := current + dir
		if(next.x >=0 and next.x <_dimensions.x and 
		next.y >=0 and next.y <_dimensions.y and 
		not dungeon[next.x][next.y]):
			_connect_rooms(current,next)
			dungeon[next.x][next.y] = marker
			if(l >1): # last room in not a branch
				_branch_candidates.append(next)
			if _generate_path(next, l-1, marker):
				return true
			else:
				# failed meaning reversing changes, not enough empty rooms
				_branch_candidates.erase(next)
				_disconnect_rooms(current,next)
				dungeon[next.x][next.y] = 0
		# changing directions, reversing x and y and using negative
		dir = Vector2i(dir.y, -dir.x)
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
func _build_tile_grid() -> void:
	floor_cells.clear()
	wall_cells.clear()
	var stride := ROOM_SIZE + GAP
	for x in _dimensions.x:
		for y in _dimensions.y:
			if not dungeon[x][y]:
				continue
			var room := Vector2i(x, y)
			var origin := room * stride
			for rx in ROOM_SIZE.x:
				for ry in ROOM_SIZE.y:
					floor_cells[origin + Vector2i(rx, ry)] = true
			for other : Vector2i in connections.get(room, []):
				if other.x > x or other.y > y:
					_carve_corridor(room, other, stride)


func _carve_corridor(a: Vector2i, b: Vector2i, stride: Vector2i) -> void:
	var half = CORRIDOR_WIDTH / 2
	var origin := a * stride
	if b.x > a.x:  # horizontal
		var cy := origin.y + ROOM_SIZE.y / 2
		for tx in range(origin.x + ROOM_SIZE.x, b.x * stride.x):
			for ty in range(cy - half, cy + half + 1):
				floor_cells[Vector2i(tx, ty)] = true
	else:          # vertical
		var cx := origin.x + ROOM_SIZE.x / 2
		for ty in range(origin.y + ROOM_SIZE.y, b.y * stride.y):
			for tx in range(cx - half, cx + half + 1):
				floor_cells[Vector2i(tx, ty)] = true
func _build_walls() -> void:
	var frontier : Array = floor_cells.keys()
	var known = floor_cells.duplicate()
	for layer in WALL_THICKNESS:
		var next_frontier : Array = []
		for cell : Vector2i in frontier:
			for dx in range(-1, 2):
				for dy in range(-1, 2):
					var n := cell + Vector2i(dx, dy)
					if not known.has(n):
						known[n] = true
						wall_cells[n] = true
						next_frontier.append(n)
		frontier = next_frontier
func _draw_dungeon() -> void:
	floor_layer.clear()
	wall_layer.clear()

	var ts := floor_layer.tile_set
	var source_id := ts.get_source_id(0)   # first atlas source in the TileSet

	for cell : Vector2i in floor_cells.keys():
		floor_layer.set_cell(cell, source_id, FLOOR_TILE)
	wall_layer.set_cells_terrain_connect(wall_cells.keys(), 0, 1)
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
func get_start_position() -> Vector2:
	var stride := ROOM_SIZE + GAP
	var center_cell := _start * stride + ROOM_SIZE / 2
	return floor_layer.to_global(floor_layer.map_to_local(center_cell))
