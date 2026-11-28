extends RefCounted

const WIDTH := 5760
const HEIGHT := 352
const FLOOR_Y := 280
const TIME_LIMIT := 120.0
const START := Vector2(48, FLOOR_Y)
const EXIT := Vector2(5632, FLOOR_Y)
const GATE_GUARD := "BronzeBullPalace"

const SECTIONS := [
	{"x": 0, "name": "Cretan Foothills"},
	{"x": 960, "name": "North Portico"},
	{"x": 1920, "name": "Bull Court"},
	{"x": 2880, "name": "Grand Staircase"},
	{"x": 3840, "name": "Fresco Terrace"},
	{"x": 4800, "name": "Palace of Knossos"},
]

const PLATFORMS := [
	Rect2(512, 264, 128, 16),
	Rect2(640, 248, 320, 32),
	Rect2(960, 232, 368, 48),
	Rect2(1328, 248, 80, 32),
	Rect2(1408, 264, 80, 16),
	Rect2(1744, 264, 128, 16),
	Rect2(1872, 248, 416, 32),
	Rect2(2288, 264, 128, 16),
	Rect2(2560, 264, 112, 16),
	Rect2(2672, 248, 320, 32),
	Rect2(2992, 232, 112, 48),
	Rect2(3104, 216, 144, 64),
	Rect2(3248, 200, 112, 80),
	Rect2(3360, 184, 448, 96),
	Rect2(3808, 216, 128, 64),
	Rect2(3936, 248, 112, 32),
	Rect2(4048, 264, 80, 16),
	Rect2(4384, 264, 96, 16),
	Rect2(4480, 248, 320, 32),
	Rect2(4800, 264, 208, 16),
]

const PITS := [
	{"name": "FoothillSpikes", "position": Vector2(384, 280), "width": 36.0, "depth": 22.0},
	{"name": "PorticoSpikes", "position": Vector2(1552, 280), "width": 40.0, "depth": 24.0},
	{"name": "CourtSpikes", "position": Vector2(2464, 280), "width": 36.0, "depth": 24.0},
	{"name": "FrescoSpikes", "position": Vector2(4208, 280), "width": 44.0, "depth": 24.0},
	{"name": "PalaceSpikes", "position": Vector2(5120, 280), "width": 40.0, "depth": 24.0},
]

const ENEMIES := [
	{"name": "RaiderFoothills", "kind": "raider", "position": Vector2(220, 280), "patrol": Vector2(152, 288)},
	{"name": "TelchineApproach", "kind": "telchine", "position": Vector2(576, 264), "patrol": Vector2(528, 624)},
	{"name": "BronzeBullNorth", "kind": "bronze_bull", "position": Vector2(808, 248), "patrol": Vector2(672, 924)},
	{"name": "PeltastPortico", "kind": "peltast", "position": Vector2(1256, 232), "patrol": Vector2(1216, 1304)},
	{"name": "PeltastPottery", "kind": "peltast", "position": Vector2(1668, 280), "patrol": Vector2(1624, 1720)},
	{"name": "TelchineLowerCourt", "kind": "telchine", "position": Vector2(1808, 264), "patrol": Vector2(1760, 1848)},
	{"name": "BronzeBullCourt", "kind": "bronze_bull", "position": Vector2(2072, 248), "patrol": Vector2(1908, 2252)},
	{"name": "PeltastWestStairs", "kind": "peltast", "position": Vector2(2616, 264), "patrol": Vector2(2576, 2656)},
	{"name": "RaiderStairhead", "kind": "raider", "position": Vector2(3048, 232), "patrol": Vector2(3008, 3088)},
	{"name": "PeltastUpperCourt", "kind": "peltast", "position": Vector2(3176, 216), "patrol": Vector2(3120, 3232)},
	{"name": "BronzeBullUpperCourt", "kind": "bronze_bull", "position": Vector2(3592, 184), "patrol": Vector2(3400, 3768)},
	{"name": "TelchineDescent", "kind": "telchine", "position": Vector2(3872, 216), "patrol": Vector2(3824, 3920)},
	{"name": "RaiderFresco", "kind": "raider", "position": Vector2(4312, 280), "patrol": Vector2(4276, 4368)},
	{"name": "PeltastFresco", "kind": "peltast", "position": Vector2(4712, 248), "patrol": Vector2(4664, 4784)},
	{"name": "TelchinePalaceRoad", "kind": "telchine", "position": Vector2(4928, 264), "patrol": Vector2(4856, 4984)},
	{"name": "RaiderLabyrinthRoad", "kind": "raider", "position": Vector2(5232, 280), "patrol": Vector2(5184, 5280)},
	{"name": GATE_GUARD, "kind": "bronze_bull", "position": Vector2(5416, 280), "patrol": Vector2(5320, 5520)},
]

const FLASKS := [
	{"name": "HealthFlaskStairhead", "position": Vector2(3296, 200)},
	{"name": "HealthFlaskPalace", "position": Vector2(5056, 280)},
]

const TimingObstacle := preload("res://scenes/objects/timing_obstacle.gd")
const KILNS := [
	{"name": "PorticoFireJets", "kind": TimingObstacle.Kind.KILN,
		"position": Vector2(1056, 232), "width": 80.0, "durations": Vector3(2.4, 0.9, 1.7)},
	{"name": "StaircaseFireJets", "kind": TimingObstacle.Kind.KILN,
		"position": Vector2(2784, 248), "width": 88.0, "durations": Vector3(2.2, 0.85, 1.9)},
	{"name": "FrescoFireJets", "kind": TimingObstacle.Kind.KILN,
		"position": Vector2(4528, 248), "width": 80.0, "durations": Vector3(2.0, 0.8, 2.1)},
]

const TIPS := [
	{"x": 296, "end": 384, "text": "Jump the spikes. If you fall in, jump out."},
	{"x": 660, "end": 740, "text": "Jump a Bronze Bull's charge, then strike during recovery."},
	{"x": 972, "end": 1056, "text": "Embers warn of fire jets. Cross after the flames die down."},
]


static func surface_at(x: float) -> float:
	for platform: Rect2 in PLATFORMS:
		if x >= platform.position.x and x < platform.end.x:
			return platform.position.y
	for pit: Dictionary in PITS:
		if x >= pit.position.x and x < pit.position.x + pit.width:
			return FLOOR_Y + pit.depth
	return FLOOR_Y


static func terrain() -> Array[Rect2]:
	var pieces: Array[Rect2] = []
	var cursor := 0.0
	for pit: Dictionary in PITS:
		pieces.append(Rect2(cursor, FLOOR_Y, pit.position.x - cursor, HEIGHT - FLOOR_Y))
		var bottom: float = FLOOR_Y + pit.depth
		pieces.append(Rect2(pit.position.x, bottom, pit.width, HEIGHT - bottom))
		cursor = pit.position.x + pit.width
	pieces.append(Rect2(cursor, FLOOR_Y, WIDTH - cursor, HEIGHT - FLOOR_Y))
	pieces.append_array(PLATFORMS)
	return pieces
