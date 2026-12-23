extends Node2D

# Grabs the TileMapLayer node for painting tiles onto it
@onready var tilemaplayer = $TileMapLayer

# Grabs the Player node for insertion into the game
@onready var player: CharacterBody2D = $Player


# Size of the grid (odd numbers work best so the maze has clean outer walls)
const ROWS = 15
const COLS = 15

# Tile coordinates in TileSet image (column, row)
const WALL = Vector2i(0, 0)
const PATH = Vector2i(1, 0)

# This will become a 2D list (a grid) of 1s (walls) and 0s (paths)
var maze = []

# Cell settings for the exit
var exit_cell: Vector2i = Vector2i(-1, -1)
var exit_world_pos: Vector2 = Vector2.ZERO


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate_maze()

	# Find all open path tiles (not walls, not right next to the player's start)
	var open_tiles: Array[Vector2i] = []
	for r in range(ROWS):
		for c in range(COLS):
			# Flip `maze[r][c] == 0` to `== 1` if your maze array uses 1 for paths
			if maze[r][c] == 0 and Vector2i(c, r).distance_to(Vector2i(1, 1)) > 5:
				open_tiles.append(Vector2i(c, r))

	# Put the Enemy on a random open hallway tile!
	var enemy := get_node_or_null("Enemy")
	if enemy and open_tiles.size() > 0:
		var pick: Vector2i = open_tiles.pick_random()
		var local_pos = tilemaplayer.map_to_local(pick)
		enemy.global_position = tilemaplayer.to_global(local_pos)


# Fill the entire 25x25 grid with walls (1s)
func reset_maze():
	maze = []
	for r in range(ROWS):
		var row = []
		for c in range(COLS):
			row.append(1) # Initialize all cells as walls (1)
		maze.append(row)

# Wipe the grid, carve out the paths, and draw it on screen
func generate_maze():
	reset_maze()

	# Start digging at (1, 1) so there's a solid border wall at row 0 / col 0
	var start_row = 1
	var start_col = 1
	maze[start_row][start_col] = 0 # Mark the starting cell as a path

	# Start digging tunnels from (1, 1)
	carve_passage(start_row, start_col)

	# Places the maze exit and draws the finished maze onto the TileMapLayer
	place_exit()
	draw_maze()
	tilemaplayer.set_cell(exit_cell, 0, Vector2i(2, 0))

	# Places the maze exit and draws the finished maze onto the TileMapLayer
	place_exit()
	draw_maze()
	tilemaplayer.set_cell(exit_cell, 0, Vector2i(2, 0))

	# Put the player at the start tile (1, 1)
	var start_world_pos: Vector2 = tilemaplayer.to_global(tilemaplayer.map_to_local(Vector2i(1, 1)))
	player.global_position = start_world_pos


func carve_passage(row, col):
	# Jump by 2 tiles at a time so there's always a 1-tile wall separating hallways
	var directions = [
		[-2, 0], # UP
		[0, 2], # RIGHT
		[2, 0], # DOWN
		[0, -2], # LEFT
	]

	# Randomize first path-digging direction
	directions.shuffle()

	# The new landing 2 tiles away
	for dir in directions:
		var dr = dir[0]
		var dc = dir[1]

		var new_row = row + dr
		var new_col = col + dc

		# Only dig if that spot is inside the border AND is still a wall (unvisited)
		if (
			new_row > 0 and new_row < ROWS - 1 and
			new_col > 0 and new_col < COLS - 1 and
			maze[new_row][new_col] == 1
			):
				maze[new_row][new_col] = 0
				maze[row + dr / 2][col + dc / 2] = 0

				# Keep digging from that new spot until it hits a dead end, then backtrack
				carve_passage(new_row, new_col)

# Counts how many open floor neighbors (0s) surround tile (r, c).
# A dead end has count == 1.
func count_open_neighbors(r: int, c: int) -> int:
	var open_count := 0
	var offsets: Array[Vector2i] = [
		Vector2i(0, -1),
		Vector2i(1, 0),
		Vector2i(0, 1),
		Vector2i(-1, 0),
	]
	for off in offsets:
		var nr: int = r + off.y
		var nc: int = c + off.x
		if nr >= 0 and nr < ROWS and nc >= 0 and nc < COLS and maze[nr][nc] == 0:
			open_count += 1
	return open_count


func place_exit() -> void:
	var start := Vector2i(1, 1)
	var dead_ends: Array[Vector2i] = []
	var fallback_paths: Array[Vector2i] = []

	# Scan interior tiles for open paths and dead ends
	for r in range(1, ROWS - 1):
		for c in range(1, COLS - 1):
			if maze[r][c] != 0:
				continue
			var cell := Vector2i(c, r)
			if cell == start:
				continue
			fallback_paths.append(cell)
			if count_open_neighbors(r, c) == 1:
				dead_ends.append(cell)

	var pool := dead_ends if dead_ends.size() > 0 else fallback_paths

	# Sort farthest from (1, 1) first using grid distance
	pool.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da: int = abs(a.x - start.x) + abs(a.y - start.y)
		var db: int = abs(b.x - start.x) + abs(b.y - start.y)
		return da > db
	)


	# Pick one of the 5 farthest dead ends for variety
	var choices := mini(5, pool.size())
	exit_cell = pool[randi() % choices]

	# Convert grid coords -> pixel position in the game world
	exit_world_pos = tilemaplayer.to_global(tilemaplayer.map_to_local(exit_cell))


# Loop through the 1s and 0s grid and paint the matching tiles
func draw_maze():
	tilemaplayer.clear()

	for r in range(ROWS):
		for c in range(COLS):
			var tile_type = WALL if maze[r][c] == 1 else PATH
			# TileMapLayer uses (x, y) which is (col, row), not (row, col)
			tilemaplayer.set_cell(Vector2i(c, r), 0, tile_type)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
