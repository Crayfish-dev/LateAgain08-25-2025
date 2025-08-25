extends Node2D

@export var player_controller : PlayerController
@onready var animation: AnimatedSprite2D = $AnimatedSprite2D
@onready var dust_particles: GPUParticles2D = $"../DustParticles"
@onready var stun_particles: GPUParticles2D = $"../StunParticles"
@onready var stun_particles_2: GPUParticles2D = $"../StunParticles/StunParticles2"


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if stun_particles.emitting == true:
		stun_particles_2.emitting = true
	else:
		stun_particles_2.emitting = false
	
	
	if player_controller.velocity.x > 0:

		animation.play("walk")
	elif player_controller.velocity.x == 0:
		animation.play("idle")
	if player_controller.is_decelerating == true and player_controller.is_on_floor():
		animation.play("decel")
	
	if player_controller.stunned and player_controller.anim == 0:
		stun_particles.emitting = true
		animation.play("stun")
	elif player_controller.anim == 1 and player_controller.stunned:
		animation.play("get_up")
	else:
		stun_particles.emitting = false
	if player_controller.velocity.y > 0:
		animation.play("slow_fall")
	elif player_controller.velocity.y > 20:
		animation.play("fall")
	elif player_controller.velocity.y < 0:
		animation.play("jump")

	if player_controller.damaged == true and player_controller.is_dead == false:
		animation.play("hit")
	elif player_controller.is_dead == true:
		animation.play("die")
	
	if player_controller.is_sliding == true:
		animation.play("slide")
