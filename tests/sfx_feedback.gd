extends SceneTree

# Run: godot --headless --path . --script res://tests/sfx_feedback.gd --fixed-fps 60
var failures: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)


func _frames(count: int = 3) -> void:
	for _i in count:
		await physics_frame
		await process_frame


func _run() -> void:
	var sfx := root.get_node_or_null("GameSfx")
	var music := root.get_node_or_null("GameMusic")
	var settings := root.get_node_or_null("SoundSettings")
	_expect(sfx != null, "GameSfx autoload is registered")
	if sfx == null:
		quit(1)
		return

	var orig_sound: bool = settings.enabled if settings != null else true
	if settings != null:
		settings.enabled = true
		settings._apply()

	var keys := ["health_flask", "speed_potion", "player_hit", "player_death", "level_complete"]
	for key in keys:
		var p: AudioStreamPlayer = sfx.player_for(key)
		_expect(p != null, "GameSfx creates player for " + key)
		if p != null:
			_expect(p.bus == "SFX", key + " routes through the SFX bus")
			_expect(p.process_mode == Node.PROCESS_MODE_ALWAYS, key + " continues playing across pause/scene transitions")
			var wav := p.stream as AudioStreamWAV
			_expect(wav != null and wav.data.size() > 1000, key + " loads non-empty AudioStreamWAV data")
	_expect(sfx.player_for("sword_hit") == null, "No extra sword_hit clink player is registered")

	# Load Level 1 and verify gameplay SFX triggers and levels.
	var lr := root.get_node("LevelRun")
	lr.begin_level(1)
	var level := load("res://scenes/levels/level_1.tscn").instantiate() as Node
	root.add_child(level)
	current_scene = level
	await _frames(4)

	var player: Node = level.get_node("Player")
	for enemy in get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)

	# 1. Jump landing is boosted to audible volume and plays on touchdown.
	_expect(player._land.volume_db >= 10.0, "Jump landing SFX is boosted to audible volume over music")
	var jump_ev := InputEventAction.new()
	jump_ev.action = "jump"
	jump_ev.pressed = true
	Input.parse_input_event(jump_ev)
	var land_played := false
	for f in 70:
		await physics_frame
		await process_frame
		if f == 10:
			jump_ev.pressed = false
			Input.parse_input_event(jump_ev)
		if player._land.playing:
			land_played = true
			break
	_expect(land_played, "Landing after a jump plays the landing SFX")
	await _frames(6)

	# 2. Health flask pickup: ignored at full HP, plays when healing.
	sfx.stop_all()
	_expect(not player.heal(2), "Healing at full health does nothing")
	_expect(not sfx.player_for("health_flask").playing, "No heal SFX when already at full health")
	player.health = 3
	_expect(player.heal(2), "Healing below max health succeeds")
	_expect(sfx.player_for("health_flask").playing, "Health flask pickup plays health_flask SFX")

	# 3. Speed potion pickup.
	sfx.stop_all()
	_expect(player.grant_speed_boost(6.0), "Speed potion grants speed boost")
	_expect(sfx.player_for("speed_potion").playing, "Speed potion pickup plays speed_potion SFX")

	# 4. Sword strike uses only the original sword swing (no extra GameSfx clip).
	sfx.stop_all()
	var raider := level.find_child("Raider", true, false)
	_expect(raider != null, "Level 1 has a Raider for combat check")
	if raider != null:
		player.global_position = Vector2(raider.global_position.x - 18.0, raider.global_position.y)
		player.sprite.flip_h = false
		var ev := InputEventAction.new()
		ev.action = "attack"
		ev.pressed = true
		Input.parse_input_event(ev)
		await _frames(6)
		ev.pressed = false
		Input.parse_input_event(ev)
		for key in keys:
			_expect(not sfx.player_for(key).playing, "Sword strike does not trigger GameSfx " + key)

	# 5. Non-fatal hit plays player_hit SFX (and not death).
	sfx.stop_all()
	player.health = 3
	player._hurt_lock = 0.0
	player.hurt(1)
	_expect(sfx.player_for("player_hit").playing, "Non-fatal damage plays player_hit SFX")
	_expect(not sfx.player_for("player_death").playing, "Non-fatal damage does not play player_death SFX")

	# 6. Entering unlocked temple gate plays level_complete SFX even while tree is paused.
	sfx.stop_all()
	level._on_gate_entry_started(player)
	_expect(paused, "Gate entry pauses gameplay")
	_expect(sfx.player_for("level_complete").playing, "Entering level exit plays level_complete SFX under pause")
	paused = false
	level._entering_temple = false

	# 7. Fatal hit plays player_death SFX and ducks background music so death is clearly audible.
	sfx.stop_all()
	if music != null:
		music.restore_volume()
	player.health = 1
	player._hurt_lock = 0.0
	player.hurt(1)
	_expect(sfx.player_for("player_death").playing, "Fatal damage plays player_death SFX")
	_expect(not sfx.player_for("player_hit").playing, "Fatal damage plays death stinger instead of hurt hit")
	if music != null:
		_expect(music._music.volume_db <= -20.0, "Fatal damage ducks GameMusic so death SFX cuts through clearly")
		music.restore_volume()
		_expect(is_equal_approx(music._music.volume_db, 0.0), "GameMusic.restore_volume() returns music to 0 dB")

	# 8. Timer expiry also plays player_death SFX and ducks background music.
	sfx.stop_all()
	player.health = 3
	level._advance_clock(level.layout.TIME_LIMIT)
	_expect(sfx.player_for("player_death").playing, "Countdown reaching zero plays player_death SFX")
	if music != null:
		_expect(music._music.volume_db <= -20.0, "Timer expiry ducks GameMusic so death SFX cuts through clearly")
		music.restore_volume()

	# 9. Sound toggle mutes Master bus (affecting SFX bus).
	if settings != null:
		settings.enabled = false
		settings._apply()
		_expect(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "Sound Off mutes Master bus for all SFX")
		settings.enabled = orig_sound
		settings._apply()

	sfx.stop_all()
	if is_instance_valid(level):
		level.free()
	print("PASS: jump landing boost, pickups, metal damage hit, death stinger + music ducking, and level complete SFX all verified." if failures.is_empty() else str(failures))
	quit(0 if failures.is_empty() else 1)
