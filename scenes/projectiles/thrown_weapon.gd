extends CharacterBody2D

const SPEED := 168.0
const LIFE := 1.4
# Three-pixel shaft clears Theseus's 36-pixel crouch but hits his 44-pixel stance.
const FLIGHT_HEIGHT := 40.0
const RELEASE_OFFSET := 22.0
const HITBOX_SIZE := Vector2(12, 3)
const HITBOX_CENTER_X := 12.0
const TIP_REACH := HITBOX_CENTER_X + HITBOX_SIZE.x * 0.5
const PLAYER_HALF_WIDTH := 7.0
# A foot can land on the rise as soon as the leading edge of the body reaches it.
const RISE_CLEARANCE := TIP_REACH + PLAYER_HALF_WIDTH * 2.0 + 1.0
const ART := preload("res://assets/art/projectiles/javelin.png")
# Ignore faint alpha specks outside the painted weapon; keep the source intact.
const ART_REGION := Rect2(66, 327, 2029, 77)
const ART_BOUNDS := Rect2(-26, -1.5, 44, 3)

var kind := "javelin"
var _travel_left := 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 3
	add_to_group("thrown_weapons")
	var shape_node := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = HITBOX_SIZE
	shape_node.position.x = HITBOX_CENTER_X
	shape_node.shape = shape
	add_child(shape_node)
	var sprite := Sprite2D.new()
	sprite.name = "JavelinArt"
	sprite.texture = ART
	sprite.region_enabled = true
	sprite.region_rect = ART_REGION
	sprite.region_filter_clip_enabled = true
	sprite.centered = false
	sprite.position = ART_BOUNDS.position
	sprite.scale = ART_BOUNDS.size / ART_REGION.size
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(sprite)


func launch(facing: int, weapon: String) -> void:
	kind = weapon
	velocity = Vector2(facing * SPEED, 0.0)
	rotation = 0.0 if facing > 0 else PI
	_travel_left = flight_limit(get_world_2d().direct_space_state, global_position, facing)


static func flight_limit(space: PhysicsDirectSpaceState2D, origin: Vector2, facing: int) -> float:
	# Stop short of ascending terrain so the leading hitbox cannot reach a
	# player whose crouch would overlap the shaft from the higher footing.
	var floor_line := origin + Vector2(0, FLIGHT_HEIGHT - 2.0)
	var start := floor_line - Vector2(facing * RELEASE_OFFSET, 0)
	var end := floor_line + Vector2(facing * (SPEED * LIFE + RISE_CLEARANCE), 0)
	var query := PhysicsRayQueryParameters2D.create(start, end, 1)
	query.hit_from_inside = true
	var rise := space.intersect_ray(query)
	if rise.is_empty():
		return SPEED * LIFE
	return clampf((rise.position.x - origin.x) * facing - RISE_CLEARANCE, 0.0, SPEED * LIFE)


func _physics_process(delta: float) -> void:
	if _travel_left <= 0.0:
		queue_free()
		return
	var step := minf(SPEED * delta, _travel_left)
	var collision := move_and_collide(velocity.normalized() * step)
	_travel_left -= step
	if collision != null:
		var body := collision.get_collider()
		if body != null and body.is_in_group("player") and body.has_method("hurt"):
			body.hurt(1)
		queue_free()
	elif _travel_left <= 0.0:
		queue_free()
