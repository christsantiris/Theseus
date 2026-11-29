extends SceneTree

# Run: godot --headless --path . --script res://tests/sound_toggle.gd --fixed-fps 60
var failures: Array[String] = []
var settings: Node
var original_enabled := true
var original_path := ""


func _initialize() -> void:
	call_deferred("_run")


func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error(message)


func _frames(count: int = 3) -> void:
	for _frame in count:
		await physics_frame
		await process_frame


func _muted() -> bool:
	return AudioServer.is_bus_mute(AudioServer.get_bus_index("Master"))


func _run() -> void:
	settings = root.get_node("SoundSettings")
	original_enabled = settings.enabled
	original_path = settings.storage_path
	settings.storage_path = "user://sound_test_%d.cfg" % OS.get_process_id()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.storage_path))
	settings.set_enabled(true)
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	await _frames(4)
	var title := current_scene
	var title_sound: Button = title.sound_button
	_expect(title_sound.text == "Sound On" and not _muted(), "The title menu starts with sound on")
	title_sound.pressed.emit()
	await _frames()
	_expect(title_sound.text == "Sound Off" and _muted() and not settings.enabled, "The title menu turns sound off")
	var music: AudioStreamPlayer = root.get_node("GameMusic")._music
	_expect(music.playing and music.bus == "Music", "Muted music stays on the Music bus and keeps its place")
	root.get_node("LevelRun").begin_level(1)
	change_scene_to_file("res://scenes/levels/level_1.tscn")
	await scene_changed
	await _frames(4)
	for enemy in get_nodes_in_group("enemies"):
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	var level := current_scene
	level._set_paused(true)
	await _frames()
	var pause_sound: Button = level.sound_button
	_expect(paused and pause_sound.visible and pause_sound.text == "Sound Off", "Pause shows the saved sound choice")
	pause_sound.pressed.emit()
	await _frames()
	_expect(paused and pause_sound.text == "Sound On" and not _muted(), "Pause can turn sound back on without resuming")
	var saved := ConfigFile.new()
	var loaded: bool = saved.load(settings.storage_path) == OK and bool(saved.get_value("audio", "enabled", false))
	_expect(loaded, "The sound choice is saved on this device")
	settings.enabled = false
	settings._load()
	_expect(settings.enabled, "A later launch reads the saved sound choice")
	_restore()
	print("PASS: title and pause sound toggles mute music and effects and remember the choice." if failures.is_empty() else str(failures))
	quit(0 if failures.is_empty() else 1)


func _restore() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings.storage_path))
	settings.storage_path = original_path
	settings.set_enabled(original_enabled)
