extends CharacterBody2D

@export var speed := 140.0
@export var sonar_cooldown := 3.0      # seconds before you can ping again
@export var sonar_max_scale := 10.0     # how wide the ring expands
@export var sonar_duration := 1.6      # how long the ring lasts

@onready var sonar_light: PointLight2D = $SonarLight

var can_sonar := true

func _ready() -> void:
	add_to_group("player")


func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * speed
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	# Press Spacebar to send out a sonar pulse
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		trigger_sonar()

func trigger_sonar() -> void:
	if not can_sonar:
		return

	can_sonar = false

	# Start small & bright
	sonar_light.texture_scale = 0.2
	sonar_light.energy = 2.0

	# 1. Expand smoothly the whole time
	var expand_tween := create_tween()
	expand_tween.tween_property(sonar_light, "texture_scale", sonar_max_scale, sonar_duration)

	# 2. Stay bright for the first half, THEN fade out
	var fade_tween := create_tween()
	fade_tween.tween_interval(sonar_duration * 0.5) # hold full brightness
	fade_tween.tween_property(sonar_light, "energy", 0.0, sonar_duration * 0.5)

	# Cooldown before next ping
	await get_tree().create_timer(sonar_cooldown).timeout
	can_sonar = true

