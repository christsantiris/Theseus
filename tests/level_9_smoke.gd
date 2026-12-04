extends SceneTree

const Layout := preload("res://scenes/levels/level_9_layout.gd")
var _failures: Array[String] = []
var _controls: Node
var _held := {"move_right": false, "jump": false}


func _initialize() -> void:
	_run.call_deferred()


func _expect(value: bool, message: String) -> void:
	if not value:
		_failures.append(message)
		push_error(message)


func _input(action: String, pressed: bool) -> void:
	if _held[action] == pressed:
		return
	_held[action] = pressed
	if _controls.enabled:
		var event := InputEventScreenTouch.new()
		event.index = 0 if action == "move_right" else 1
		event.position = _controls.buttons[action].position
		event.pressed = pressed
		root.push_input(event, true)
		Input.flush_buffered_events()
	elif pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)


func _run() -> void:
	_controls = root.get_node("MobileControls")
	var state := root.get_node("LevelRun")
	state.begin_level(8, 500)
	change_scene_to_file(state.scene_path())
	await scene_changed
	current_scene._on_gate_entered()
	_expect(current_scene.next_button.text == "Continue to Level 9", "Atlantis offers Knossos")
	current_scene._on_next_pressed()
	await scene_changed
	var level := current_scene
	_expect(level.level_number == 9 and level.player.position == Layout.START and level._score == 500,
		"Knossos starts at the foothills and carries the campaign score")
	var music := root.get_node("GameMusic")
	_expect(music._active_path.ends_with("/March_on_Olympos.mp3") and music._music.stream.loop,
		"Knossos plays the requested track on a loop")
	_verify_encounters(level)
	await _verify_palace_exit_zone(level)
	await _traverse(level)
	_expect(level._complete and level.next_button.text == "Continue to Level 10", "The palace gate leads into Level 10")
	if level._complete:
		level._on_next_pressed()
		await scene_changed
		_expect(current_scene.level_number == 10 and current_scene.has_node("Minotaur"),
			"The campaign loads the Labyrinth with its final boss")
	music._music.stop()
	music._music.stream = null
	if _failures.is_empty():
		print("PASS: Atlantis to Knossos to Labyrinth, grounded encounters, music, palace gate and full terrain route.")
	quit(int(not _failures.is_empty()))


func _verify_encounters(level: Node) -> void:
	var roster := {"bronze_bull": 0, "peltast": 0, "raider": 0, "telchine": 0}
	for encounter: Dictionary in Layout.ENEMIES:
		var enemy := level.get_node(String(encounter.name))
		roster[encounter.kind] += 1
		_expect(enemy.position.y == Layout.surface_at(encounter.position.x)
			and enemy.position.y == Layout.surface_at(encounter.patrol.x)
			and enemy.position.y == Layout.surface_at(encounter.patrol.y), "Each enemy is supported along its patrol")
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
		enemy.collision_layer = 0
		enemy.remove_from_group("enemies")
	_expect(roster == {"bronze_bull": 4, "peltast": 5, "raider": 4, "telchine": 4}, "All four requested enemy types populate Knossos")
	_expect(level.get_node(Layout.GATE_GUARD).hp == 5 and not level._gate.unlocked
		and level._gate.get_node("BronzeGrille").visible, "The elite palace Bull guards a locked gate")
	for pit: Dictionary in Layout.PITS:
		_expect(level.has_node(pit.name) and Layout.surface_at(pit.position.x + 2) == pit.position.y + pit.depth,
			"Each spike pit has a recessed floor")


func _verify_palace_exit_zone(level: Node) -> void:
	# Verify the locked gate barrier blocks low enemy corridor probes (Bronze Bull y=-12).
	var bull := level.get_node(Layout.GATE_GUARD)
	var orig_bull_pos: Vector2 = bull.position
	var orig_bull_dir: int = bull.direction
	bull.position = Vector2(Layout.EXIT.x - 32.0, Layout.FLOOR_Y)
	bull.direction = 1
	await physics_frame
	_expect(not bull._corridor_clear(40.0), "Locked Knossos gate barrier blocks the Bronze Bull corridor raycast down to floor level")
	bull.position = orig_bull_pos
	bull.direction = orig_bull_dir
	# Verify unlocking while standing at the doorway (or past the gate) enters immediately with no dead zone.
	var player: CharacterBody2D = level.player
	var orig_pos := player.position
	for test_x in [Layout.EXIT.x - 16.0, Layout.EXIT.x + 32.0]:
		player.position = Vector2(test_x, Layout.FLOOR_Y)
		await physics_frame
		_expect(level._gate._within_exit_zone(player), "Palace exit covers x=%.0f without a dead zone" % test_x)
	player.position = orig_pos
	await physics_frame


func _traverse(level: Node) -> void:
	var player: CharacterBody2D = level.player
	for tick in 4:
		await physics_frame
	var left_floor := false
	for tick in 6250:
		await physics_frame
		if level._complete:
			break
		if level._entering_temple:
			continue
		var feet := player.position
		var wait_for_fire := false
		for definition: Dictionary in Layout.KILNS:
			var distance: float = definition.position.x - feet.x
			if distance >= 8.0 and distance <= 14.0:
				var jets := level.get_node(definition.name)
				var time_to_fire: float = jets.durations.x + jets.durations.y - jets.elapsed
				wait_for_fire = time_to_fire < (distance + jets.width + 10.0) / player.SPEED
		_input("move_right", not wait_for_fire)
		if not player.is_on_floor():
			left_floor = true
		elif _held.jump and left_floor:
			_input("jump", false)
		elif not _held.jump and _jump_ahead(feet):
			left_floor = false
			_input("jump", true)
		if feet.x > Layout.EXIT.x - 48 and not level._gate.unlocked:
			level.get_node(Layout.GATE_GUARD).die()
			_expect(not level._gate.get_node("BronzeGrille").visible, "Defeating the palace Bull opens the artwork and gate")
	_input("jump", false)
	_input("move_right", false)
	_expect(level._complete and player.health == player.MAX_HEALTH,
		"All five pits, terraces and fire banks can be crossed without damage, ending at %s" % player.position)


func _jump_ahead(feet: Vector2) -> bool:
	for pit: Dictionary in Layout.PITS:
		var distance: float = pit.position.x - feet.x
		if distance > -4 and distance <= 3.0:
			return true
	for step: Rect2 in Layout.PLATFORMS:
		var distance := step.position.x - feet.x
		if distance > -7.0 and distance <= 24.0 and feet.y > step.position.y + 4.0:
			return true
	return false
