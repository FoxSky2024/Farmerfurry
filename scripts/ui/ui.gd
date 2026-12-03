extends Node
## Estilo de la interfaz: fuente pixelada (atlas generado por tools/gen_font.py),
## tema con bordes de pixel e iconos dibujados a mano como mapas de bits.

const FONT_S := "res://assets/fonts/pixel_s.fnt"
const FONT_M := "res://assets/fonts/pixel_m.fnt"
const FONT_L := "res://assets/fonts/pixel_l.fnt"
const INK := Color("ecece4")
const OUTLINE := Color(0.09, 0.09, 0.11)
const RED := Color("c0392b")

# Iconos 8x8. Leyenda: . vacio, r rojo, d rojo oscuro, y amarillo, o ocre, b marron,
# w blanco, g gris, k negro, l verde, c calido (llama), n gris oscuro
const ICONS := {
	"heart": ["........", ".rr..rr.", "rwrrrrrr", "rrrrrrrr", ".rrrrrr.", "..rrrr..", "...rr...", "........"],
	"heart_empty": ["........", ".nn..nn.", "nnnnnnnn", "nnnnnnnn", ".nnnnnn.", "..nnnn..", "...nn...", "........"],
	"coin": ["..yyyy..", ".yoooyy.", "yoyyyoyy", "yoyoyoyy", "yoyyyoyy", "yoyoyoyy", ".yoooy..", "..yyyy.."],
	"backpack": ["..oooo..", ".bbbbbb.", "bbbbbbbb", "bwbbbbwb", "bbyyybbb", "bbyoybbb", "bbbbbbbb", ".bbbbbb."],
	"seed": ["........", "...ll...", "..lll...", "...l.l..", "..byyb..", ".byyyyb.", "..bbbb..", "........"],
	"lantern": ["...gg...", "..g..g..", ".gccccg.", ".gcyycg.", ".gcyycg.", ".gccccg.", "..gggg..", "........"],
	"post": ["..yyy...", ".yyyyy..", "..yyy...", "...b....", "...b....", "...b....", "...b....", "..bbb..."],
	"shell": ["........", "..rrrr..", ".rrrrrr.", ".rrrrrr.", ".rrrrrr.", ".yyyyyy.", ".yyyyyy.", ".oooooo."],
	"shell_empty": ["........", "..nnnn..", ".n....n.", ".n....n.", ".n....n.", ".n....n.", ".n....n.", ".nnnnnn."],
	"shield": ["wwwwwwww", "wuuuuuuw", "wuuuuuuw", "wuuuuuuw", ".wuuuuw.", "..wuuw..", "...ww...", "........"],
	"fire": ["...c....", "...cc...", "..ccyc..", ".ccyycc.", ".cyyyyc.", ".cyyyyc.", "..cyyc..", "...cc..."],
	"hand": ["..w.w...", "..w.w.w.", ".wwwwww.", ".wwwwww.", ".wwwwww.", "..wwww..", "..wwww..", "........"],
}
const CROP_ICONS := {
	"wheat": ["..y..y..", ".y.yy.y.", "..yyyy..", ".y.yy.y.", "..yyyy..", "...bb...", "...bb...", "...bb..."],
	"carrot": ["..l.l...", "...ll...", "..cccc..", "..cccc..", "...cc...", "...cc...", "....c...", "........"],
	"potato": ["........", "..bbbb..", ".bbobbb.", "bbbbbbob", "bobbbbbb", ".bbbobb.", "..bbbb..", "........"],
	"pumpkin": ["....l...", "..cclcc.", ".cccccc.", "cccccccc", "cccccccc", "cccccccc", ".cccccc.", "..cccc.."],
	"beet": ["..l.l.l.", "...lll..", "..rrrr..", ".rrrrrr.", ".rrrrrr.", "..rrrr..", "...rr...", "....r..."],
	"corn": ["...yy...", "..yyyy..", "..yoyy..", "..yyyy..", "..yoyy..", ".lyyyyl.", ".l.yy.l.", "...ll..."],
	"hoe": ["......bb", ".....bb.", "....bb..", "...bb...", "..bb....", ".ggg....", "gggg....", "........"],
	"drop": ["...uu...", "...uu...", "..uuuu..", ".uuwuuu.", ".uuuuuu.", ".uuuuuu.", "..uuuu..", "........"],
	"chest": ["........", ".bbbbbb.", "bbbbbbbb", "oooyyooo", "bbbyybbb", "bbbbbbbb", "bbbbbbbb", "........"],
}
const MENU_ICONS := {
	"play": ["........", ".ww.....", ".www....", ".wwww...", ".wwwww..", ".wwww...", ".www....", ".ww....."],
	"new": ["...ww...", "...ww...", "...ww...", "wwwwwwww", "wwwwwwww", "...ww...", "...ww...", "...ww..."],
	"tv": ["..w..w..", "...ww...", "gggggggg", "g.nnnn.g", "g.nlln.g", "g.nnnn.g", "gggggggg", "..g..g.."],
	"tv_off": ["..w..w..", "...ww...", "gggggggg", "g.nnnn.g", "g.nnnn.g", "g.nnnn.g", "gggggggg", "..g..g.."],
	"upgrade": ["...ww...", "..wwww..", ".wwwwww.", "wwwwwwww", "..wwww..", "..wwww..", "..wwww..", "........"],
	"home": ["...rr...", "..rrrr..", ".rrrrrr.", "rrrrrrrr", ".wwbbww.", ".wwbbww.", ".wwbbww.", "........"],
	"gear": ["...ww...", ".w.ww.w.", "..wwww..", "ww.ww.ww", "ww.ww.ww", "..wwww..", ".w.ww.w.", "...ww..."],
	"close": ["w......w", ".w....w.", "..w..w..", "...ww...", "...ww...", "..w..w..", ".w....w.", "w......w"],
}
const GUN_ICON := {
	"gun": ["........", "........", "........", "bbgggggg", "bbgggggg", ".bbk.....", "..bk....", "........"],
}
const TOOL_ICONS := {
	"sickle": ["..ggg...", ".g...g..", "g.....g.", "......g.", "..b..g..", "...bg...", "....b...", "...b...."],
	"pickaxe": ["..gggg..", ".g..b.g.", "g...b..g", "....b...", "....b...", "....b...", "....b...", "....b..."],
	"rod": ["......b.", ".....b.b", "....b..b", "...b...b", "..b....y", ".b......", "b.......", "b......."],
	"axe": ["...ggg..", "..gggg..", "..ggbg..", "...gb...", "...b....", "...b....", "...b....", "...b...."],
}
const ITEM_ICONS := {
	"herb": ["........", "...l....", "..lll.l.", ".l.l.l..", "..lll...", "...l....", "...l....", "........"],
	"stone": ["........", "........", "..gggg..", ".gggwgg.", "gggggggg", "gggggggg", ".gggggg.", "........"],
	"wood": ["........", ".bbbbbb.", "bobbbbbb", "boobbbbb", "bobbbbbb", ".bbbbbb.", "........", "........"],
	"hive": ["...oo...", "..oooo..", ".yyyyyy.", "yyyyyyyy", "yykkkkyy", "yyyyyyyy", ".yyyyyy.", ".b....b."],
	"fish": ["........", "...uuuu.", ".uuuuuu.", "uuwuuuu.", ".uuuuuu.", "...uuuu.", "......u.", "........"],
	"honey": ["..wwww..", "..bbbb..", ".oooooo.", "oyyyyyyo", "oyywwyyo", "oyyyyyyo", ".oyyyyo.", "..oooo.."],
	"bag": ["..bbbb..", ".bbbbbb.", "bbbbbbbb", "bwbbbbwb", "bbyyybbb", "bbyoybbb", "bbbbbbbb", ".bbbbbb."],
}
const PALETTE := {
	"r": Color("d8402e"), "d": Color("8f2a20"), "y": Color("f2c94c"), "o": Color("b8862b"),
	"b": Color("b07a45"), "w": Color("ecece4"), "g": Color("8c8c94"), "k": Color("1a1a20"),
	"l": Color("6fbf4a"), "n": Color("3a3a44"), "c": Color("e8873a"), "u": Color("4aa3e8"),
}

