class_name GameHud
extends Node

signal drive_pressed
signal home_pressed
signal pause_pressed
signal resume_pressed
signal car_changed
signal map_changed
signal settings_changed
signal clicked
signal buy_pack(id: String)

const INK := Color("120a24")
const PLUM := Color("2a1650")
const PINK := Color("ff3d81")
const SUN := Color("ffb13d")
const CYAN := Color("4be3ff")
const PAPER := Color("fff3e0")
const MIST := Color("b9a9d6")

const TITLE_CODE := """shader_type canvas_item;
uniform vec3 top_color : source_color;
uniform vec3 shine_color : source_color;
uniform vec3 dark_color : source_color;
uniform vec3 base_color : source_color;
uniform float start_y = 40.0;
uniform float end_y = 180.0;
varying float local_y;
void vertex() {
	local_y = VERTEX.y;
}
void fragment() {
	float t = clamp((local_y - start_y) / (end_y - start_y), 0.0, 1.0);
	COLOR.rgb = t < 0.5 ? mix(top_color, shine_color, t * 2.0) : mix(dark_color, base_color, (t - 0.5) * 2.0);
}"""

# one instrument: nitro in the outer segments, speed in the inner arc
class Dial extends Control:
	var speed := 0.0
	var ratio := 0.0
	var nitro := 0.0
	var boosting := false

	func _draw() -> void:
		var center := size / 2.0
		var from := deg_to_rad(145.0)
		var sweep := deg_to_rad(250.0)
		draw_circle(center, 122.0, Color(0.07, 0.04, 0.14, 0.72))
		var count := 22
		for i in count:
			var a := from + sweep * i / count
			var on := float(i) / count < nitro
			var tint := Color("4be3ff") if on else Color(1, 1, 1, 0.12)
			if on and boosting:
				tint = Color.WHITE
			draw_arc(center, 108.0, a, a + sweep / count * 0.68, 4, tint, 15.0)
		draw_arc(center, 86.0, from, from + sweep, 40, Color(1, 1, 1, 0.12), 7.0)
		if ratio > 0.01:
			draw_arc(center, 86.0, from, from + sweep * clampf(ratio, 0.0, 1.0), 40, Color("ffb13d"), 7.0)
		var font := get_theme_default_font()
		draw_string(font, Vector2(0, center.y + 20), str(int(speed)), HORIZONTAL_ALIGNMENT_CENTER, size.x, 62, Color("fff3e0"))
		draw_string(font, Vector2(0, center.y + 50), "KM/H", HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color("b9a9d6"))
		draw_string(font, Vector2(0, center.y + 104), "NITRO", HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color("4be3ff"))

var save: SaveStore
var root: Control
var screens := {}
var current := ""
var top_inset := 0.0

var flash: ColorRect
var best_label: Label
var menu_coins: Label
var mission_label: Label
var score_label: Label
var combo_label: Label
var status_label: Label
var coin_label: Label
var count_label: Label
var pause_button: Button
var dial: Dial
var result_title: Label
var result_score: Label
var result_best: Label
var result_coins: Label
var result_stats: Label
var result_mission: Label

var preview: SubViewport
var preview_car: Node3D
var browsing := 0
var garage_from := "menu"
var garage_coins: Label
var garage_name: Label
var garage_note: Label
var garage_action: Button
var bars: Array[ProgressBar] = []
var maps_coins: Label
var map_buttons: Array[Button] = []
var retros_coins: Label
var retros_note: Label
var pack_buttons := {}
var setting_buttons := {}

static func commas(value: int) -> String:
	var text := str(value)
	var i := text.length() - 3
	while i > 0:
		text = text.insert(i, ",")
		i -= 3
	return text

func setup(store: SaveStore) -> void:
	save = store
	if OS.has_feature("mobile"):
		var window := DisplayServer.window_get_size()
		var safe := DisplayServer.get_display_safe_area()
		top_inset = safe.position.y * get_viewport().get_visible_rect().size.y / maxf(window.y, 1.0)
	_make_flash()
	var layer := CanvasLayer.new()
	add_child(layer)
	root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_make_menu()
	_make_drive()
	_make_pause()
	_make_results()
	_make_garage()
	_make_maps()
	_make_retros()
	_make_settings()

