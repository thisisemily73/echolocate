extends CharacterBody2D

@export var speed = 140.0

func _physics_process(_delta: float) -> void:
	# Uses Godot's built-in arrow keys by default (WASD works if added in Input Map)
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * speed
	move_and_slide()
