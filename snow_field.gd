extends Control
## Animated black-and-white snowfall for the Rustaccordion home screen.
## Flakes drift down, land on the cave floor and slowly build up into drifts.

const FLAKE_COUNT := 190
const COLUMNS := 64
const BASE_SNOW := 8.0
const MAX_SNOW := 58.0
const SETTLE_AMOUNT := 0.7

var _flakes: Array[Dictionary] = []
var _snow: PackedFloat32Array = PackedFloat32Array()
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_on_resized)
	_build_drifts()
	_spawn_flakes()
	set_process(true)


func _on_resized() -> void:
	var old_size := _snow.size()
	_snow.resize(COLUMNS)
	if old_size == 0:
		_build_drifts()
	for i in _flakes.size():
		var flake: Dictionary = _flakes[i]
		var point: Vector2 = flake["point"]
		point.x = clampf(point.x, -20.0, size.x + 20.0)
		flake["point"] = point
		_flakes[i] = flake


func _build_drifts() -> void:
	_snow.resize(COLUMNS)
	for i in COLUMNS:
		var u := float(i) / float(maxi(COLUMNS - 1, 1))
		var mound := 9.0
		mound += 7.0 * (0.5 + 0.5 * sin(u * PI * 3.1 + 0.6))
		mound += 4.0 * (0.5 + 0.5 * sin(u * PI * 7.3 + 2.1))
		_snow[i] = mound + randf_range(0.0, 2.0)


func _spawn_flakes() -> void:
	_flakes.clear()
	var width := maxf(size.x, 1280.0)
	var height := maxf(size.y, 720.0)
	for i in FLAKE_COUNT:
		_flakes.append({
			"point": Vector2(randf_range(-20.0, width + 20.0), randf_range(-height, height)),
			"fall": randf_range(16.0, 74.0),
			"drift": randf_range(-9.0, 14.0),
			"radius": randf_range(0.65, 2.4),
			"alpha": randf_range(0.3, 0.95),
			"phase": randf_range(0.0, TAU),
			"sway": randf_range(3.0, 13.0),
		})


func _process(delta: float) -> void:
	_time += delta
	var width := size.x
	var floor_line := size.y - BASE_SNOW

	for i in _flakes.size():
		var flake: Dictionary = _flakes[i]
		var point: Vector2 = flake["point"]
		point.y += float(flake["fall"]) * delta
		point.x += (float(flake["drift"]) + sin(_time * 1.25 + float(flake["phase"])) * float(flake["sway"])) * delta

		if point.x < -24.0:
			point.x = width + 24.0
		elif point.x > width + 24.0:
			point.x = -24.0

		var ground := floor_line - _snow_height_at(point.x)
		if point.y >= ground:
			_settle(point.x)
			point = Vector2(randf_range(0.0, width), randf_range(-36.0, -3.0))

		flake["point"] = point
		_flakes[i] = flake

	queue_redraw()


func _snow_height_at(x: float) -> float:
	if _snow.size() == 0 or size.x <= 0.0:
		return 0.0
	var column := clampi(int(x / size.x * float(COLUMNS)), 0, COLUMNS - 1)
	return _snow[column]


func _settle(x: float) -> void:
	if _snow.size() == 0 or size.x <= 0.0:
		return
	var column := clampi(int(x / size.x * float(COLUMNS)), 0, COLUMNS - 1)
	_snow[column] = minf(_snow[column] + SETTLE_AMOUNT, MAX_SNOW)
	if column > 0:
		_snow[column - 1] = minf(_snow[column - 1] + SETTLE_AMOUNT * 0.4, MAX_SNOW)
	if column < COLUMNS - 1:
		_snow[column + 1] = minf(_snow[column + 1] + SETTLE_AMOUNT * 0.4, MAX_SNOW)


func _draw() -> void:
	# Falling snow, with a soft halo around the larger flakes.
	for flake in _flakes:
		var point: Vector2 = flake["point"]
		var radius := float(flake["radius"])
		var alpha := float(flake["alpha"])
		draw_circle(point, radius * 2.6, Color(0.94, 0.96, 0.97, alpha * 0.14))
		draw_circle(point, radius, Color(0.97, 0.98, 0.99, alpha))

	# Snow that has collected on the cave floor, smoothed between columns.
	if _snow.size() == 0:
		return
	var body := PackedVector2Array()
	var crest := PackedVector2Array()
	body.append(Vector2(0.0, size.y))
	var steps := 5
	for i in COLUMNS - 1:
		var h0 := _snow[clampi(i - 1, 0, COLUMNS - 1)]
		var h1 := _snow[i]
		var h2 := _snow[i + 1]
		var h3 := _snow[clampi(i + 2, 0, COLUMNS - 1)]
		for s in steps:
			var t := float(s) / float(steps)
			var height := _catmull_rom(h0, h1, h2, h3, t)
			var x := (float(i) + t) / float(COLUMNS - 1) * size.x
			var y := size.y - BASE_SNOW - clampf(height, 0.0, MAX_SNOW)
			var point := Vector2(x, y)
			body.append(point)
			crest.append(point)
	var end_point := Vector2(size.x, size.y - BASE_SNOW - _snow[COLUMNS - 1])
	body.append(end_point)
	crest.append(end_point)
	body.append(Vector2(size.x, size.y))

	draw_colored_polygon(body, Color(0.89, 0.915, 0.93, 0.97))
	draw_polyline(crest, Color(0.99, 0.995, 1.0, 0.92), 2.0, true)


func _catmull_rom(p0: float, p1: float, p2: float, p3: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
