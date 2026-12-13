extends Node3D

const TITLE_SCENE := "res://scenes/title.tscn"

@export var level_id := "level_1"
@export var level_display_name := "햇살 하늘정원"
@export var next_level_path := "res://scenes/level_2.tscn"
@export var is_final_level := false
@export var requires_key := false
@export var time_limit := 180.0
@export var coins_total := 14
@export var goal_position := Vector3(0, 3.48, -6)
@export var goal_size := Vector3(3.5, 4.0, 3.5)

enum State { PLAYING, WON, LOST }

var state := State.PLAYING
var time_left := 0.0
var coins := 0
var all_coins := false
var best_time := 0.0
var warned_30 := false
var key_collected := false
var door: Node3D
var goal: Area3D
var goal_label: Label3D
var checkpoint_nodes: Array = []
var touch_controls: Control
var ghost_node: Node3D
var ghost_data: Dictionary = {}

@onready var player = $Player
@onready var hud = $HUD

func _ready() -> void:
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		# Reduce background and sun brightness when using the Compatibility renderer;
		# this tries to roughly match the appearance of Forward+.
		# This compensates for the different color space and light rendering for lights with shadows enabled.
		$Sun.light_energy = 0.24
		$Sun.shadow_opacity = 0.85
		$Environment.environment.background_energy_multiplier = 0.25

	GameState.current_level_id = level_id
	best_time = GameState.get_best_time(level_id)
	time_left = time_limit

	_create_goal()
	_setup_checkpoints()
	_setup_key_door()

	player.coin_collected.connect(_on_coin_collected)
	player.fell.connect(_on_player_fell)

	hud.configure_level(level_id, level_display_name)
	hud.configure_key(requires_key)
	hud.next_level_requested.connect(_on_next_level)
	hud.set_coin_total(coins_total)
	hud.set_navigation_targets(goal, player, $View/Camera)
	if requires_key and not key_collected:
		var key_nodes := get_tree().get_nodes_in_group("keys")
		if not key_nodes.is_empty():
			hud.set_navigation_target(key_nodes[0])
	hud.update_time(time_left)
	hud.update_best(best_time)
	_setup_touch_controls()
	_setup_ghost()
	Playtest.begin(level_id)

	if level_id == "level_1" and not GameState.tutorial_seen:
		hud.show_hint("Space를 두 번 누르면 더블 점프! 체크포인트를 밟으면 저장됩니다.", 5.0)
		GameState.tutorial_seen = true
		GameState.save_data()
	elif level_id == "level_2":
		hud.show_hint("이동 발판을 타고 건너세요. 낙하 발판은 한 번만 딛을 수 있습니다.", 4.0)
	elif level_id == "level_3":
		hud.show_hint("열쇠는 오른쪽 발코니에 있습니다. 문을 열고 정상으로!", 4.0)
	elif level_id == "level_4":
		hud.show_hint("바람이 부는 구간에서는 이동 방향을 미리 잡으세요!", 4.0)
	else:
		hud.show_hint("코인 %d개를 모두 모아 깃발로!" % coins_total, 3.0)

func _setup_touch_controls() -> void:
	var touch := preload("res://scripts/touch_controls.gd").new()
	hud.add_child(touch)
	hud.move_child(touch, 0)
	touch.setup(player, $View, hud)
	touch_controls = touch

func _setup_ghost() -> void:
	if not GameState.ghost_enabled:
		return
	Ghost.start_recording(level_id, player)
	if not Ghost.has_ghost(level_id):
		return
	ghost_data = Ghost.load_ghost(level_id)
	if ghost_data.is_empty():
		return
	var scene: PackedScene = load("res://objects/ghost.tscn")
	ghost_node = scene.instantiate()
	$World.add_child(ghost_node)
	ghost_node.visible = false

func _update_ghost() -> void:
	if ghost_node == null or ghost_data.is_empty():
		return
	if not GameState.ghost_enabled:
		ghost_node.visible = false
		return
	var elapsed: float = time_limit - time_left
	var pose: Dictionary = Ghost.get_pose(ghost_data, elapsed)
	if pose.is_empty() or bool(pose.get("finished", false)):
		ghost_node.visible = false
		return
	ghost_node.visible = true
	ghost_node.global_position = pose["position"]
	ghost_node.rotation.y = float(pose["yaw"])

