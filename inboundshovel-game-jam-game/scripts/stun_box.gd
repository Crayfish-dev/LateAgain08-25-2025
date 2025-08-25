extends Area2D

@export var stun_time: float = 2.5
@export var knockback: float = 300
func _on_body_entered(body: CharacterBody2D) -> void:
	if body.name == "Player":
		body.stun(stun_time, knockback)
