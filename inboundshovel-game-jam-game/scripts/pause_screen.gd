extends Node2D

@onready var menu: AnimationPlayer = $PausePlayer
var continu3 = false
var respawn = false
var quit = false
var pause = false
# Called every frame. 'delta' is the elapsed time since the previous frame.

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("click") and continu3 == true:
		pause = false
		get_tree().paused = false
		menu.play("exit")
	elif Input.is_action_just_pressed("click") and respawn == true:
		pause = false
		menu.play("exit")
		await get_tree().create_timer(0.1).timeout
		get_tree().paused = false
		get_tree().reload_current_scene()
	elif Input.is_action_just_pressed("click") and quit == true:
		pause = false
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
	
	if Input.is_action_just_pressed("pause") and pause == false:
		get_tree().paused = true
		menu.play("enter")
		await get_tree().create_timer(0.3).timeout
		pause = true
	if Input.is_action_just_pressed("pause") and pause == true:
		get_tree().paused = false
		menu.play("exit")
		pause = false

func _on_continue_mouse_entered() -> void:
	menu.play("continue")
	continu3 = true
func _on_continue_mouse_exited() -> void:
	continu3 = false
	if pause == true:
		menu.play("none")

func _on_respawn_mouse_entered() -> void:
	menu.play("respawn")
	respawn = true
func _on_respawn_mouse_exited() -> void:
	respawn = false
	if pause == true:
		menu.play("none")

func _on_quit_mouse_entered() -> void:
	menu.play("quit")
	quit = true
func _on_quit_mouse_exited() -> void:
	quit = false
	if pause == true:
		menu.play("none")