func _process(delta: float) -> void:
	if state != State.PLAYING:
		return

	# body_entered does not fire again when the last coin is collected while
	# the player is already standing inside the goal. Check the overlap too.
	if all_coins and (not requires_key or key_collected) and goal and goal.overlaps_body(player):
		_win()
		return

	time_left = max(0.0, time_left - delta)
	hud.update_time(time_left)
	_update_ghost()

	if not warned_30 and time_left <= 30.0:
		warned_30 = true
		hud.show_hint("30초 남았습니다!", 1.5)
		Audio.play("res://sounds/coin.ogg")

	if time_left <= 0.0:
		_lose()

func _create_goal() -> void:
	goal = Area3D.new()
	goal.name = "Goal"
	goal.position = goal_position
	goal.collision_layer = 0
	goal.collision_mask = 1

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = goal_size
	shape.shape = box
	goal.add_child(shape)

	goal_label = Label3D.new()
	goal_label.text = "GOAL"
	goal_label.font = load("res://fonts/lilita_one_regular.ttf")
	goal_label.font_size = 64
	goal_label.outline_size = 12
	goal_label.outline_modulate = Color(0, 0, 0, 0.9)
	goal_label.modulate = Color(1.0, 0.85, 0.25)
	goal_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	goal_label.no_depth_test = true
	goal_label.pixel_size = 0.01
	goal_label.position = Vector3(0, 2.5, 0)
	goal.add_child(goal_label)

	$World.add_child(goal)
	goal.body_entered.connect(_on_goal_body_entered)

func _setup_checkpoints() -> void:
	checkpoint_nodes = get_tree().get_nodes_in_group("checkpoints")
	for checkpoint in checkpoint_nodes:
		checkpoint.checkpoint_reached.connect(_on_checkpoint_reached)
		checkpoint.set_active(false)

func _on_checkpoint_reached(checkpoint: Area3D) -> void:
	for other in checkpoint_nodes:
		if other != checkpoint:
			other.set_active(false)

	checkpoint.set_active(true)
	player.set_respawn_position(checkpoint.get_respawn_position())
	Playtest.record_checkpoint()
	hud.show_hint("체크포인트 저장! 이제 여기서 다시 시작합니다.", 2.5)
	Audio.play("res://sounds/coin.ogg")

func _on_coin_collected(count: int) -> void:
	coins = count

	if coins >= coins_total and not all_coins:
		all_coins = true
		if goal_label:
			goal_label.text = "GOAL!"
			goal_label.modulate = Color(1.0, 1.0, 0.45)
		if requires_key and not key_collected:
			hud.show_hint("모든 코인을 모았습니다! 열쇠로 문을 여세요.", 3.0)
		else:
			hud.show_hint("모든 코인을 모았습니다! 깃발로!", 3.0)
		Audio.play("res://sounds/coin.ogg")
	elif not all_coins:
		var left := coins_total - coins
		if left in [5, 3, 1]:
			hud.show_hint("코인 %d개 남았습니다" % left, 1.5)

func _on_goal_body_entered(body: Node3D) -> void:
	if state != State.PLAYING:
		return
	if not body.is_in_group("player"):
		return

	if requires_key and not key_collected:
		hud.show_hint("먼저 열쇠를 찾아야 합니다!", 2.0)
		return

	if all_coins:
		_win()
	else:
		hud.show_hint("코인을 모두 모아야 합니다! (%d/%d)" % [coins, coins_total], 2.0)

func _setup_key_door() -> void:
	if not requires_key:
		return

	for key in get_tree().get_nodes_in_group("keys"):
		key.key_collected.connect(_on_key_collected)

	var doors := get_tree().get_nodes_in_group("doors")
	if not doors.is_empty():
		door = doors[0]

