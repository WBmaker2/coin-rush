extends Node3D

var falling := false
var fall_velocity := 0.0

var start_position: Vector3
var start_scale: Vector3
var static_body: StaticBody3D
var trigger_area: Area3D
var body_layer := 1
var body_mask := 1

func _ready() -> void:
	add_to_group("falling_platforms")
	start_position = position
	start_scale = scale

	trigger_area = get_node_or_null("Area3D")
	for child in get_children():
		if child is StaticBody3D:
			static_body = child
			break

	if static_body:
		body_layer = static_body.collision_layer
		body_mask = static_body.collision_mask

func _physics_process(delta):
	scale = scale.lerp(start_scale, delta * 10) # Animate scale

	if falling:
		fall_velocity += 15.0 * delta
		position.y -= fall_velocity * delta
	else:
		fall_velocity = 0.0

	if position.y < -10:
		_disappear()

func _on_body_entered(_body):
	if !falling:
		Audio.play("res://sounds/fall.ogg") # Play sound
		scale = start_scale * Vector3(1.25, 1, 1.25) # Animate scale

	falling = true

# Restore this platform when the player respawns

func reset_platform() -> void:
	position = start_position
	scale = start_scale
	falling = false
	fall_velocity = 0.0
	visible = true

	if static_body:
		static_body.collision_layer = body_layer
		static_body.collision_mask = body_mask
	if trigger_area:
		trigger_area.set_deferred("monitoring", true)

	set_physics_process(true)

# Hide the platform instead of freeing it so it can be restored later

func _disappear() -> void:
	visible = false
	falling = false
	fall_velocity = 0.0

	if static_body:
		static_body.collision_layer = 0
		static_body.collision_mask = 0
	if trigger_area:
		trigger_area.set_deferred("monitoring", false)

	set_physics_process(false)
