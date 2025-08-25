extends Area2D
var open = false
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var water: GPUParticles2D = $GPUParticles2D
@onready var damaging_timer: Timer = $DamagingTimer
@onready var idle_timer: Timer = $IdleTimer
@onready var damage_area: Area2D = $DamageArea

func _ready() -> void:
	water.emitting = false
	idle_timer.start()

func _process(delta: float) -> void:
	if open == true:
		damage_area.monitoring = true
		sprite.play("open")
	else:
		damage_area.monitoring = false
		sprite.play("idle")



func _on_idle_timer_timeout() -> void:
	open = true
	water.emitting = true
	damaging_timer.start()


func _on_damaging_timer_timeout() -> void:
	open = false
	water.emitting = false
	idle_timer.start()


func _on_damage_area_body_entered(body: CharacterBody2D) -> void:
	if body.name == "Player" and open == true:
		body.take_damage(1, -400, 0.5)


func _on_damage_area_2_body_entered(body: CharacterBody2D) -> void:
	if body.name == "Player" and open == true:
		body.take_damage(1, 400, 0.5)
