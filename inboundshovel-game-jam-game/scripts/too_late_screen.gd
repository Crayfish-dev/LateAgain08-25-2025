extends Node2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
func _ready() -> void:
	await get_tree().create_timer(1.6).timeout
	animated_sprite_2d.play("default")

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		get_tree().change_scene_to_file("res://scenes/level1.tscn")
	
	if Input.is_action_just_pressed("pause"):
		get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
