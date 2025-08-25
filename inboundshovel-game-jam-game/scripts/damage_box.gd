extends Area2D

@export var damage = 1
@export var knockback = -300
func _on_body_entered(body: CharacterBody2D) -> void:
	if body.name == "Player":
		body.take_damage(damage, knockback, 0.5)
