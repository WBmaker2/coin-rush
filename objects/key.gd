extends Area3D

signal key_collected

var collected := false
var time := 0.0

@onready var visual: Node3D = get_node_or_null("Visual")
@onready var label: Label3D = get_node_or_null("Label")
@onready var glow: OmniLight3D = get_node_or_null("Glow")

func _ready() -> void:
	add_to_group("keys")
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if collected:
		return
	time += delta
	if visual:
		visual.rotation.y += delta * 1.2
		visual.position.y = sin(time * 2.0) * 0.08

func _on_body_entered(body: Node3D) -> void:
	if collected:
		return
	if not body.is_in_group("player"):
		return

	collected = true
	if visual:
		visual.visible = false
	if label:
		label.visible = false
	if glow:
		glow.visible = false
	set_deferred("monitoring", false)
	Audio.play("res://sounds/coin.ogg")
	key_collected.emit()
