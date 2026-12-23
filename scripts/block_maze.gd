extends Node2D

# Grabs the TileMapLayer node for painting tiles onto it
@onready var tilemaplayer = $TileMapLayer

# Size of the grid (odd numbers work best so the maze has clean outer walls)
const ROWS = 25
const COLS = 25

# Tile coordinates in TileSet image (column, row)
const WALL = Vector2i(0, 0)
const PATH = Vector2i(1, 0)

# This will become a 2D list (a grid) of 1s (walls) and 0s (paths)
var maze = []

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate_maze()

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

	# Draw the finished maze onto the TileMapLayer
	draw_maze()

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

# Loop through the 1s and 0s grid and paint the matching tiles
func draw_maze():
	tilemaplayer.clear()

	for r in range(ROWS):
		for c in range(COLS):
			var tile_type = WALL if maze[r][c] == 1 else PATH
			# TileMapLayer uses (x, y) which is (col, row), not (row, col)
			tilemaplayer.set_cell(Vector2i(c, r), 0, tile_type )


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
