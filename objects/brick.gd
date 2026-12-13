extends StaticBody3D

@onready var bottom_detector = $BottomDetector
@onready var mesh = $Mesh
@onready var particles = $Particles
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var exploded := false

func _ready():
	add_to_group("resettable_bricks")
	bottom_detector.body_entered.connect(_on_bottom_hit)

func _on_bottom_hit(body: Node3D) -> void:
	if body.is_in_group("player"):
		explode()

func explode():
	
	if exploded:
		return
		
	exploded = true
	
	Audio.play("res://sounds/break.ogg") # Play sound
	
	particles.restart()
	
	mesh.hide()
	collision_shape.disabled = true
	bottom_detector.set_deferred("monitoring", false)

# Restore this brick when the player respawns. The node is kept alive so the
# level can be completed even after a brick has been broken.

func reset_brick() -> void:
	if not exploded:
		return

	exploded = false
	mesh.show()
	collision_shape.disabled = false
	bottom_detector.set_deferred("monitoring", true)
	particles.emitting = false
