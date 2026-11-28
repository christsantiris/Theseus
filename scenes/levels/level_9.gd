extends "res://scenes/levels/level_1.gd"

const SPIKE_PIT := preload("res://scenes/objects/spike_pit.tscn")


func _ready() -> void:
	layout = preload("res://scenes/levels/level_9_layout.gd")
	level_number = 9
	next_level = "res://scenes/levels/level_10.tscn"
	objective = "Cross Knossos and defeat the Bronze Bull guarding the Labyrinth."
	completion_text = "The palace gate is open. The Labyrinth lies ahead."
	$Player/Camera2D.position.y = -24
	super()
	$World.decorate_exit(_gate, get_node(layout.GATE_GUARD))
	for definition: Dictionary in layout.PITS:
		var pit = SPIKE_PIT.instantiate()
		pit.name = definition.name
		pit.position = definition.position
		pit.pit_width = definition.width
		pit.pit_depth = definition.depth
		add_child(pit)


func _build_timing_obstacle() -> void:
	for definition: Dictionary in layout.KILNS:
		_add_timing_obstacle(definition)
