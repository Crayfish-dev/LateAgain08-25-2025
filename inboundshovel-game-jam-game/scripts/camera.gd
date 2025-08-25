extends Camera2D

@onready var label: Label = $CanvasLayer/Alarm/Label
@export var player: CharacterBody2D
@onready var sprite: AnimatedSprite2D = $CanvasLayer/AnimatedSprite2D
@onready var animation_player: AnimationPlayer = $CanvasLayer/AnimationPlayer
@onready var time_animator: AnimationPlayer = $CanvasLayer/Alarm/TimeAnimator
@onready var late_timer: Timer = $LateTimer

var last_health = -1
var time = 10
var player_offset = 140
var player_y_offset = -50  # 📍 Y offset for camera when grounded

# --- Shake variables ---
var shake_duration := 0.0
var shake_intensity := 10.0
var original_position := Vector2.ZERO

func _ready() -> void:
	position_smoothing_enabled = false
	await get_tree().create_timer(0.5).timeout
	position_smoothing_enabled = true
	original_position = position

func _process(delta: float) -> void:
	# Health-based sprite logic
	if player.health != last_health:
		match player.health:
			3:
				sprite.play("3")
			2:
				sprite.play("2")
			1:
				sprite.play("1")
			_:
				animation_player.play("close")
				sprite.play("0")
		last_health = player.health

	# Rotation on slide
	rotation = 0.05 if player.is_sliding else 0

	# --- Camera follow logic ---
	var base_x = player.position.x + player_offset
	var base_y = position.y  # Default: keep current Y

	if player.is_on_floor():
		base_y = player.position.y + player_y_offset

	var base_position = Vector2(base_x, base_y)

	# Apply shake if active
	if shake_duration > 0.0:
		shake_duration -= delta
		var offset = Vector2(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		) * shake_intensity
		position = base_position + offset
	else:
		position = base_position

	# Timer and label update logic
	if player.time == 60 and time != 20:
		player.time = 0
		time += 1

	if time == 20 and not player.died:
		player_offset = 0
		time_animator.play("late")
		player.late = true
		label.text = "08:20"
		await get_tree().create_timer(4).timeout
		get_tree().change_scene_to_file("res://scenes/too_late_screen.tscn")
	else:
		time_animator.play("RESET")
		label.text = "08:" + str(time).pad_zeros(2)

	if player.late:
		player_offset = 0

func shake(duration: float, intensity: float = 10.0) -> void:
	shake_duration = duration
	shake_intensity = intensity

func _on_move_pressed() -> void:
	player.direction = 1 if player.direction == 0 else 0

func _on_jump_pressed() -> void:
	player.jump()

func _on_slide_pressed() -> void:
	player.is_sliding = true
