extends Node2D
@onready var timer: Timer = $Timer
@onready var cursor_detector: Area2D = $CursorDetector
@onready var button_animator: AnimationPlayer = $ButtonAnimator

@onready var buttons: AnimatedSprite2D = $Buttons
@onready var play_button: Area2D = $Buttons/PlayButton
@onready var exit_button: Area2D = $Buttons/ExitButton
var play = false
var exit = false
var can_press = false
func _ready() -> void:
	buttons.play("intro")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("click") and exit == true:
		await get_tree().create_timer(0.1).timeout
		get_tree().quit()
	if Input.is_action_just_pressed("click") and play == true:
		await get_tree().create_timer(0.1).timeout
		get_tree().change_scene_to_file("res://scenes/level1.tscn")
		
func _on_play_button_mouse_entered() -> void:
	play = true
	buttons.play("play")
func _on_play_button_mouse_exited() -> void:
	play = false
	buttons.play("normal")

func _on_exit_button_mouse_entered() -> void:
	exit = true
	buttons.play("exit")


func _on_exit_button_mouse_exited() -> void:
	exit = false
	buttons.play("normal")


func _on_play_screen_button_pressed() -> void:
	await get_tree().create_timer(0.1).timeout
	get_tree().change_scene_to_file("res://scenes/level1.tscn")


func _on_exit_screen_button_pressed() -> void:
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()




func _on_cursor_detector_mouse_entered() -> void:
	button_animator.play("enter")

func _on_cursor_detector_mouse_exited() -> void:
	button_animator.play("exit")