var theme: Theme
var _fonts := {}
var _icons := {}

func _ready() -> void:
	theme = _make_theme()
	get_tree().root.theme = theme
	# Red de seguridad: todo texto nuevo sale en fuente pixelada aunque se olvide llamar a style().
	get_tree().node_added.connect(_on_node_added)

func _on_node_added(n: Node) -> void:
	if (n is Label or n is Button or n is LineEdit) and not n.has_theme_font_override("font"):
		(n as Control).add_theme_font_override("font", font("s"))

func font(size_key: String = "s") -> Font:
	if not _fonts.has(size_key):
		var path := FONT_S if size_key == "s" else (FONT_M if size_key == "m" else FONT_L)
		# En el APK solo existe el recurso importado: load() funciona, load_bitmap_font() no.
		var f: FontFile = (load(path) as FontFile).duplicate()
		f.allow_system_fallback = false   # nunca una letra de sistema: solo la pixelada
		_fonts[size_key] = f
	return _fonts[size_key]

## Letra mas cercana a un tamano en pixeles: s (22 px), m (33 px) o l (66 px).
func key_for_size(px: int) -> String:
	return "s" if px <= 26 else ("m" if px <= 44 else "l")

## Aplica la fuente pixelada a un Label/Button segun el tamano pedido.
func style(c: Control, px: int = 22, color: Color = INK, outline := 0) -> void:
	var key := key_for_size(px)
	c.add_theme_font_override("font", font(key))
	c.add_theme_font_size_override("font_size", 22 if key == "s" else (33 if key == "m" else 66))
	c.add_theme_color_override("font_color", color)
	if outline > 0:
		c.add_theme_color_override("font_outline_color", OUTLINE)
		c.add_theme_constant_override("outline_size", outline)