func _on_key_collected() -> void:
	if key_collected:
		return
	key_collected = true
	Playtest.record_key(time_limit - time_left)
	if door:
		door.open_door()
	hud.set_key_collected()
	hud.set_navigation_target(null)
	if all_coins:
		hud.show_hint("열쇠를 얻었습니다! 문이 열렸습니다. 깃발로!", 2.5)
	else:
		hud.show_hint("열쇠를 얻었습니다! 남은 코인 %d개를 모아 깃발로!" % (coins_total - coins), 2.5)
	Audio.play("res://sounds/coin.ogg")

func _on_player_fell(reason: String) -> void:
	if state != State.PLAYING:
		return
	Playtest.record_fall(reason)
	_reset_falling_platforms()
	_reset_crumbling_platforms()
	_reset_bricks()
	if reason == "hazard":
		hud.show_hint("위험! 체크포인트로 돌아갑니다.", 2.0)
	else:
		hud.show_hint("떨어졌습니다! 코인은 유지됩니다.", 2.0)

func _reset_falling_platforms() -> void:
	for platform in get_tree().get_nodes_in_group("falling_platforms"):
		if platform.has_method("reset_platform"):
			platform.reset_platform()

func _reset_crumbling_platforms() -> void:
	for platform in get_tree().get_nodes_in_group("crumbling_platforms"):
		if platform.has_method("reset_platform"):
			platform.reset_platform()

func _reset_bricks() -> void:
	for brick in get_tree().get_nodes_in_group("resettable_bricks"):
		if brick.has_method("reset_brick"):
			brick.reset_brick()

func _win() -> void:
	if state != State.PLAYING:
		return

	state = State.WON
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO

	var elapsed := time_limit - time_left
	var result: Dictionary = GameState.complete_level(level_id, elapsed)
	Ghost.stop_recording(bool(result["is_record"]), elapsed)
	if ghost_node:
		ghost_node.visible = false
	var stars: int = result["stars"]
	best_time = float(result["best_time"])
	var run_falls: int = int(Playtest.current.get("falls", 0)) if not Playtest.current.is_empty() else 0
	var run_hazards: int = int(Playtest.current.get("hazards", 0)) if not Playtest.current.is_empty() else 0
	var ghost_beaten: bool = not ghost_data.is_empty() and elapsed < float(ghost_data.get("total", 0.0))
	Playtest.finish("clear", elapsed, coins, stars, best_time)
	GameState.add_leaderboard_entry(level_id, elapsed, stars)
	Leaderboard.submit(level_id, elapsed, stars)
	Achievements.check_level_clear(level_id, elapsed, run_falls, run_hazards, ghost_beaten)

	hud.update_best(best_time)
	var title := "ALL CLEAR!" if is_final_level else "CLEAR!"
	var record_line := "\n새 최고 기록!" if bool(result["is_record"]) else ""
	var subtitle := "별점  %s\n기록  %s\n최고 기록  %s%s\n\nR 키로 다시 시작" % [
		GameState.format_stars(stars),
		GameState.format_time(elapsed),
		GameState.format_time(best_time),
		record_line,
	]
	hud.show_result(title, subtitle, not is_final_level)
	Audio.play("res://sounds/coin.ogg")

func _lose() -> void:
	if state != State.PLAYING:
		return

	state = State.LOST
	player.set_physics_process(false)
	player.velocity = Vector3.ZERO
	Playtest.finish("time_up", time_limit - time_left, coins, 0, best_time)
	Ghost.stop_recording(false, 0.0)
	if ghost_node:
		ghost_node.visible = false

	hud.show_result("TIME UP!", "코인  %d / %d\n\nR 키로 다시 시작" % [coins, coins_total], false)
	Audio.play("res://sounds/fall.ogg")

func _on_next_level() -> void:
	if next_level_path.is_empty():
		return
	Ghost.stop_recording(false, 0.0)
	get_tree().paused = false
	get_tree().change_scene_to_file(next_level_path)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R or event.physical_keycode == KEY_R:
			get_tree().paused = false
			get_tree().reload_current_scene()
	elif event is InputEventJoypadButton and event.pressed:
		if event.button_index == JOY_BUTTON_START:
			get_tree().paused = false
			get_tree().reload_current_scene()
