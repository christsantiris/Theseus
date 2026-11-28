extends SceneTree

# Run: godot --headless --path . --script res://tests/peltast_behavior.gd --fixed-fps 60
class Target:
	extends CharacterBody2D
	var health := 10
	var hits := 0

	func hurt(amount: int) -> void:
		health -= amount
		hits += 1


var failures: Array[String] = []
var throws := 0


func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)


func _frames(count: int) -> void:
	for index in count:
		await physics_frame


func _solid(rectangle: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = rectangle.get_center()
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rectangle.size
	collision.shape = shape
	body.add_child(collision)
	root.add_child(body)
	return body


func _until(peltast: Node, state: String, limit: int = 100) -> bool:
	for frame in limit:
		await physics_frame
		if peltast._state == state:
			return true
	return false


func _reset_attack(peltast: Node, player: Target) -> void:
	peltast.position = Vector2(200, 152)
	peltast.direction = 1
	peltast._enter("patrol")
	peltast._cooldown = 0.0
	player.position = Vector2(232, 152)


func _run() -> void:
	root.child_entered_tree.connect(func(child: Node) -> void:
		if child.get_script() == preload("res://scenes/projectiles/thrown_weapon.gd"):
			throws += 1)
	_solid(Rect2(0, 152, 600, 32))
	var player := Target.new()
	player.position = Vector2(500, 152)
	player.collision_layer = 2
	player.collision_mask = 1
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(14, 44)
	collision.shape = shape
	collision.position.y = -22
	player.add_child(collision)
	root.add_child(player)
	player.add_to_group("player")
	var peltast = load("res://scenes/enemies/peltast.tscn").instantiate()
	peltast.position = Vector2(200, 152)
	peltast.direction = -1
	peltast.patrol_left = 48.0
	peltast.patrol_right = 400.0
	root.add_child(peltast)
	var original_children := root.get_child_count()
	await _frames(200)
	_expect(peltast._state_time == 0.0 and peltast.position.x == 200.0, "Distant Peltast remains dormant without timer attacks")
	player.position = Vector2(340, 152)
	_expect(await _until(peltast, "windup", 30), "Peltast opens with a ranged windup before Theseus closes")
	var planted_open: float = peltast.position.x
	_expect(await _until(peltast, "jab", 45), "Ranged windup releases the javelin")
	var javelin: Node = null
	for child in root.get_children():
		if child.is_in_group("thrown_weapons"):
			javelin = child
			break
	_expect(javelin != null and javelin.kind == "javelin", "The opening attack throws a javelin")
	_expect(absf(peltast.position.x - planted_open) < 1.0, "The throw stays planted")
	for child in root.get_children():
		if child.is_in_group("thrown_weapons"):
			child.free()
	peltast.set_physics_process(false)
	peltast.position = Vector2(200, 152)
	player.position = Vector2(232, 120)
	_expect(not peltast._can_engage(), "No jab against a player on a different terrace")
	player.position = Vector2(232, 152)
	var wall := _solid(Rect2(216, 72, 8, 80))
	await _frames(3)
	_expect(not peltast._can_engage(), "Walls block engagement")
	wall.free()
	await _frames(3)
	_reset_attack(peltast, player)
	peltast.set_physics_process(true)
	_expect(await _until(peltast, "windup"), "Close targets trigger the jab windup")
	var planted_x: float = peltast.position.x
	player.position = peltast.position + Vector2(10, 0)
	await _frames(15)
	_expect(peltast._state == "windup" and player.hits == 0, "Readable windup causes no body-contact damage")
	player.position = peltast.position + Vector2(80, 0)
	_expect(await _until(peltast, "jab"), "Windup advances to the jab")
	_expect(root.get_child_count() == original_children, "Jab never creates a thrown weapon")
	_expect(peltast.javelin_strike.get_parent() == peltast, "Weapon hitbox remains attached to Peltast")
	_expect(await _until(peltast, "recover"), "Jab ends in recovery")
	_expect(absf(peltast.position.x - planted_x) < 0.1 and player.hits == 0, "Jab is stationary and cannot hit a retreating target at range")
	player.position = peltast.position
	await _frames(15)
	_expect(peltast._state == "recover" and player.hits == 0, "Recovery is safe for counterattacking")
	_reset_attack(peltast, player)
	_expect(await _until(peltast, "windup"), "Another jab can begin")
	player.position = peltast.position + Vector2(-12, 0)
	_expect(await _until(peltast, "jab"), "A baited jab still follows through")
	_expect(peltast.direction == 1, "Jab does not turn after the windup")
	_expect(await _until(peltast, "recover"), "Baited jab recovers")
	_expect(player.hits == 0, "Moving behind the windup avoids the strike")
	_reset_attack(peltast, player)
	_expect(await _until(peltast, "windup"), "Jump-defense case begins")
	player.position.y -= 37.0
	_expect(await _until(peltast, "jab"), "Jumped jab still follows through")
	_expect(await _until(peltast, "recover"), "Jumped jab recovers")
	_expect(player.hits == 0, "Existing full-jump height clears the held javelin")
	_reset_attack(peltast, player)
	_expect(await _until(peltast, "windup"), "Hit case begins")
	_expect(await _until(peltast, "jab"), "Hit case reaches active frames")
	_expect(await _until(peltast, "recover"), "Hit case completes")
	_expect(player.hits == 1 and player.health == 9, "Jab deals exactly one damage per target")
	var awarded := {"points": 0}
	peltast.defeated.connect(func(points: int) -> void: awarded.points += points)
	peltast.sword_hit()
	_expect(peltast.alive and peltast.hp == 1, "Sword damage still works during recovery")
	_expect(not peltast.can_be_stomped() and not peltast.stomp(), "Legacy stomp callback cannot automatically defeat Peltast")
	_expect(peltast.alive and peltast.hp == 1, "Legacy stomp callback leaves enemy health unchanged")
	peltast.sword_hit()
	_expect(not peltast.alive and awarded.points == 100, "Second sword hit defeats Peltast and awards its existing score")
	peltast.set_physics_process(false)
	await _check_single_throw(player)
	await _check_telchines(player)
	await _check_javelins(player)
	player.free()
	await _check_playable_dodge()
	for child in root.get_node("GameMusic").get_children():
		if child is AudioStreamPlayer:
			child.stop()
			child.stream = null
	OS.delay_msec(150)
	if failures.is_empty():
		print("PASS: Peltast dormancy, one throw per life across level tunings and both directions, melee-only pursuit after throwing, fast Telchine trident-only jabs, duckable javelin flight, terrain limits, hits, walls and lifetime, close jab, elevation, walls, windup, retreat/jump/side-step counters, recovery, single-hit damage, no automatic stomp kills, and score.")
	else:
		print("FAILURES: ", failures)
	quit(0 if failures.is_empty() else 1)


func _check_single_throw(player: Target) -> void:
	const Difficulty := preload("res://scenes/levels/difficulty.gd")
	for number in [1, 3, 4, 7, 9]:
		for facing in [-1, 1]:
			var peltast = load("res://scenes/enemies/peltast.tscn").instantiate()
			peltast.tuning = Difficulty.for_level(number)
			peltast.position = Vector2(300, 152)
			peltast.direction = facing
			peltast.patrol_left = 48.0
			peltast.patrol_right = 552.0
			player.position = peltast.position + Vector2(facing * 32, 0)
			player.health = 100
			player.hits = 0
			root.add_child(peltast)
			var before := throws
			_expect(await _until(peltast, "windup", 30), "A fresh Peltast can start in melee")
			_expect(await _until(peltast, "recover", 65), "The first melee jab completes")
			_expect(throws == before and peltast._can_throw(), "Melee before throwing does not consume the one javelin")
			player.position = peltast.position + Vector2(facing * 140, 0)
			_expect(await _until(peltast, "windup", 150), "A fresh Peltast retains its own ranged attack")
			paused = true
			await _frames(6)
			_expect(throws == before and peltast._can_throw(), "Paused windup does not release or consume a javelin")
			paused = false
			_expect(await _until(peltast, "jab", 50), "The one ranged attack releases normally")
			_expect(throws == before + 1 and peltast._ranged, "Each Peltast releases exactly one ranged projectile")
			# Spending the javelin must not turn this same throw into a melee hit.
			player.position = peltast.position + Vector2(facing * 32, 0)
			for weapon in get_nodes_in_group("thrown_weapons"):
				weapon.free()
			var hits := player.hits
			await _frames(5)
			_expect(player.hits == hits, "The throwing animation does not also deal a melee hit")
			# Keep the target outside jab range for longer than two attack cycles.
			var start_x: float = peltast.position.x
			for frame in 300:
				player.position = peltast.position + Vector2(facing * 100, 0)
				await physics_frame
			_expect(throws == before + 1 and not peltast._can_engage(), "Cooldowns cannot replenish the throw or cause distant melee attacks")
			_expect((peltast.position.x - start_x) * facing > 40, "A spent Peltast pursues Theseus for melee")
			player.position = peltast.position + Vector2(facing * 300, 0)
			await _frames(4)
			_expect(not peltast._has_focus, "Retreat releases the encounter focus")
			player.position = peltast.position + Vector2(facing * 100, 0)
			await _frames(4)
			peltast.sword_hit()
			peltast._throw_weapon()
			_expect(peltast._has_focus and throws == before + 1, "Reacquiring Theseus, taking damage and a repeated launch call do not restore the throw")
			player.position = peltast.position + Vector2(facing * 32, 0)
			_expect(await _until(peltast, "jab", 100), "A spent Peltast still attacks in melee")
			_expect(not peltast._ranged, "The spent Peltast selects a held-javelin jab")
			hits = player.hits
			_expect(await _until(peltast, "recover", 20), "The melee attack recovers normally")
			_expect(player.hits == hits + 1 and throws == before + 1, "The post-throw jab deals one melee hit without another projectile")
			peltast.free()
			for weapon in get_nodes_in_group("thrown_weapons"):
				weapon.free()
	player.health = 10
	player.hits = 0


func _check_telchines(player: Target) -> void:
	for facing in [-1, 1]:
		var telchine = load("res://scenes/enemies/telchine.tscn").instantiate()
		telchine.position = Vector2(200, 152)
		telchine.direction = facing
		telchine.patrol_left = 48.0
		telchine.patrol_right = 400.0
		root.add_child(telchine)
		player.position = Vector2(200 + facing * 130, 152)
		player.health = 10
		player.hits = 0
		await _frames(90)
		_expect(telchine._state == "patrol" and player.hits == 0 and get_nodes_in_group("thrown_weapons").is_empty(),
			"Telchine closes distance without a ranged attack in either direction")
		# Even a caller of the inherited launch method cannot make it throw.
		telchine._throw_weapon()
		_expect(get_nodes_in_group("thrown_weapons").is_empty(), "Telchine cannot launch an inherited projectile")
		telchine.position = Vector2(200, 152)
		telchine.direction = facing
		telchine._enter("patrol")
		telchine._cooldown = 0.0
		player.position = Vector2(200 + facing * 32, 152)
		_expect(await _until(telchine, "windup", 10), "Nearby targets trigger a Telchine trident windup")
		var planted: float = telchine.position.x
		paused = true
		var before: float = telchine._state_time
		await _frames(6)
		_expect(telchine._state_time == before and player.hits == 0, "Pause freezes the trident windup")
		paused = false
		var windup_start := Engine.get_physics_frames()
		_expect(await _until(telchine, "jab", 30), "Telchine uses its held-trident jab")
		var windup_seconds := (Engine.get_physics_frames() - windup_start) / 60.0
		_expect(windup_seconds >= 0.20 and windup_seconds <= 0.29, "Trident windup is faster than before and stays readable")
		_expect(not telchine._ranged and telchine.javelin_strike.get_parent() == telchine,
			"Trident and melee hitbox stay attached to Telchine")
		_expect(await _until(telchine, "recover", 20), "The trident jab exposes a recovery window")
		_expect(player.hits == 1 and absf(telchine.position.x - planted) < 0.1,
			"The planted trident jab deals one hit in either direction")
		_expect(await _until(telchine, "patrol", 65), "Recovery ends normally")
		var cooldown_start := Engine.get_physics_frames()
		_expect(await _until(telchine, "windup", 55), "Telchine can repeat its jab sooner")
		_expect((Engine.get_physics_frames() - cooldown_start) / 60.0 <= 0.5,
			"Trident begins its next windup within half a second of recovery")
		_expect(get_nodes_in_group("thrown_weapons").is_empty(), "Repeated Telchine attacks never spawn projectiles")
		telchine.free()


func _check_javelins(player: Target) -> void:
	var weapon_script := load("res://scenes/projectiles/thrown_weapon.gd")
	for facing in [-1, 1]:
		var weapon: CharacterBody2D = weapon_script.new()
		weapon.position = Vector2(200, 112)
		root.add_child(weapon)
		weapon.launch(facing, "javelin")
		player.position = Vector2(200 + facing * 100, 152)
		player.health = 10
		player.hits = 0
		var sprite: Sprite2D = weapon.get_node("JavelinArt")
		_expect(sprite.texture.get_width() <= 4096 and sprite.texture.get_height() <= 4096,
			"Detailed javelin art fits mobile texture limits")
		var art_bounds: Rect2 = sprite.global_transform * sprite.get_rect()
		var collision: CollisionShape2D = weapon.get_child(0)
		var hit_bounds: Rect2 = collision.global_transform * collision.shape.get_rect()
		var painted_tip: float = art_bounds.end.x if facing > 0 else art_bounds.position.x
		var collision_tip: float = hit_bounds.end.x if facing > 0 else hit_bounds.position.x
		_expect(is_equal_approx(painted_tip, collision_tip), "Javelin artwork keeps its tip aligned with the leading hitbox in both directions")
		await _frames(45)
		_expect(player.hits == 1 and player.health == 9 and not is_instance_valid(weapon),
			"A visible javelin still flies toward the target and deals one hit in either direction")
	var wall := _solid(Rect2(240, 72, 8, 80))
	var blocked: CharacterBody2D = weapon_script.new()
	blocked.position = Vector2(200, 112)
	root.add_child(blocked)
	blocked.launch(1, "javelin")
	player.position = Vector2(300, 152)
	player.hits = 0
	await _frames(45)
	_expect(player.hits == 0 and not is_instance_valid(blocked), "Javelin artwork does not change wall collisions")
	wall.free()
	var expired: CharacterBody2D = weapon_script.new()
	expired.position = Vector2(200, 112)
	root.add_child(expired)
	expired.launch(1, "javelin")
	player.position = Vector2(590, 152)
	await _frames(90)
	_expect(not is_instance_valid(expired) and player.hits == 0, "Flying javelins retain their limited lifetime")


	var step := _solid(Rect2(276, 136, 64, 16))
	var climbing_lane: CharacterBody2D = weapon_script.new()
	climbing_lane.position = Vector2(200, 112)
	root.add_child(climbing_lane)
	climbing_lane.launch(1, "javelin")
	player.position = Vector2(270, 136)
	player.hits = 0
	await _frames(60)
	_expect(player.hits == 0 and not is_instance_valid(climbing_lane),
		"A committed javelin stops before hitting a player straddling the edge of higher footing")
	step.free()


func _check_playable_dodge() -> void:
	change_scene_to_file("res://scenes/levels/level_4.tscn")
	await scene_changed
	var level := current_scene
	var peltast := level.get_node("PeltastHighWall")
	var player: CharacterBody2D = level.player
	var controls := root.get_node("MobileControls")
	for enemy in get_nodes_in_group("enemies"):
		if enemy != peltast:
			enemy.process_mode = Node.PROCESS_MODE_DISABLED
			enemy.collision_layer = 0
			enemy.remove_from_group("enemies")
	peltast.set_physics_process(false)
	peltast.position = Vector2(3328, 152)
	player.position = Vector2(3190, 168)
	await _frames(4)
	_expect(not peltast._can_engage(), "A Peltast cannot queue a throw from a different landing")
	for facing in [-1, 1]:
		peltast.position = Vector2(3328, 152)
		peltast.velocity = Vector2.ZERO
		peltast._enter("patrol")
		peltast._cooldown = 0.0
		peltast._javelin_thrown = false
		peltast._has_focus = false
		player.position = Vector2(3328 + facing * 120, 152)
		player.velocity = Vector2.ZERO
		peltast.set_physics_process(true)
		_expect(await _until(peltast, "windup"), "A flat landing still triggers a ranged windup")
		_duck_input(controls, true)
		await _frames(4)
		_expect(player._ducked, "The real crouch engages during the throw warning")
		await _frames(115)
		_expect(peltast._javelin_thrown and player.health == player.MAX_HEALTH,
			"The thrown javelin clears a stationary crouch from either side")
		_duck_input(controls, false)
		peltast.set_physics_process(false)


func _duck_input(controls: Node, pressed: bool) -> void:
	if controls.enabled:
		var event := InputEventScreenTouch.new()
		event.position = controls.buttons.duck.position
		event.pressed = pressed
		root.push_input(event, true)
		Input.flush_buffered_events()
	elif pressed:
		Input.action_press("duck")
	else:
		Input.action_release("duck")
