extends Node3D

@export_group("Properties")
@export var target: Node

@export_group("Zoom")
@export var zoom_minimum = 16
@export var zoom_maximum = 4
@export var zoom_speed = 10

@export_group("Rotation")
@export var rotation_speed = 120

var camera_rotation:Vector3
var zoom := 10.0
var camera_distance := 10.0
var camera_ray: RayCast3D
var touch_camera_input := Vector2.ZERO

func add_touch_camera(delta: Vector2) -> void:
	touch_camera_input += delta

@onready var camera = $Camera

func _ready():
	
	camera_rotation = rotation_degrees # Initial rotation
	camera_ray = RayCast3D.new()
	camera_ray.position = Vector3(0, 0.8, 0)
	camera_ray.collision_mask = 1
	camera_ray.enabled = true
	if target:
		camera_ray.add_exception(target)
	add_child(camera_ray)
	camera_distance = zoom

func _physics_process(delta):
	
	# Set position and rotation to targets
	
	self.position = self.position.lerp(target.position, delta * 4)
	rotation_degrees = rotation_degrees.lerp(camera_rotation, delta * 6)
	
	# Keep the camera out of walls while preserving the desired zoom.
	var target_distance: float = zoom
	if camera_ray:
		camera_ray.target_position = Vector3(0, 0, zoom)
		camera_ray.force_raycast_update()
		if camera_ray.is_colliding():
			target_distance = max(3.0, camera_ray.global_position.distance_to(camera_ray.get_collision_point()) - 0.3)
	camera_distance = lerp(camera_distance, target_distance, 8 * delta)
	camera.position = Vector3(0, 0, camera_distance)
	
	handle_input(delta)

	if touch_camera_input != Vector2.ZERO:
		camera_rotation.y -= touch_camera_input.x * 0.22 * GameState.camera_sensitivity
		camera_rotation.x = clamp(camera_rotation.x - touch_camera_input.y * 0.18 * GameState.camera_sensitivity, -80, -10)
		touch_camera_input = Vector2.ZERO

# Handle input

func handle_input(delta):
	
	# Rotation
	
	var input := Vector3.ZERO
	
	# Left arrow turns the view counter-clockwise; right arrow turns it clockwise.
	input.y = Input.get_axis("camera_right", "camera_left")
	# Down arrow looks down; up arrow looks up.
	input.x = Input.get_axis("camera_down", "camera_up")
	
	camera_rotation += input.limit_length(1.0) * rotation_speed * GameState.camera_sensitivity * delta
	camera_rotation.x = clamp(camera_rotation.x, -80, -10)
	
	# Zooming
	
	zoom += Input.get_axis("zoom_in", "zoom_out") * zoom_speed * delta
	zoom = clamp(zoom, zoom_maximum, zoom_minimum)
