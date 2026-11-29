extends SceneTree

# Run: godot --headless --path . --script res://tests/share_feature.gd --fixed-fps 60
const ShareScreen := preload("res://scenes/ui/share_screen.gd")

var failures: Array[String] = []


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


func _run() -> void:
	var MainScript: Script = load("res://scenes/main/main.gd")
	# Platform routing: mobile iOS uses the native sheet, desktop uses the share
	# overlay, and Android/Web/mobile-preview keep Share hidden.
	_expect(
		MainScript.share_mode_for("iOS", true, false, true) == MainScript.ShareMode.IOS_SHEET,
		"iOS with ShareSheet selects the iOS native share sheet"
	)
	_expect(
		MainScript.share_mode_for("iOS", true, false, false) == MainScript.ShareMode.NONE,
		"iOS without ShareSheet hides Share"
	)
	_expect(
		MainScript.share_mode_for("Android", true, false, false) == MainScript.ShareMode.NONE,
		"Android hides Share"
	)
	_expect(
		MainScript.share_mode_for("macOS", true, false, false) == MainScript.ShareMode.NONE,
		"Desktop mobile-controls preview hides desktop Share"
	)
	_expect(
		MainScript.share_mode_for("Web", false, true, false) == MainScript.ShareMode.NONE,
		"Web hides Share"
	)
	for desktop_os in ["macOS", "Windows", "Linux"]:
		_expect(
			MainScript.share_mode_for(desktop_os, false, false, false) == MainScript.ShareMode.DESKTOP_MENU,
			desktop_os + " desktop selects the desktop Share overlay"
		)

	# URL builders encode the text and link properly.
	var x_link := ShareScreen.x_url(MainScript.SHARE_TEXT, MainScript.SHARE_URL)
	_expect(x_link.begins_with("https://x.com/intent/tweet?text=") and "&url=" in x_link and "theseus-adventure.web.app" in x_link, "X share URL includes encoded text and link")
	var fb_link := ShareScreen.facebook_url(MainScript.SHARE_URL)
	_expect(fb_link.begins_with("https://www.facebook.com/sharer/sharer.php?u=") and "theseus-adventure.web.app" in fb_link, "Facebook share URL includes encoded link")
	var mail_link := ShareScreen.email_url("Theseus", MainScript.SHARE_TEXT, MainScript.SHARE_URL)
	_expect(mail_link.begins_with("mailto:?subject=Theseus&body=") and "theseus-adventure.web.app" in mail_link, "Email share URL includes subject, text and link")

	# Live title screen checks on desktop.
	change_scene_to_file("res://scenes/main/main.tscn")
	await scene_changed
	await _frames(4)
	var title := current_scene
	var viewport_rect := root.get_visible_rect()
	_expect(title.share_button.visible, "Desktop title screen shows Share")
	_expect(viewport_rect.encloses(title.menu.get_global_rect()), "Desktop title menu fits viewport")

	title.share_button.pressed.emit()
	await _frames(4)
	_expect(not title.title_screen.visible and title.share_screen.visible, "Clicking Share on desktop opens the Share overlay")
	_expect(viewport_rect.encloses(title.share_screen.panel.get_global_rect()), "Share overlay fits viewport")
	_expect(title.share_screen.copy_button.visible and title.share_screen.x_button.visible and title.share_screen.facebook_button.visible and title.share_screen.email_button.visible, "Desktop Share overlay shows Copy Link, X, Facebook and Email")
	if OS.get_name() == "macOS":
		_expect(ClassDB.class_exists("MacShareSheet"), "macOS loads the MacShareSheet GDExtension")
		_expect(title.share_screen.mac_share_button.visible, "macOS Share overlay shows Mac Share Menu")
		var sheet = ClassDB.instantiate("MacShareSheet")
		_expect(sheet != null and sheet.has_method("share"), "MacShareSheet exposes share()")
	else:
		_expect(not title.share_screen.mac_share_button.visible, "Non-macOS hides Mac Share Menu")

	# Copy Link updates feedback text.
	title.share_screen.copy_button.pressed.emit()
	await _frames(2)
	_expect(title.share_screen.status_label.text == "Link copied!", "Copy Link confirms the link was copied")

	# Back returns to the title screen cleanly.
	title.share_screen.back_button.pressed.emit()
	await _frames(2)
	_expect(title.title_screen.visible and not title.share_screen.visible, "Back closes the Share overlay and restores the title screen")

	_stop_audio(root)
	OS.delay_msec(150)
	print("PASS: platform-aware Share routing, desktop Share overlay, macOS native share extension, and layout." if failures.is_empty() else str(failures))
	quit(0 if failures.is_empty() else 1)


func _stop_audio(node: Node) -> void:
	for child in node.get_children():
		_stop_audio(child)
	if node is AudioStreamPlayer:
		node.stop()
		node.stream = null