# ---------------------------------------------------------------- building blocks

func _box(fill: Color, edge := Color.TRANSPARENT, lean := 0.0, pad := 18.0) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(3 if edge.a > 0.0 else 0)
	box.set_corner_radius_all(8)
	box.set_content_margin_all(pad)
	box.skew = Vector2(lean, 0)
	box.anti_aliasing = true
	return box

func _make_theme() -> Theme:
	var theme := Theme.new()
	if ResourceLoader.exists("res://Russo_One.ttf"):
		theme.default_font = load("res://Russo_One.ttf")
	theme.default_font_size = 28
	theme.set_stylebox("normal", "Button", _box(Color(PLUM, 0.88), Color(CYAN, 0.7), 0.14))
	theme.set_stylebox("hover", "Button", _box(Color(PLUM.lightened(0.1), 0.95), CYAN, 0.14))
	theme.set_stylebox("pressed", "Button", _box(CYAN, CYAN, 0.14))
	theme.set_stylebox("disabled", "Button", _box(Color(PLUM, 0.5), Color(MIST, 0.25), 0.14))
	theme.set_color("font_color", "Button", PAPER)
	theme.set_color("font_hover_color", "Button", PAPER)
	theme.set_color("font_pressed_color", "Button", INK)
	theme.set_color("font_disabled_color", "Button", Color(MIST, 0.7))
	theme.set_stylebox("background", "ProgressBar", _box(Color(1, 1, 1, 0.1), Color.TRANSPARENT, 0.3, 0.0))
	theme.set_stylebox("fill", "ProgressBar", _box(SUN, Color.TRANSPARENT, 0.3, 0.0))
	return theme

func _page(title: String, fill: Color, gap := 16) -> VBoxContainer:
	var frame := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_content_margin_all(40)
	box.content_margin_top = 44 + top_inset
	box.content_margin_bottom = 56
	frame.add_theme_stylebox_override("panel", box)
	frame.mouse_filter = Control.MOUSE_FILTER_STOP if fill.a > 0.0 else Control.MOUSE_FILTER_IGNORE
	root.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", gap)
	frame.add_child(column)
	frame.hide()
	screens[title] = frame
	return column

func _text(parent: Node, text: String, size: int, color := PAPER) -> Label:
	var line := Label.new()
	line.text = text
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_font_size_override("font_size", size)
	line.add_theme_color_override("font_color", color)
	line.add_theme_color_override("font_shadow_color", Color(INK, 0.75))
	line.add_theme_constant_override("shadow_offset_y", maxi(2, int(size / 18.0)))
	line.add_theme_constant_override("shadow_offset_x", 0)
	parent.add_child(line)
	return line

func _button(parent: Node, text: String, action: Callable, primary := false) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(0, 118 if primary else 88)
	button.add_theme_font_size_override("font_size", 46 if primary else 30)
	if primary:
		button.add_theme_stylebox_override("normal", _box(SUN, Color.TRANSPARENT, 0.14))
		button.add_theme_stylebox_override("hover", _box(SUN.lightened(0.15), Color.TRANSPARENT, 0.14))
		button.add_theme_stylebox_override("pressed", _box(PINK, Color.TRANSPARENT, 0.14))
		for state: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			button.add_theme_color_override(state, INK)
	button.pressed.connect(func() -> void:
		clicked.emit()
		action.call())
	parent.add_child(button)
	return button

func _spacer(parent: Node, height := 0.0) -> void:
	var space := Control.new()
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	space.custom_minimum_size.y = height
	if height <= 0.0:
		space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(space)

func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 24)
	parent.add_child(row)
	return row

func _canvas_shader(code: String) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = code
	var material := ShaderMaterial.new()
	material.shader = shader
	return material

func go(title: String) -> void:
	current = title
	for key: String in screens:
		var screen: Control = screens[key]
		screen.visible = key == title or (title == "pause" and key == "drive")
	var target: Control = screens[title]
	target.modulate.a = 0.0
	create_tween().tween_property(target, "modulate:a", 1.0, 0.22)
	preview.render_target_update_mode = SubViewport.UPDATE_ALWAYS if title == "garage" else SubViewport.UPDATE_DISABLED