## Textura nitida del icono (8x8 ampliado por factor entero).
func icon(name: String, factor := 3, mono := false, tint: Color = INK) -> Texture2D:
	var key := "%s@%d@%s" % [name, factor, tint.to_html() if mono else ""]
	if _icons.has(key):
		return _icons[key]
	var rows: Array = ICONS[name] if ICONS.has(name) else (CROP_ICONS[name] if CROP_ICONS.has(name) else (MENU_ICONS[name] if MENU_ICONS.has(name) else (TOOL_ICONS[name] if TOOL_ICONS.has(name) else (ITEM_ICONS[name] if ITEM_ICONS.has(name) else GUN_ICON[name]))))
	var img := Image.create(8 * factor, 8 * factor, false, Image.FORMAT_RGBA8)
	for y in 8:
		for x in 8:
			var ch: String = rows[y][x]
			if ch == ".":
				continue
			var col: Color = tint if mono else PALETTE[ch]
			for dy in factor:
				for dx in factor:
					img.set_pixel(x * factor + dx, y * factor + dy, col)
	var tex := ImageTexture.create_from_image(img)
	_icons[key] = tex
	return tex

## Icono monocromatico (una sola tinta), sin estirar: ocupa justo 8 x 8 pixeles ampliados.
func icon_rect_mono(name: String, factor := 3, tint: Color = INK) -> TextureRect:
	return icon_rect(name, factor, true, tint)

func icon_rect(name: String, factor := 3, mono := false, tint: Color = INK) -> TextureRect:
	var r := TextureRect.new()
	r.texture = icon(name, factor, mono, tint)
	r.expand_mode = TextureRect.EXPAND_KEEP_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP
	r.custom_minimum_size = Vector2(8 * factor, 8 * factor)
	r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.size = Vector2(8 * factor, 8 * factor)
	return r

func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(3)
	s.set_corner_radius_all(0)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s

func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font("s")
	t.default_font_size = 22
	t.set_stylebox("normal", "Button", _box(Color(0.12, 0.12, 0.15, 0.92), Color("8f2a20")))
	t.set_stylebox("hover", "Button", _box(Color(0.18, 0.16, 0.18, 0.95), RED))
	t.set_stylebox("pressed", "Button", _box(Color(0.30, 0.12, 0.10, 0.98), Color("f2c94c")))
	t.set_stylebox("disabled", "Button", _box(Color(0.1, 0.1, 0.12, 0.7), Color(0.25, 0.25, 0.3)))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", INK)
	t.set_color("font_pressed_color", "Button", Color("f2c94c"))
	t.set_color("font_disabled_color", "Button", Color(0.45, 0.45, 0.5))
	t.set_color("font_color", "Label", INK)
	t.set_stylebox("panel", "PanelContainer", _box(Color(0.08, 0.08, 0.1, 0.9), Color("8f2a20")))
	return t
