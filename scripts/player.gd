extends CharacterBody3D

signal coin_collected
signal fell(reason: String)

@export_subgroup("Components")
@export var view: Node3D

@export_subgroup("Properties")
@export var movement_speed = 250
@export var jump_strength = 7

var movement_velocity: Vector3
var rotation_direction: float
var gravity = 0

var previously_floored = false

var jump_single = true
var jump_double = true

var touch_move := Vector2.ZERO
var wind_velocity := Vector3.ZERO
var wind_timer := 0.0

const COYOTE_TIME := 0.12
const JUMP_BUFFER := 0.12
var coyote_timer := 0.0
var jump_buffer_timer := 0.0

var coins = 0

var respawn_position: Vector3

@onready var particles_trail = $ParticlesTrail
@onready var sound_footsteps = $SoundFootsteps
@onready var model = $Character
@onready var animation = $Character/AnimationPlayer

# Functions

func _ready():
	respawn_position = global_position

func _physics_process(delta):

	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer = max(0.0, coyote_timer - delta)

	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER
	else:
		jump_buffer_timer = max(0.0, jump_buffer_timer - delta)

	# Handle functions

	wind_timer = max(0.0, wind_timer - delta)
	if wind_timer <= 0.0:
		wind_velocity = Vector3.ZERO

	handle_controls(delta)
	handle_gravity(delta)

	handle_effects(delta)

	# Movement

	var applied_velocity: Vector3

	applied_velocity = velocity.lerp(movement_velocity, delta * 10)
	applied_velocity.y = -gravity

	velocity = applied_velocity
	move_and_slide()

	# Rotation

	if Vector2(velocity.z, velocity.x).length() > 0:
		rotation_direction = Vector2(velocity.z, velocity.x).angle()

	rotation.y = lerp_angle(rotation.y, rotation_direction, delta * 10)

	# Falling/respawning

	if position.y < -10:
		respawn("fall")

	# Animation for scale (jumping and landing)

	model.scale = model.scale.lerp(Vector3(1, 1, 1), delta * 10)

	# Animation when landing

	if is_on_floor() and gravity > 2 and !previously_floored:
		model.scale = Vector3(1.25, 0.75, 1.25)
		Audio.play("res://sounds/land.ogg")

	previously_floored = is_on_floor()

# Handle animation(s)

func handle_effects(delta):

	particles_trail.emitting = false
	sound_footsteps.stream_paused = true

	if is_on_floor():
		var horizontal_velocity = Vector2(velocity.x, velocity.z)
		var speed_factor = horizontal_velocity.length() / movement_speed / delta
		if speed_factor > 0.05:
			if animation.current_animation != "walk":
				animation.play("walk", 0.1)

			if speed_factor > 0.3:
				sound_footsteps.stream_paused = false
				sound_footsteps.pitch_scale = speed_factor

			if speed_factor > 0.75:
				particles_trail.emitting = true

		elif animation.current_animation != "idle":
			animation.play("idle", 0.1)
			
		if animation.current_animation == "walk":
			animation.speed_scale = speed_factor
		else:
			animation.speed_scale = 1.0
			
	elif animation.current_animation != "jump":
		animation.play("jump", 0.1)

# Handle movement input

func handle_controls(delta):

	# Movement

	var input := Vector3.ZERO

	input.x = Input.get_axis("move_left", "move_right")
	input.z = Input.get_axis("move_forward", "move_back")
	input.x += touch_move.x
	input.z += touch_move.y

	input = input.rotated(Vector3.UP, view.rotation.y)

	if input.length() > 1:
		input = input.normalized()

	movement_velocity = input * movement_speed * delta
	movement_velocity += wind_velocity

	# Jumping

	if jump_buffer_timer > 0.0 and (jump_single or jump_double):
		if is_on_floor() or coyote_timer > 0.0 or jump_double:
			jump()
			jump_buffer_timer = 0.0
			coyote_timer = 0.0

# Handle gravity

func handle_gravity(delta):

	gravity += 25 * delta

	if gravity > 0 and is_on_floor():

		jump_single = true
		gravity = 0

# Jumping

func jump():

	Audio.play("res://sounds/jump.ogg")

	gravity = -jump_strength

	model.scale = Vector3(0.5, 1.5, 0.5)

	if jump_single:
		jump_single = false;
		jump_double = true;
	else:
		jump_double = false;

# Collecting coins

func collect_coin():

	coins += 1

	coin_collected.emit(coins)

func set_touch_move(value: Vector2) -> void:
	touch_move = value.limit_length(1.0)

func queue_jump() -> void:
	jump_buffer_timer = JUMP_BUFFER

func apply_wind(force: Vector3) -> void:
	wind_velocity = force
	wind_timer = 0.15

func set_respawn_position(new_position: Vector3) -> void:
	respawn_position = new_position

# Falling off the level keeps the coins and the timer running

func respawn(reason := "fall"):

	fell.emit(reason)

	global_position = respawn_position
	velocity = Vector3.ZERO
	movement_velocity = Vector3.ZERO
	gravity = 0
	previously_floored = false
	jump_single = true
	jump_double = true
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	wind_velocity = Vector3.ZERO
	wind_timer = 0.0
	model.scale = Vector3.ONE

	Audio.play("res://sounds/fall.ogg")
