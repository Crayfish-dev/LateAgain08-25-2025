extends CharacterBody2D
class_name PlayerController

# Nodes
@export var camera: Camera2D
@export var spawnpoint: Node2D 
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var slide_shape: CollisionShape2D = $Slide_shape
@onready var sprite: AnimatedSprite2D = $PlayerVisuals/AnimatedSprite2D
@onready var respawn_timer: Timer = $RespawnTimer
@onready var damage_timer: Timer = $DamageTimer
@onready var slide_timer: Timer = $SlideTimer
@onready var ground_cast: RayCast2D = $GroundCast
@onready var dash_animator: AnimationPlayer = $PlayerVisuals/DashAnimator
# Movement settings
@export var max_speed: float = 150.0
@export var acceleration: float = 1000.0
@export var deceleration: float = 1200.0
@export var jump_power: float = 10.0
var jump_multiplier := -30.0 

# Gravity settings
@export var gravity: float = 980.0  # <- Default gravity

# Movement state
@export var can_move := true
@export var died := false 
var anim: float = 0
var stunned: bool = false
var direction: float = 0.0
var is_decelerating: bool = false
var is_sliding: bool = false
var damaged: bool = false

# Health
var health: int = 3
var is_dead: bool = false

# Timer
var late: bool = false
var time: int = 0

func _ready() -> void:
	position = spawnpoint.position

func _physics_process(delta: float) -> void:
	if late:
		died = false
		is_sliding = false
		direction = 0
		anim = 0
		stunned = false
	
	
	if ground_cast.is_colliding():
		max_speed = 250
	else:
		max_speed = 190

	# Stunned Logic 
	if stunned:
		is_sliding = false

	# Debug death trigger
	if died:
		die(1.5, 300)
		died = false

	if health <= 0 and not is_dead:
		die(1.5, 300)

	# If frozen, stop everything
	if not can_move:
		velocity = Vector2.ZERO
		direction = 0
		is_sliding = false
		move_and_slide()
		return

	# Clamp health to 0 minimum
	if health < 0:
		health = 0

	# Handle gravity with falling multiplier
	if not is_on_floor():
		var gravity_force = gravity
		if velocity.y > 0:
			gravity_force *= 1.8
		velocity.y += gravity_force * delta

	# Handle movement input
	handle_input(delta)

	# Handle slide toggle & shapes
	handle_slide_shapes()

	# Handle jump
	if Input.is_action_pressed("jump") and ground_cast.is_colliding() and !stunned and !late:
		jump()

	move_and_slide()
	time += 1

# Input and Movement Logic

func handle_input(delta: float) -> void:
	# Movement direction
	if Input.is_action_pressed("move"):
		direction = 1.0
	elif Input.is_action_pressed("stop"):
		stop()

	# Set target speed
	var target_speed = direction * max_speed

	# Apply acceleration/deceleration
	if direction != 0:
		velocity.x = move_toward(velocity.x, target_speed, acceleration * delta)
		is_decelerating = false
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration * delta)
		is_decelerating = abs(velocity.x) > 5.0  # Threshold for decelerating animation

	# Sliding input and Dash
	if Input.is_action_just_pressed("slide") and is_on_floor() and not is_sliding and stunned == false and !died and !late:
		start_slide()
	elif Input.is_action_just_pressed("slide") and !is_on_floor() and not is_sliding and stunned == false and !died and !late:
		dash_animator.play("dash")
		velocity.y = 300


func stop() -> void:
	direction = 0

func start_slide() -> void:
	is_sliding = true
	slide_timer.start()
	velocity.x = max_speed * 1.6  # Boost speed

func handle_slide_shapes() -> void:
	if slide_shape and shape:
		if is_sliding:
			slide_shape.disabled = false
			shape.disabled = true
		else:
			slide_shape.disabled = true
			shape.disabled = false

# Jump System

func jump() -> void:
	is_sliding = false  # Cancel slide if jumping
	velocity.y = jump_power * jump_multiplier

# Damage, Stun, Death and Respawn System

func stun(stun_time: float, knockback: float):
	camera.shake(0.5, 8)
	velocity.x = velocity.x + knockback
	direction = 0
	stunned = true
	await get_tree().create_timer(stun_time - 0.4).timeout
	anim = 1
	await get_tree().create_timer(0.4).timeout
	anim = 0
	stunned = false

func take_damage(damage: int, knockback: float, stun_time: float) -> void:
	if is_dead or damaged :
		return
	var intensity = damage * 5.5
	camera.shake(stun_time, intensity)
	is_sliding = false
	stunned = false
	damaged = true
	if health > 0:
		health -= damage
	velocity.x = knockback
	damage_timer.wait_time = stun_time
	damage_timer.start()
	if ground_cast.is_colliding():
		direction = 0
		await get_tree().create_timer(0.4).timeout
		direction = 1
	else:
		direction = 0


func die(time: float, jump: float) -> void:
	stunned = false
	if shape and slide_shape:
		shape.queue_free()
		slide_shape.queue_free()
	is_dead = true
	stop()
	velocity = Vector2(0, -jump)
	respawn_timer.wait_time = time
	respawn_timer.start()

func _on_damage_timer_timeout() -> void:
	damaged = false

func _on_slide_timer_timeout() -> void:
	is_sliding = false  

func _on_respawn_timer_timeout() -> void:
	get_tree().reload_current_scene()
