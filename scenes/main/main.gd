extends Node2D

const ThemeHelpers := preload("res://scenes/ui/theme_helpers.gd")
const TheseusArt := preload("res://scenes/player/theseus_art.gd")

@onready var title_screen: Control = $UI/TitleScreen
@onready var controls_screen: Control = $UI/ControlsScreen
@onready var share_screen: Control = $UI/ShareScreen
@onready var menu: PanelContainer = $UI/TitleScreen/Menu
@onready var options_row: HBoxContainer = $UI/TitleScreen/Menu/Content/OptionsRow
@onready var new_game_button: Button = $UI/TitleScreen/Menu/Content/PlayRow/NewGame
@onready var load_button: Button = $UI/TitleScreen/Menu/Content/PlayRow/Load
@onready var controls_button: Button = $UI/TitleScreen/Menu/Content/OptionsRow/Controls
@onready var sound_button: Button = $UI/TitleScreen/Menu/Content/OptionsRow/Sound
@onready var hint: Label = $UI/TitleScreen/Menu/Content/Hint
var privacy_button: Button
var share_button: Button
var _share_sheet: Object

enum ShareMode { NONE, IOS_SHEET, DESKTOP_MENU }

const SHARE_SHEET_CLASS := "ShareSheet"
const SHARE_TEXT := "Play Theseus, a retro adventure through ancient Greece."
const SHARE_URL := "https://theseus-adventure.web.app"


static func share_mode_for(os_name: String, is_mobile: bool, is_web: bool, has_ios_sheet: bool) -> int:
	if os_name == "iOS":
		return ShareMode.IOS_SHEET if has_ios_sheet else ShareMode.NONE
	if is_mobile or is_web:
		return ShareMode.NONE
	return ShareMode.DESKTOP_MENU


func _ready() -> void:
	get_tree().paused = false
	var hero := AnimatedSprite2D.new()
	hero.name = "Theseus"
	TheseusArt.configure(hero)
	hero.position = Vector2(80, 151)
	# Stay in front of the painted coast and behind all menu screens.
	hero.z_index = 1
	title_screen.z_index = 2
	controls_screen.z_index = 3
	share_screen.z_index = 3
	$UI.add_child(hero)
	$UI.move_child(hero, 1)
	hero.play("idle")
	# Google requires a way to reopen the ad consent choices where consent applies.
	privacy_button = Button.new()
	privacy_button.name = "PrivacyChoices"
	privacy_button.text = "Privacy Choices"
	privacy_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	privacy_button.pressed.connect(LevelAds.show_privacy_options)
	options_row.add_sibling(privacy_button)
	share_button = Button.new()
	share_button.name = "Share"
	share_button.text = "Share"
	share_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	share_button.pressed.connect(_on_share_pressed)
	share_button.visible = _share_mode() != ShareMode.NONE
	options_row.add_sibling(share_button)
	for button in [new_game_button, load_button, controls_button, sound_button, share_button, privacy_button]:
		ThemeHelpers.style_button(button, 8)
	new_game_button.custom_minimum_size = Vector2(54, 16)
	load_button.custom_minimum_size = Vector2(54, 16)
	controls_button.custom_minimum_size = Vector2(54, 16)
	sound_button.custom_minimum_size = Vector2(54, 16)
	share_button.custom_minimum_size = Vector2(112, 16)
	privacy_button.custom_minimum_size = Vector2(112, 16)
	SoundSettings.bind_button(sound_button)
	LevelAds.consent_changed.connect(_update_privacy_button)
	_update_privacy_button()
	controls_screen.back_pressed.connect(_on_controls_back)
	share_screen.configure(SHARE_TEXT, SHARE_URL)
	share_screen.back_pressed.connect(_on_share_back)
	_show_title()


func _exit_tree() -> void:
	if is_instance_valid(_share_sheet):
		_share_sheet.free()
		_share_sheet = null


func _share_mode() -> int:
	return share_mode_for(
		OS.get_name(),
		OS.has_feature("mobile") or MobileControls.enabled,
		OS.has_feature("web"),
		ClassDB.class_exists(SHARE_SHEET_CLASS)
	)


func _update_privacy_button() -> void:
	privacy_button.visible = LevelAds.privacy_options_required()
	_fit_menu()


func _on_share_pressed() -> void:
	match _share_mode():
		ShareMode.IOS_SHEET:
			_open_ios_share_sheet()
		ShareMode.DESKTOP_MENU:
			title_screen.hide()
			share_screen.show()
			share_screen.refresh()


func _open_ios_share_sheet() -> void:
	if not ClassDB.class_exists(SHARE_SHEET_CLASS):
		return
	if _share_sheet == null:
		_share_sheet = ClassDB.instantiate(SHARE_SHEET_CLASS)
	if _share_sheet == null:
		return
	# The iPad popover points at the button, in window pixels.
	var to_window := get_viewport().get_screen_transform() * share_button.get_global_transform_with_canvas()
	var anchor := Rect2(to_window.origin, share_button.size * to_window.get_scale())
	_share_sheet.call("share", SHARE_TEXT, SHARE_URL, anchor)


func _on_new_game_pressed() -> void:
	LevelRun.begin_run()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/levels/level_1.tscn")


func _on_load_pressed() -> void:
	if not LevelRun.can_load():
		hint.text = "Reach Level 2 to continue"
		return
	get_tree().paused = false
	get_tree().change_scene_to_file(LevelRun.scene_path())


func _on_controls_pressed() -> void:
	title_screen.hide()
	controls_screen.show()
	controls_screen.refresh()


func _on_controls_back() -> void:
	_show_title()


func _on_share_back() -> void:
	_show_title()


func _process(_delta: float) -> void:
	if title_screen.visible:
		_fit_menu()


func _fit_menu() -> void:
	var height := menu.get_combined_minimum_size().y
	menu.offset_bottom = -4.0
	menu.offset_top = -4.0 - height


func _show_title() -> void:
	hint.text = ""
	controls_screen.hide()
	share_screen.hide()
	title_screen.show()
	_fit_menu()
	new_game_button.grab_focus()
