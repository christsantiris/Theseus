extends Node

signal changed(enabled: bool)

const SAVE_PATH := "user://sound.cfg"
var storage_path := SAVE_PATH
var enabled := true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load()
	_apply()


func toggle() -> void:
	set_enabled(not enabled)


func set_enabled(value: bool) -> void:
	enabled = value
	_apply()
	_save()
	changed.emit(enabled)


func button_text() -> String:
	return "Sound On" if enabled else "Sound Off"


func bind_button(button: Button) -> void:
	button.text = button_text()
	if not button.pressed.is_connected(toggle):
		button.pressed.connect(toggle)
	var refresh := func(_enabled: bool) -> void:
		if is_instance_valid(button):
			button.text = button_text()
	changed.connect(refresh)
	button.tree_exiting.connect(func() -> void:
		if changed.is_connected(refresh):
			changed.disconnect(refresh)
	)


func _apply() -> void:
	var master := AudioServer.get_bus_index("Master")
	if master >= 0:
		AudioServer.set_bus_mute(master, not enabled)


func _load() -> void:
	var config := ConfigFile.new()
	if config.load(storage_path) != OK:
		return
	enabled = bool(config.get_value("audio", "enabled", true))


func _save() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "enabled", enabled)
	var error := config.save(storage_path)
	if error != OK:
		push_warning("Sound setting could not be saved: %s" % error_string(error))
