class_name Dungeon
extends Node

enum RoomType { START, COMBAT, INTERACT, BOSS }

@export var _dimensions : Vector2i = Vector2i(5,5)
@export var _start : Vector2i = Vector2i(-1,4) # random x by default 
@export var _crit_path_length : int = 4
@export var _branches : int = 3
@export var _branch_length : Vector2i = Vector2i(1,2)
@export_range(0.0, 1.0) var _combat_branch_chance : float = 0.25 # chance a branch is a fight room instead

@onready var floor_layer : TileMapLayer = $Floor
@onready var wall_layer : TileMapLayer = $Walls

# Each type picks a random size from its list.
const ROOM_SIZES := {
	RoomType.START: [Vector2i(11, 9)],
	RoomType.COMBAT: [Vector2i(21, 13), Vector2i(17, 11), Vector2i(19, 11)],
	RoomType.INTERACT: [Vector2i(11, 9), Vector2i(13, 11)],
	RoomType.BOSS: [Vector2i(21, 13)],
}
const GAP := Vector2i(3,3)
const CORRIDOR_WIDTH = 3
const WALL_THICKNESS = 3
const NO_ROOM := Vector2i(-1, -1)
const FLOOR_TILE := Vector2i(6, 3)

var floor_cells : Dictionary = {}
var wall_cells : Dictionary = {}

var dungeon : Array
var _branch_candidates : Array[Vector2i]
var _crit_end := Vector2i(-1, -1)
var _cell : Vector2i  # size of one grid cell (largest room + GAP)

var connections : Dictionary = {} # Vector2i -> Array[Vector2i]
var room_types : Dictionary = {}  # Vector2i -> RoomType
var room_sizes : Dictionary = {}  # Vector2i -> Vector2i

func _ready() -> void:
	_cell = _compute_cell()
	_init_dungeon()
	_place_entrance()
	_generate_path(_start, _crit_path_length, "C")
	_generate_branches()
	_assign_rooms()
	_print_dungeon()
	_build_tile_grid()
	_build_walls()
	_draw_dungeon()

# largest room size + GAP, gives tile stride between grid cells
func _compute_cell() -> Vector2i:
	var m := Vector2i.ZERO
	for t in ROOM_SIZES:
		for s : Vector2i in ROOM_SIZES[t]:
			m = Vector2i(maxi(m.x, s.x), maxi(m.y, s.y))
	return m + GAP # stride
# two way connection between two neighboring rooms
func _connect_rooms(a: Vector2i, b:Vector2i) -> void:
	if not connections.has(a): connections[a] = []
	if not connections.has(b): connections[b] = []
	connections[a].append(b)
	connections[b].append(a)
# removes
func _disconnect_rooms(a: Vector2i, b:Vector2i) -> void:
	connections[a].erase(b)
	connections[b].erase(a)
# builds empty 2D grid and stores marker
func _init_dungeon() -> void:
	for x in _dimensions.x:
		dungeon.append([])
		for y in _dimensions.y:
			dungeon[x].append(0)
# placing random start cell if out of bounds, marked with S
func _place_entrance() -> void:
	if _start.x < 0 or _start.x >= _dimensions.x:
		print("random x")
		_start.x = randi_range(0, _dimensions.x-1)
	if _start.y < 0 or _start.y >= _dimensions.y:
		_start.y = randi_range(0, _dimensions.y-1)
		print("random y")
	dungeon[_start.x][_start.y] = "S"
# generating path to boss/ next floor of length l, backtracking if needed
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
			if l == 1 and marker == "C":
				_crit_end = next # end of the critical path -> boss room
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
# side branches off random path rooms until _branches have been made
func _generate_branches() -> void:
	var branches_created : int  = 0
	var candidate : Vector2i
	while branches_created < _branches and _branch_candidates.size():
		candidate = _branch_candidates[randi_range(0, _branch_candidates.size()-1)]
		if _generate_path(candidate, randi_range(_branch_length.x, _branch_length.y),str(branches_created+1)):
			branches_created += 1
		else:
			_branch_candidates.erase(candidate)

