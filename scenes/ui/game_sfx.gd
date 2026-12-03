extends Node

const CLIPS := {
	"health_flask": {"path": "res://assets/audio/sfx/health_flask.wav", "volume_db": -2.0},
	"speed_potion": {"path": "res://assets/audio/sfx/speed_potion.wav", "volume_db": -2.0},
	"player_hit": {"path": "res://assets/audio/sfx/player_hit.wav", "volume_db": -1.0},
	"player_death": {"path": "res://assets/audio/sfx/player_death.wav", "volume_db": 1.0},
	"level_complete": {"path": "res://assets/audio/sfx/level_complete.wav", "volume_db": -1.0},
}

var _players: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for key: String in CLIPS:
		var spec: Dictionary = CLIPS[key]
		var player := AudioStreamPlayer.new()
		player.name = key.to_pascal_case()
		player.bus = "SFX"
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		player.stream = load(spec.path)
		player.volume_db = spec.volume_db
		add_child(player)
		_players[key] = player


func player_for(key: String) -> AudioStreamPlayer:
	return _players.get(key) as AudioStreamPlayer


func play_sound(key: String) -> void:
	var player := player_for(key)
	if player == null or player.stream == null:
		return
	player.stop()
	player.play()


func stop_all() -> void:
	for player: AudioStreamPlayer in _players.values():
		player.stop()


func play_heal() -> void:
	play_sound("health_flask")


func play_speed_potion() -> void:
	play_sound("speed_potion")


func play_player_hit() -> void:
	play_sound("player_hit")


func play_death() -> void:
	var music := get_node_or_null("/root/GameMusic")
	if music != null and music.has_method("duck"):
		music.duck(1.35)
	play_sound("player_death")


func play_level_complete() -> void:
	play_sound("level_complete")