# ---------------------------------------------------------------- title

func _title_font(path: String) -> Font:
	if ResourceLoader.exists(path):
		return load(path)
	var font := FontVariation.new()   # slanted fallback until the font is added
	font.base_font = root.theme.default_font if root.theme.default_font else ThemeDB.fallback_font
	font.variation_transform = Transform2D(Vector2(1.0, 0.22), Vector2(0.0, 1.0), Vector2.ZERO)
	font.variation_embolden = 0.6
	return font

func _title_line(parent: Control, text: String, font: Font, size: int, at: Vector2, tilt: float, edge: Color, tones: Array) -> void:
	for front in 2:
		var line := Label.new()
		line.text = text
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		line.add_theme_font_override("font", font)
		line.add_theme_font_size_override("font_size", size)
		parent.add_child(line)
		line.position = at
		line.size = Vector2(640, size * 1.25)
		line.pivot_offset = line.size / 2.0
		line.rotation = tilt
		if front == 0:   # neon edge and drop shadow behind
			line.add_theme_color_override("font_color", edge)
			line.add_theme_color_override("font_outline_color", edge)
			line.add_theme_constant_override("outline_size", 18)
			line.add_theme_color_override("font_shadow_color", Color(INK, 0.8))
			line.add_theme_constant_override("shadow_offset_y", 10)
			line.add_theme_constant_override("shadow_outline_size", 22)
		else:   # chrome face on top
			var material := _canvas_shader(TITLE_CODE)
			var names := ["top_color", "shine_color", "dark_color", "base_color"]
			for i in 4:
				material.set_shader_parameter(names[i], Color(tones[i] as String))
			material.set_shader_parameter("start_y", size * 0.28)
			material.set_shader_parameter("end_y", size * 1.0)
			line.material = material

func _make_title(parent: Node) -> void:
	var box := Control.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size = Vector2(640, 370)
	parent.add_child(box)
	_title_line(box, "RETRO", _title_font("res://TitleBlock.ttf"), 190, Vector2(0, 0), 0.0, PINK, ["3a6dff", "ffffff", "5a1a6e", "ffb13d"])
	_title_line(box, "Race", _title_font("res://TitleScript.ttf"), 190, Vector2(70, 128), -0.10, INK, ["ff9ac2", "ffffff", "ff3d81", "ff77a8"])

# ---------------------------------------------------------------- screens

func _make_flash() -> void:
	var under := CanvasLayer.new()
	under.layer = -1   # above the 3D scene, below the text and buttons
	add_child(under)
	flash = ColorRect.new()
	flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	under.add_child(flash)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.hide()

func _make_menu() -> void:
	var page := _page("menu", Color.TRANSPARENT, 14)
	menu_coins = _text(page, "", 30, SUN)
	menu_coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_spacer(page, 10)
	_make_title(page)
	best_label = _text(page, "", 32, PAPER)
	_spacer(page)
	mission_label = _text(page, "", 26, PAPER)
	_text(page, "Drag to steer. Double-tap and hold, or hold a second finger, for nitro.", 22, PAPER)
	_button(page, "DRIVE", func() -> void: drive_pressed.emit(), true)
	var row := _row(page)
	var store := _button(row, "STORE", open_garage)
	var settings := _button(row, "SETTINGS", go.bind("settings"))
	for button: Button in [store, settings]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _make_drive() -> void:
	var page := _page("drive", Color.TRANSPARENT, 4)
	var top := _row(page)
	pause_button = _button(top, "II", func() -> void: pause_pressed.emit())
	pause_button.custom_minimum_size = Vector2(92, 84)
	coin_label = _text(top, "0", 34, SUN)
	coin_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_label = _text(page, "0", 104)
	combo_label = _text(page, "", 38, PINK)
	status_label = _text(page, "", 38, CYAN)
	_spacer(page)
	dial = Dial.new()
	dial.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dial.custom_minimum_size = Vector2(250, 250)
	dial.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	page.add_child(dial)
	count_label = _text(screens["drive"], "", 260, SUN)
	count_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER

