extends CharacterBody2D

@export var wander_speed := 75.0
@export var chase_speed := 115.0
@export var detect_range := 220.0   # how close before it locks onto you

var player: Node2D = null
var wander_dir := Vector2.RIGHT
var wander_timer := 0.0

func _ready() -> void:
	# Find the Player node in the maze
	player = get_tree().get_first_node_in_group("player")
	_pick_new_direction()
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	if player and global_position.distance_to(player.global_position) < detect_range:
		# Chase the player!
		var to_player := (player.global_position - global_position).normalized()
		velocity = to_player * chase_speed
	else:
		# Wander around the maze
		wander_timer -= delta
		if wander_timer <= 0.0 or is_on_wall():
			_pick_new_direction()
		velocity = wander_dir * wander_speed

	move_and_slide()

func _pick_new_direction() -> void:
	var dirs := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]
	wander_dir = dirs.pick_random()
	wander_timer = randf_range(1.5, 3.0)