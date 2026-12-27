extends SceneTree
## Offline only. Run from the project root with --headless --script res://tools/night_maps.gd.

func _initialize() -> void:
	var lens := Image.create(256, 256, false, Image.FORMAT_L8)
	var water := Image.create(512, 512, false, Image.FORMAT_L8)
	var noise := FastNoiseLite.new()
	noise.seed = 817
	noise.frequency = 0.014
	noise.fractal_octaves = 5
	for y in 256:
		for x in 256:
			var uv := (Vector2(x, y) - Vector2(127.5, 127.5)) / 128.0
			var r := uv.length() * (1.0 + 0.012 * sin(uv.angle() * 7.0))
			var beam := (0.53 + 0.47 * exp(-30.0 * r * r)) * (1.0 - smoothstep(0.22, 0.98, r))
			lens.set_pixel(x, y, Color(beam, beam, beam))
	for y in 512:
		for x in 512:
			var value := clampf(0.5 + noise.get_noise_2d(x, y) * 0.95, 0.0, 1.0)
			water.set_pixel(x, y, Color(value, value, value))
	var a := lens.save_png("res://assets/textures/reflector.png")
	var b := water.save_png("res://assets/textures/ponding.png")
	var c := floor_occlusion().save_png("res://assets/textures/shop_contact.png")
	quit(0 if a == OK and b == OK and c == OK else 1)


func floor_occlusion() -> Image:
	# Footprints of the gondolas, drinks case and counter. No fixture lighting.
	var footprints: Array[Rect2] = [
		Rect2(-3.71, -2.29, 0.98, 3.92), Rect2(-1.56, -2.29, 0.98, 3.92),
		Rect2(0.61, -2.29, 0.98, 2.61), Rect2(-5.94, -2.145, 1.014, 3.75),
		Rect2(2.95, -3.175, 0.78, 3.67), Rect2(3.73, -0.285, 2.23, 0.78)
	]
	var mask := Image.create(512, 384, false, Image.FORMAT_L8)
	for y in 384:
		for x in 512:
			var p := Vector2(x - 256, y - 192) * (12.0 / 512.0)
			var border := minf(6.0 - absf(p.x), 4.5 - absf(p.y))
			var ao := lerpf(0.52, 1.0, smoothstep(0.0, 0.64, border))
			for rect in footprints:
				var d := p.distance_to(p.clamp(rect.position, rect.end))
				ao = minf(ao, 0.19 + 0.81 * (1.0 - exp(-6.0 * d)))
			mask.set_pixel(x, y, Color(ao, ao, ao))
	return mask