func _make_pause() -> void:
	var page := _page("pause", Color(INK, 0.82), 20)
	_spacer(page)
	_text(page, "PAUSED", 92, PAPER)
	_spacer(page, 30)
	_button(page, "RESUME", func() -> void: resume_pressed.emit(), true)
	_button(page, "QUIT TO MENU", func() -> void: home_pressed.emit())
	_spacer(page)

func _make_results() -> void:
	var page := _page("results", Color(INK, 0.80), 14)
	_spacer(page)
	result_title = _text(page, "", 46, PINK)
	result_score = _text(page, "", 160, PAPER)
	result_best = _text(page, "", 36, SUN)
	_spacer(page, 14)
	result_stats = _text(page, "", 28, MIST)
	result_coins = _text(page, "", 36, SUN)
	result_mission = _text(page, "", 26, CYAN)
	_spacer(page)
	_button(page, "RACE AGAIN", func() -> void: drive_pressed.emit(), true)
	var row := _row(page)
	var store := _button(row, "STORE", open_garage)
	var home := _button(row, "MENU", func() -> void: home_pressed.emit())
	for button: Button in [store, home]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL

func _make_settings() -> void:
	var page := _page("settings", INK, 20)
	_text(page, "SETTINGS", 72)
	_spacer(page, 30)
	for key: String in ["music_on", "sfx_on", "vibration", "show_fps", "quality"]:
		setting_buttons[key] = _button(page, "", _toggle.bind(key))
	_make_sensitivity(page)
	_text(page, "Battery saver lowers the resolution to save power.", 22, MIST)
	_spacer(page)
	_button(page, "BACK", go.bind("menu"))
	refresh_settings()
	
func _make_sensitivity(page: VBoxContainer) -> void:
	var label := _text(page, "", 28)
	var show_value := func(value: float) -> void:
		label.text = "STEERING SENSITIVITY: %d%%" % roundi(value * 100.0)

	# a round handle, big enough for a thumb
	var dot := Gradient.new()
	dot.set_color(0, SUN)
	dot.set_color(1, Color(SUN, 0.0))
	dot.add_point(0.9, SUN)
	var handle := GradientTexture2D.new()
	handle.gradient = dot
	handle.width = 52
	handle.height = 52
	handle.fill = GradientTexture2D.FILL_RADIAL
	handle.fill_from = Vector2(0.5, 0.5)
	handle.fill_to = Vector2(1.0, 0.5)

	var slider := HSlider.new()
	slider.min_value = 0.4
	slider.max_value = 2.0
	slider.step = 0.05
	slider.value = save.sensitivity
	slider.custom_minimum_size.y = 64
	slider.focus_mode = Control.FOCUS_NONE
	for icon: String in ["grabber", "grabber_highlight"]:
		slider.add_theme_icon_override(icon, handle)
	slider.add_theme_stylebox_override("slider", _box(Color(MIST, 0.25), Color.TRANSPARENT, 0.0, 6.0))
	for area: String in ["grabber_area", "grabber_area_highlight"]:
		slider.add_theme_stylebox_override(area, _box(CYAN, Color.TRANSPARENT, 0.0, 6.0))
	slider.value_changed.connect(func(value: float) -> void:
		save.sensitivity = value
		show_value.call(value))
	slider.drag_ended.connect(func(_changed: bool) -> void: save.write())
	page.add_child(slider)
	show_value.call(save.sensitivity)

func _toggle(key: String) -> void:
	if key == "quality":
		save.quality = 1 - save.quality
	else:
		save.set(key, not save.get(key))
	save.write()
	refresh_settings()
	settings_changed.emit()

func refresh_settings() -> void:
	var titles := {"music_on": "MUSIC", "sfx_on": "SOUND EFFECTS", "vibration": "VIBRATION", "show_fps": "SHOW FPS"}
	for key: String in titles:
		var button: Button = setting_buttons[key]
		button.text = "%s: %s" % [titles[key], "ON" if save.get(key) else "OFF"]
	var graphics: Button = setting_buttons["quality"]
	graphics.text = "GRAPHICS: %s" % ("HIGH" if save.quality == 1 else "BATTERY SAVER")

# ---------------------------------------------------------------- store