# Decide what each room is and how big it is.
func _assign_rooms() -> void:
	room_types.clear()
	room_sizes.clear()
	# Decide per-branch whether it is a combat branch, so a whole branch shares a type.
	var combat_branch : Dictionary = {}
	for b in range(1, _branches + 1):
		combat_branch[str(b)] = randf() < _combat_branch_chance
	for x in _dimensions.x:
		for y in _dimensions.y:
			if not dungeon[x][y]:
				continue
			var room := Vector2i(x, y)
			var marker := str(dungeon[x][y])
			var t : RoomType
			if marker == "S":
				t = RoomType.START
			elif marker == "C":
				t = RoomType.BOSS if room == _crit_end else RoomType.COMBAT
			else: # branch rooms
				t = RoomType.COMBAT if combat_branch.get(marker, false) else RoomType.INTERACT
			room_types[room] = t
			var options : Array = ROOM_SIZES[t]
			room_sizes[room] = options[randi() % options.size()]

# Fills floor cells with every room's floor and carves cooridors
func _build_tile_grid() -> void:
	floor_cells.clear()
	wall_cells.clear()
	for room : Vector2i in room_types.keys():
		var rect := get_room_rect(room)
		for rx in rect.size.x:
			for ry in rect.size.y:
				floor_cells[rect.position + Vector2i(rx, ry)] = true
		for other : Vector2i in connections.get(room, []):
			if other.x > room.x or other.y > room.y: # carve each corridor once
				_carve_corridor(room, other)

# Corridor runs center-to-center, so it works for any combination of room sizes.
func _carve_corridor(a: Vector2i, b: Vector2i) -> void:
	var half := CORRIDOR_WIDTH / 2
	var ca := _room_center(a)
	var cb := _room_center(b)
	var x0 := mini(ca.x, cb.x) - half
	var x1 := maxi(ca.x, cb.x) + half
	var y0 := mini(ca.y, cb.y) - half
	var y1 := maxi(ca.y, cb.y) + half
	for tx in range(x0, x1 + 1):
		for ty in range(y0, y1 + 1):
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
	var letters := {
		RoomType.START: "S", RoomType.COMBAT: "F",
		RoomType.INTERACT: "I", RoomType.BOSS: "B",
	}
	var dungeon_as_string : String = ""
	for y in range(_dimensions.y -1, -1, -1):
		for x in _dimensions.x:
			var room := Vector2i(x, y)
			if room_types.has(room):
				dungeon_as_string += "[" + letters[room_types[room]] + "]"
			else:
				dungeon_as_string += "   "
		dungeon_as_string += '\n'
	print(dungeon_as_string)
# return room center in Tile Coords
func _room_center(room: Vector2i) -> Vector2i:
	return room * _cell + _cell / 2

# Tile-space rectangle of a room's floor.
func get_room_rect(room: Vector2i) -> Rect2i:
	var size : Vector2i = room_sizes[room]
	return Rect2i(_room_center(room) - size / 2, size)
# Helpers for spawning content

func get_rooms_of_type(t: RoomType) -> Array[Vector2i]:
	var result : Array[Vector2i] = []
	for room : Vector2i in room_types:
		if room_types[room] == t:
			result.append(room)
	return result

func get_room_world_center(room: Vector2i) -> Vector2:
	return floor_layer.to_global(floor_layer.map_to_local(_room_center(room)))
func get_combat_room_rects() -> Array[Rect2]:
	var rects: Array[Rect2] = []
	for c in get_rooms_of_type(RoomType.COMBAT):
		rects.append(get_room_global_rect(c))
	return rects
func get_start_position() -> Vector2:
	return get_room_world_center(_start)
# Get random position in room global rect
func get_room_global_rect(room: Vector2i) -> Rect2:
	var tile_rect := get_room_rect(room)
	var tile_size := Vector2(floor_layer.tile_set.tile_size)

	# map_to_local gives the center of a cell, offset by half
	var top_left_local := floor_layer.map_to_local(tile_rect.position) - tile_size / 2.0
	var bottom_right_local := floor_layer.map_to_local(tile_rect.end - Vector2i.ONE) + tile_size / 2.0

	var top_left := floor_layer.to_global(top_left_local)
	var bottom_right := floor_layer.to_global(bottom_right_local)
	return Rect2(top_left, bottom_right - top_left)
# room at global position
func get_room_at_global(pos: Vector2) -> Vector2i:
	var tile := floor_layer.local_to_map(floor_layer.to_local(pos))
	var room := Vector2i(floori(tile.x / float(_cell.x)), floori(tile.y / float(_cell.y)))
	if room_types.has(room) and get_room_rect(room).has_point(tile):
		return room
	return NO_ROOM
func print_combat_positions() -> void:
	for c in get_rooms_of_type(RoomType.COMBAT):
		var rect := get_room_global_rect(c)
		print("Room %s | size: %s | global pos: %s | center: %s" % [c, room_sizes[c], rect.position, rect.get_center()])
