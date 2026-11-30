extends RefCounted
## Texturas procedurales de 32x32 con tramado, para el aspecto PS1.
## Siempre las mismas: usan un generador con semilla fija.

const SIZE := 32

static func _noise_image(base: Color, variation: float, seed_value: int, streak: bool = false) -> Image:
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for y in SIZE:
		for x in SIZE:
			var k := rng.randf_range(-variation, variation)
			if streak:
				k += 0.5 * variation * sin(float(x) * 0.9)
			var c := Color(clampf(base.r + k, 0, 1), clampf(base.g + k, 0, 1), clampf(base.b + k, 0, 1), 1.0)
			# posterizado a 5 bits por canal, como el hardware de la epoca
			c = Color(roundf(c.r * 31.0) / 31.0, roundf(c.g * 31.0) / 31.0, roundf(c.b * 31.0) / 31.0, 1.0)
			img.set_pixel(x, y, c)
	return img

static func _tex(img: Image) -> Texture2D:
	return ImageTexture.create_from_image(img)

static func ground(tint: Color) -> Texture2D:
	return _tex(_noise_image(Color(0.36, 0.5, 0.33) * tint, 0.07, 11))

static func dirt(tint: Color) -> Texture2D:
	return _tex(_noise_image(Color(0.5, 0.38, 0.26) * tint, 0.07, 12))

static func wood(_tint: Color) -> Texture2D:
	return _tex(_noise_image(Color(0.55, 0.38, 0.2), 0.08, 13, true))

static func stone(_tint: Color) -> Texture2D:
	return _tex(_noise_image(Color(0.5, 0.5, 0.55), 0.09, 14))

static func white(_tint: Color) -> Texture2D:
	return _tex(_noise_image(Color(0.92, 0.92, 0.9), 0.03, 15))

static func by_name(kind: String, tint: Color) -> Texture2D:
	match kind:
		"ground":
			return ground(tint)
		"dirt":
			return dirt(tint)
		"wood":
			return wood(tint)
		"stone":
			return stone(tint)
	return white(tint)