# heading, coin count and the three tabs; returns the coin label
func _store_top(page: VBoxContainer, active: int) -> Label:
	var row := _row(page)
	var heading := _text(row, "STORE", 46)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var coins := _text(row, "", 30, SUN)
	coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	coins.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tabs := _row(page)
	var titles := ["VEHICLES", "MAPS", "RETROS"]
	var actions: Array[Callable] = [_show_vehicles, _show_maps, _show_retros]
	for i in 3:
		var tab := _button(tabs, titles[i], actions[i])
		tab.custom_minimum_size.y = 76
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_theme_font_size_override("font_size", 25)
		if i == active:
			tab.add_theme_stylebox_override("normal", _box(CYAN, Color.TRANSPARENT, 0.14))
			tab.add_theme_stylebox_override("hover", _box(CYAN, Color.TRANSPARENT, 0.14))
			tab.add_theme_color_override("font_color", INK)
			tab.add_theme_color_override("font_hover_color", INK)
	return coins

func _show_vehicles() -> void:
	browse(browsing)
	go("garage")

func _show_maps() -> void:
	refresh_maps()
	go("maps")

func _show_retros() -> void:
	retros_coins.text = "%s RETROS" % commas(save.coins)
	go("retros")

func _make_garage() -> void:
	_make_studio()
	var page := _page("garage", INK, 14)
	garage_coins = _store_top(page, 0)
	var picture := TextureRect.new()
	picture.texture = preview.get_texture()
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(640, 300)
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(picture)
	var row := _row(page)
	var before := _button(row, "<", func() -> void: browse(browsing - 1))
	garage_name = _text(row, "", 40)
	garage_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	garage_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var after := _button(row, ">", func() -> void: browse(browsing + 1))
	for button: Button in [before, after]:
		button.custom_minimum_size = Vector2(110, 88)
	garage_note = _text(page, "", 24, MIST)
	for title: String in ["TOP SPEED", "HANDLING", "NITRO"]:
		var line := _row(page)
		var label := _text(line, title, 24, MIST)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.custom_minimum_size.x = 180
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.max_value = 1.0
		bar.step = 0.001
		bar.custom_minimum_size.y = 20
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(bar)
		bars.append(bar)
	garage_action = _button(page, "", _buy_or_use, true)
	garage_action.custom_minimum_size.y = 104
	garage_action.add_theme_stylebox_override("disabled", _box(PLUM, Color(MIST, 0.3), 0.14))
	var back := _button(page, "BACK", func() -> void: go(garage_from))
	back.custom_minimum_size.y = 76

func _make_maps() -> void:
	var page := _page("maps", INK, 14)
	maps_coins = _store_top(page, 1)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 16)
	scroll.add_child(list)
	for i in MapCatalog.MAPS.size():
		var spec: Dictionary = MapCatalog.MAPS[i]
		var tones: Array = spec["tones"]
		var row := _row(list)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_theme_constant_override("separation", 18)
		var ramp := Gradient.new()
		ramp.set_color(0, Color(tones[0] as String))
		ramp.set_color(1, Color(tones[2] as String))
		ramp.add_point(0.55, Color(tones[1] as String))
		var texture := GradientTexture2D.new()
		texture.gradient = ramp
		texture.width = 32
		texture.height = 96
		texture.fill_from = Vector2(0, 0)
		texture.fill_to = Vector2(0, 1)
		var swatch := TextureRect.new()
		swatch.texture = texture
		swatch.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		swatch.stretch_mode = TextureRect.STRETCH_SCALE
		swatch.custom_minimum_size = Vector2(110, 96)
		swatch.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(swatch)
		var names := VBoxContainer.new()
		names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(names)
		var title := _text(names, str(spec["name"]).to_upper(), 27)
		var note := _text(names, spec["note"], 20, MIST)
		for label: Label in [title, note]:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var button := _button(row, "", _pick_map.bind(i))
		button.custom_minimum_size = Vector2(180, 88)
		button.add_theme_font_size_override("font_size", 25)
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.mouse_filter = Control.MOUSE_FILTER_PASS   # lets a drag scroll the list
		map_buttons.append(button)
	var back := _button(page, "BACK", func() -> void: go(garage_from))
	back.custom_minimum_size.y = 76

