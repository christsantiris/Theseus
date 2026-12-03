extends Node

const STREAM := preload("res://assets/audio/music/moonpub-ancient-greek-inspired-folk-621132.mp3")
# Level tracks load only when needed. "start" skips an intro: playback begins
# there and every loop returns there, leaving the source file untouched.
const LEVEL_TRACKS := {
	2: {"path": "res://assets/audio/music/u_98673jp944-santorini-breeze-470783.mp3", "start": 0.0},
	# The intro fades out by 20.5 s; the first drum hit lands at about 20.6 s.
	3: {"path": "res://assets/audio/music/alex-morgan-ancient-temple-mysterious-ethnic-music-587426.mp3", "start": 20.5},
	4: {"path": "res://assets/audio/music/IbnAl-Noor.mp3", "start": 0.0},
	5: {"path": "res://assets/audio/music/vadim_makes_sound-atlas-egypt-559404.mp3", "start": 0.0},
	# Skip the opening; the melody plays without a break, so start at 21 s.
	6: {"path": "res://assets/audio/music/sounovamusic-ancient-persian-music-460551.mp3", "start": 21.0},
	7: {"path": "res://assets/audio/music/vjgalaxy-ancient-persia-epic-soundtrack-03-532242.mp3", "start": 62.0},
	8: {"path": "res://assets/audio/music/openmindaudio-ancient-egypt-historical-epic-632173.mp3", "start": 0.0},
	9: {"path": "res://assets/audio/music/March_on_Olympos.mp3", "start": 0.0},
}
var _music: AudioStreamPlayer
var _active_path := ""
var _duck_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	_music.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_music)
	get_tree().scene_changed.connect(_on_scene_changed)
	_play_track(STREAM.resource_path)


func duck(hold_seconds: float = 1.35, duck_db: float = -26.0, recover_seconds: float = 0.6) -> void:
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	_music.volume_db = duck_db
	_duck_tween = create_tween()
	_duck_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_duck_tween.tween_interval(hold_seconds)
	_duck_tween.tween_property(_music, "volume_db", 0.0, recover_seconds)


func restore_volume() -> void:
	if _duck_tween != null and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_tween = null
	_music.volume_db = 0.0


func _on_scene_changed() -> void:
	var scene := get_tree().current_scene
	if scene == null or scene.name != "Hades":
		restore_volume()
	var level = scene.get("level_number") if scene != null else null
	if LEVEL_TRACKS.has(level):
		_play_track(LEVEL_TRACKS[level].path, LEVEL_TRACKS[level].start)
	else:
		_play_track(STREAM.resource_path)


func _play_track(path: String, start := 0.0) -> void:
	if path == _active_path:
		return
	# Keep a level's track playing through replays of that level.
	var source := load(path) as AudioStreamMP3
	var stream := source.duplicate() as AudioStreamMP3
	stream.loop = true
	stream.loop_offset = start
	_music.stream = stream
	_active_path = path
	_music.play(start)
