extends Control

signal back_pressed

const ThemeHelpers := preload("res://scenes/ui/theme_helpers.gd")
const MAC_SHARE_CLASS := "MacShareSheet"

var share_text := "Play Theseus, a retro adventure through ancient Greece."
var share_url := "https://theseus-adventure.web.app"

var panel: PanelContainer
var status_label: Label
var copy_button: Button
var x_button: Button
var facebook_button: Button
var email_button: Button
var mac_share_button: Button
var back_button: Button
var _mac_sheet: RefCounted


static func x_url(text: String, url: String) -> String:
	return "https://x.com/intent/tweet?text=%s&url=%s" % [text.uri_encode(), url.uri_encode()]


static func facebook_url(url: String) -> String:
	return "https://www.facebook.com/sharer/sharer.php?u=%s" % url.uri_encode()


static func email_url(subject: String, text: String, url: String) -> String:
	return "mailto:?subject=%s&body=%s" % [subject.uri_encode(), (text + "\n" + url).uri_encode()]


func _ready() -> void:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	panel = PanelContainer.new()
	center.add_child(panel)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 3)
	panel.add_child(rows)

	var title := Label.new()
	title.text = "SHARE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.theme_type_variation = &"CarvedHeading"
	rows.add_child(title)

	status_label = Label.new()
	status_label.text = share_url
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.theme_type_variation = &"CarvedLabel"
	rows.add_child(status_label)

	var top_row := HBoxContainer.new()
	top_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_row.add_theme_constant_override("separation", 4)
	rows.add_child(top_row)

	copy_button = _make_button("Copy Link", Vector2(72, 16), _on_copy_pressed)
	x_button = _make_button("Post on X", Vector2(72, 16), _on_x_pressed)
	top_row.add_child(copy_button)
	top_row.add_child(x_button)

	var bottom_row := HBoxContainer.new()
	bottom_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bottom_row.add_theme_constant_override("separation", 4)
	rows.add_child(bottom_row)

	facebook_button = _make_button("Facebook", Vector2(72, 16), _on_facebook_pressed)
	email_button = _make_button("Email", Vector2(72, 16), _on_email_pressed)
	bottom_row.add_child(facebook_button)
	bottom_row.add_child(email_button)

	mac_share_button = _make_button("Mac Share Menu", Vector2(148, 16), _on_mac_share_pressed)
	mac_share_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rows.add_child(mac_share_button)

	back_button = _make_button("Back", Vector2(64, 16), func() -> void: back_pressed.emit())
	back_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rows.add_child(back_button)

	refresh()


func configure(text: String, url: String) -> void:
	share_text = text
	share_url = url
	if status_label != null:
		status_label.text = share_url


func refresh() -> void:
	if status_label != null:
		status_label.text = share_url
	if mac_share_button != null:
		mac_share_button.visible = ClassDB.class_exists(MAC_SHARE_CLASS)
	if copy_button != null and visible:
		copy_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		back_pressed.emit()
		get_viewport().set_input_as_handled()


func _make_button(caption: String, minimum: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = minimum
	ThemeHelpers.style_button(button, 8)
	button.pressed.connect(callback)
	return button


func _on_copy_pressed() -> void:
	DisplayServer.clipboard_set(share_url)
	status_label.text = "Link copied!"


func _on_x_pressed() -> void:
	_open_url(x_url(share_text, share_url), "Opened X in browser")


func _on_facebook_pressed() -> void:
	_open_url(facebook_url(share_url), "Opened Facebook in browser")


func _on_email_pressed() -> void:
	_open_url(email_url("Theseus", share_text, share_url), "Opened mail app")


func _on_mac_share_pressed() -> void:
	if not ClassDB.class_exists(MAC_SHARE_CLASS):
		return
	if _mac_sheet == null:
		_mac_sheet = ClassDB.instantiate(MAC_SHARE_CLASS) as RefCounted
	if _mac_sheet == null:
		return
	var to_window := get_viewport().get_screen_transform() * mac_share_button.get_global_transform_with_canvas()
	var anchor := Rect2(to_window.origin, mac_share_button.size * to_window.get_scale())
	if _mac_sheet.call("share", share_text, share_url, anchor):
		status_label.text = "Mac share menu opened"


func _open_url(url: String, feedback: String) -> void:
	if OS.shell_open(url) == OK:
		status_label.text = feedback
	else:
		DisplayServer.clipboard_set(share_url)
		status_label.text = "Link copied!"