func refresh_maps() -> void:
	maps_coins.text = "%s RETROS" % commas(save.coins)
	for i in map_buttons.size():
		var spec: Dictionary = MapCatalog.MAPS[i]
		var price: int = spec["price"]
		var button := map_buttons[i]
		if spec["theme"] == "":
			button.text = "SOON"
			button.disabled = true
		elif i == save.map:
			button.text = "IN USE"
			button.disabled = true
		elif i in save.maps:
			button.text = "SELECT"
			button.disabled = false
		else:
			button.text = commas(price)
			button.disabled = save.coins < price

func _pick_map(index: int) -> void:
	var spec: Dictionary = MapCatalog.MAPS[index]
	if spec["theme"] == "":
		return
	if index not in save.maps:
		var price: int = spec["price"]
		if save.coins < price:
			return
		save.coins -= price
		save.maps.append(index)
	save.map = index
	save.write()
	refresh_maps()
	map_changed.emit()

func _make_retros() -> void:
	var page := _page("retros", INK, 16)
	retros_coins = _store_top(page, 2)
	_spacer(page, 10)
	for pack: Array in StoreBilling.PACKS:
		var row := _row(page)
		var names := VBoxContainer.new()
		names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		names.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(names)
		var amount := _text(names, "%s RETROS" % commas(pack[1]), 34, SUN)
		var title := _text(names, pack[2], 22, MIST)
		for label: Label in [amount, title]:
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var id: String = pack[0]
		var button := _button(row, "...", func() -> void: buy_pack.emit(id))
		button.custom_minimum_size = Vector2(230, 96)
		button.disabled = true
		pack_buttons[id] = button
	_spacer(page)
	retros_note = _text(page, "", 22, MIST)
	_button(page, "BACK", func() -> void: go(garage_from))

func update_packs(prices: Dictionary, note: String) -> void:
	for id: String in pack_buttons:
		var button: Button = pack_buttons[id]
		button.disabled = not prices.has(id)
		button.text = str(prices.get(id, "..."))
	retros_note.text = note

func retros_added(amount: int) -> void:
	retros_coins.text = "%s RETROS" % commas(save.coins)
	garage_coins.text = retros_coins.text
	menu_coins.text = retros_coins.text
	refresh_maps()
	retros_note.text = "%s Retros added. Thank you!" % commas(amount)

