@tool
extends "res://scenes/levels/level_geometry.gd"

const Knossos := preload("res://scenes/levels/level_9_layout.gd")
const GROUNDING := preload("res://scenes/levels/scenery_grounding.gd")
const CONTINUOUS_LANDSCAPE := true
const PANORAMA_SHEETS := [preload("res://assets/art/backgrounds/knossos/cretan_valley.png")]
const PORTICO := preload("res://assets/art/backgrounds/knossos/palace_portico.png")
const OLIVES := preload("res://assets/art/backgrounds/level_1/olive_grove.png")
const WALL := preload("res://assets/art/backgrounds/level_4/terrace_wall.png")
const MASONRY := preload("res://assets/art/backgrounds/level_4/mountain_stone.png")
const LANDSCAPE_HEIGHT := 304.0
const MATERIAL_DENSITY := 16.0

var backdrop: Node2D
var midground: Node2D


func _ready() -> void:
	for rectangle: Rect2 in Knossos.terrain():
		_make_solid("Terrace%d" % get_child_count(), rectangle)
	_make_solid("LeftBoundary", Rect2(-16, -128, 16, 512))
	_make_solid("RightBoundary", Rect2(Knossos.WIDTH, -128, 16, 512))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	process_priority = 10
	_build_landscape()
	_sync_backdrop()


func _build_landscape() -> void:
	backdrop = Node2D.new()
	backdrop.name = "CretanBackdrop"
	backdrop.z_index = -3
	add_child(backdrop)
	var landscape := Sprite2D.new()
	landscape.name = "ContinuousLandscape"
	landscape.texture = PANORAMA_SHEETS[0]
	landscape.centered = false
	landscape.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	landscape.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	landscape.scale = Vector2.ONE * LANDSCAPE_HEIGHT / landscape.texture.get_height()
	backdrop.add_child(landscape)

	midground = Node2D.new()
	midground.name = "MinoanLandmarks"
	midground.z_index = -2
	add_child(midground)
	for grove in [Vector2(136, 90), Vector2(1668, 90), Vector2(2352, 82), Vector2(4090, 49), Vector2(4900, 90)]:
		_landmark(OLIVES, grove.x, grove.y, "Olives")
	for wall in [Vector2(576, 38), Vector2(2616, 33), Vector2(3168, 42), Vector2(3872, 38), Vector2(4712, 42)]:
		_landmark(WALL, wall.x, wall.y, "LimestoneWall")
	for portico in [Vector2(820, 116), Vector2(2092, 128), Vector2(3584, 132), Vector2(4600, 104)]:
		_landmark(PORTICO, portico.x, portico.y, "PaintedPortico")


func _landmark(art: Texture2D, x: float, height: float, label: String) -> void:
	var sprite := Sprite2D.new()
	sprite.name = label + str(int(x))
	sprite.texture = art
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	GROUNDING.place(sprite, x, Knossos.surface_at(x), height)
	midground.add_child(sprite)


func _process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		_sync_backdrop()


func _sync_backdrop() -> void:
	if not is_instance_valid(backdrop):
		return
	var corner := Vector2.ZERO
	var camera := get_viewport().get_camera_2d()
	if camera != null and not Engine.is_editor_hint():
		var view := Vector2(get_window().content_scale_size) / camera.zoom
		corner = camera.get_screen_center_position() - view * 0.5
	backdrop.position = Vector2(corner.x * 0.895, corner.y * 0.75 - 48.0)


func decorate_exit(gate: Node2D, guard: Node) -> void:
	gate.self_modulate.a = 0.0
	var facade := Sprite2D.new()
	facade.name = "PalaceFacade"
	facade.texture = PORTICO
	facade.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	facade.z_index = -1
	facade.scale = Vector2.ONE * 0.14
	# The painted doorway lands at the top of the shared gate's entry stairs.
	facade.position.y = -16.0 - (713.0 - PORTICO.get_height() * 0.5) * facade.scale.y
	gate.add_child(facade)
	var grille := Node2D.new()
	grille.name = "BronzeGrille"
	gate.add_child(grille)
	for x in range(-8, 9, 4):
		var bar := Line2D.new()
		bar.width = 1.5
		bar.default_color = Color("ae804d")
		bar.points = PackedVector2Array([Vector2(x, -46), Vector2(x, -16)])
		grille.add_child(bar)
	guard.defeated.connect(func(_points: int) -> void: grille.hide())


func _draw() -> void:
	for rectangle: Rect2 in Knossos.terrain():
		draw_set_transform(rectangle.position, 0.0, Vector2.ONE / MATERIAL_DENSITY)
		draw_texture_rect(MASONRY, Rect2(Vector2.ZERO, rectangle.size * MATERIAL_DENSITY), true, Color(1.05, 1.0, 0.92))
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(rectangle.position, Vector2(rectangle.size.x, 3)), Color("dac49b"))
		draw_line(rectangle.position, Vector2(rectangle.end.x, rectangle.position.y), Color("f4e6c8"), 0.65)