func _make_studio() -> void:
	preview = SubViewport.new()
	preview.size = Vector2i(960, 660)
	preview.own_world_3d = true
	preview.msaa_3d = Viewport.MSAA_4X
	preview.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(preview)
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("35206e")
	sky_material.sky_horizon_color = Color("ff8a5c")
	sky_material.ground_horizon_color = Color("8a2a7d")
	sky_material.ground_bottom_color = INK
	var sky := Sky.new()
	sky.sky_material = sky_material
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = INK
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("a58fd0")
	environment.ambient_light_energy = 0.7
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var holder := WorldEnvironment.new()
	holder.environment = environment
	preview.add_child(holder)
	for setup_light: Array in [[Vector3(-45, 35, 0), "fff0dc", 1.5], [Vector3(-20, -140, 0), "ff5c9a", 1.1]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = setup_light[0]
		light.light_color = Color(setup_light[1] as String)
		light.light_energy = setup_light[2]
		preview.add_child(light)
	var stand := CarFactory.Kit.new()
	stand.tube(3.0, 0.2, CarFactory.matte("2d1d52", 0.3, 0.3), Vector3(0, -0.11, 0))
	stand.tube(3.08, 0.06, CarFactory.glow("ff2f74", 2.2), Vector3(0, -0.12, 0))
	var base := MeshInstance3D.new()
	base.mesh = stand.bake()
	preview.add_child(base)
	var lens := Camera3D.new()
	lens.fov = 38
	preview.add_child(lens)
	lens.look_at_from_position(Vector3(0, 2.6, 7.6), Vector3(0, 0.55, 0))

func open_garage() -> void:
	garage_from = "results" if current == "results" else "menu"
	browse(save.selected)
	go("garage")

func browse(index: int) -> void:
	browsing = posmod(index, CarFactory.CARS.size())
	var angle := 0.6
	if preview_car:
		angle = preview_car.rotation.y
		preview_car.queue_free()
	preview_car = CarFactory.build_player(browsing)
	preview_car.rotation.y = angle
	preview.add_child(preview_car)
	var spec: Dictionary = CarFactory.CARS[browsing]
	var price: int = spec["price"]
	var has_it := browsing in save.owned
	garage_coins.text = "%s RETROS" % commas(save.coins)
	garage_name.text = str(spec["name"]).to_upper()
	garage_action.disabled = browsing == save.selected or (not has_it and save.coins < price)
	var note := ""
	if browsing == save.selected:
		garage_action.text = "SELECTED"
		note = "Your current car"
	elif has_it:
		garage_action.text = "SELECT"
		note = "Owned"
	else:
		garage_action.text = "BUY FOR %s" % commas(price)
		note = "Ready to buy" if save.coins >= price else "%s more Retros needed" % commas(price - save.coins)
	garage_note.text = "%d / %d   %s" % [browsing + 1, CarFactory.CARS.size(), note]
	var top: float = spec["top"]
	var grip: float = spec["grip"]
	var nitro: float = spec["nitro"]
	var values: Array[float] = [remap(top, 55.0, 110.0, 0.0, 1.0), remap(grip, 6.0, 20.0, 0.0, 1.0), remap(nitro, 1.0, 5.0, 0.0, 1.0)]
	for i in bars.size():
		create_tween().tween_property(bars[i], "value", values[i], 0.25)

func _buy_or_use() -> void:
	if browsing not in save.owned:
		var spec: Dictionary = CarFactory.CARS[browsing]
		var price: int = spec["price"]
		if save.coins < price:
			return
		save.coins -= price
		save.owned.append(browsing)
	save.selected = browsing
	save.write()
	car_changed.emit()
	browse(browsing)

func _process(delta: float) -> void:
	if current == "garage" and preview_car:
		preview_car.rotation.y += delta * 0.7
	if flash.visible:
		flash.color.a = maxf(0.0, flash.color.a - delta * 2.2)
		if flash.color.a <= 0.0:
			flash.hide()

# ---------------------------------------------------------------- used by the game

func show_menu(mission: String) -> void:
	best_label.text = "BEST  %s" % commas(save.best)
	menu_coins.text = "%s RETROS" % commas(save.coins)
	mission_label.text = mission
	go("menu")

func show_drive() -> void:
	combo_label.text = ""
	status_label.text = ""
	count_label.text = ""
	go("drive")

func update_drive(score: int, coins: int, combo: int, status: String) -> void:
	score_label.text = commas(score)
	coin_label.text = "%s RETROS" % commas(coins)
	combo_label.text = "COMBO x%d" % combo if combo > 1 else ""
	status_label.text = status

func update_dial(speed: float, ratio: float, nitro: float, boosting: bool) -> void:
	dial.speed = speed
	dial.ratio = ratio
	dial.nitro = nitro
	dial.boosting = boosting
	dial.queue_redraw()

func pop_status(color: Color) -> void:
	status_label.add_theme_color_override("font_color", color)
	status_label.pivot_offset = status_label.size / 2.0
	status_label.scale = Vector2.ONE * 1.45
	create_tween().tween_property(status_label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func count(text: String) -> void:
	count_label.text = text

func flash_screen(color: Color) -> void:
	flash.color = color
	flash.visible = color.a > 0.0

func over_pause(at: Vector2) -> bool:
	return pause_button.get_global_rect().grow(12).has_point(at)

func show_results(data: Dictionary) -> void:
	var score: int = data["score"]
	var record: bool = data["record"]
	result_title.text = data["reason"]
	result_best.text = "NEW BEST!" if record else "BEST  %s" % commas(save.best)
	result_stats.text = "%s m driven\n%d close calls" % [commas(data["distance"]), data["close"]]
	result_coins.text = "+%s RETROS" % commas(data["earned"])
	result_mission.text = data["mission"]
	result_score.text = "0"
	go("results")
	create_tween().tween_method(func(value: float) -> void:
		result_score.text = commas(int(value)), 0.0, float(score), 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
