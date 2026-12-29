class_name RaceWorld
extends Node3D

# All repeating patterns divide 3600, so the scroll value can wrap unseen.
const WRAP := 3600.0
const BLOCK := 20.0
const EDGE_X := 8.2   # where the road ends and the roadside begins
# the overall look of every map
const CONTRAST := 1.18     # higher = punchier
const SATURATION := 1.25   # higher = richer colours
const HAZE := 0.2          # lower = clearer distance
const SUN_POWER := 0.8    # higher = brighter lit sides
const SHADE := 0.68        # lower = deeper shadows

const CITY_MOODS := [
	{"title": "GOLDEN HOUR", "top": "2b4a9c", "mid": "b8789c", "horizon": "f2b98c", "sun": "ffe39a", "light": "ffeed6", "ambient": "c2bbdc", "energy": 1.25, "ambient_energy": 0.85, "lit": 0.18, "stars": 0.0},
	{"title": "SUNSET STRIP", "top": "2a1d6b", "mid": "92408c", "horizon": "e08a72", "sun": "ffd36b", "light": "ffe0c4", "ambient": "b3a4d6", "energy": 1.2, "ambient_energy": 0.9, "lit": 0.3, "stars": 0.3},
	{"title": "NEON NIGHT", "top": "0e1440", "mid": "2b2f7d", "horizon": "5a5fae", "sun": "b8e4ff", "light": "d5dcff", "ambient": "a3abe0", "energy": 1.1, "ambient_energy": 0.95, "lit": 0.45, "stars": 1.0},
	{"title": "BLUE DAWN", "top": "3a78c2", "mid": "9cbfe2", "horizon": "f5d6c0", "sun": "fff0c2", "light": "fff6e6", "ambient": "c4cbe0", "energy": 1.25, "ambient_energy": 0.85, "lit": 0.12, "stars": 0.0},
]

# Added to every shader below: bends the far road sideways and up or down.
# It is only visual, so lanes and collisions stay perfectly straight.
const BEND_CODE := """uniform vec2 bend = vec2(0.0);
vec3 curve(vec3 v) {
	float d = max(-v.z - 5.0, 0.0);
	return v + vec3(bend * d * d, 0.0);
}"""

const SHARED_CODE := """shader_type spatial;
render_mode world_vertex_coords;
//BEND
varying vec3 tint;
varying float power;
void vertex() {
	VERTEX = curve(VERTEX);
	vec3 c = COLOR.rgb;
	tint = mix(pow((c + vec3(0.055)) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045)));
	power = COLOR.a * 4.0;
}
void fragment() {
	float lit = step(0.02, power);
	ALBEDO = tint * (1.0 - lit);
	EMISSION = tint * power * 0.45;
	ROUGHNESS = UV.x;
	METALLIC = UV.y;
}"""

const DECAL_CODE := """shader_type spatial;
render_mode unshaded, blend_mix, shadows_disabled, world_vertex_coords;
//BEND
uniform vec4 tint : source_color = vec4(0.0, 0.0, 0.0, 0.6);
void vertex() {
	VERTEX = curve(VERTEX);
}
void fragment() {
	vec2 d = abs(UV - 0.5) * 2.0;
	float soft = (1.0 - smoothstep(0.35, 1.0, d.x)) * (1.0 - smoothstep(0.4, 1.0, d.y));
	ALBEDO = tint.rgb;
	ALPHA = tint.a * soft;
}"""

const LEAF_CODE := """shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
//BEND
uniform vec3 color : source_color = vec3(0.16, 0.48, 0.39);
void vertex() {
	VERTEX = curve(VERTEX);
}
void fragment() {
	ALBEDO = color;
	ROUGHNESS = 0.8;
}"""

# sea, or lava when glow is 1
const WATER_CODE := """shader_type spatial;
render_mode world_vertex_coords;
//BEND
uniform float travel = 0.0;
uniform vec3 deep : source_color;
uniform vec3 crest : source_color;
uniform float glow = 0.0;
varying vec3 world;
void vertex() {
	world = VERTEX;
	VERTEX = curve(VERTEX);
}
void fragment() {
	float z = world.z - travel;
	float a = sin(world.x * 0.45 + sin(z * TAU / 30.0) * 1.6 + TIME * 0.8);
	float b = sin(z * TAU / 12.0 + sin(world.x * 0.3) * 2.0 - TIME * 0.6);
	float foam = smoothstep(0.55, 0.95, (a + b) * 0.5) * exp(-length(VERTEX) * 0.012);
	vec3 col = mix(deep, crest, foam * 0.7);
	ALBEDO = col * (1.0 - glow);
	EMISSION = col * glow * 0.9;
	ROUGHNESS = 0.55;
	SPECULAR = 0.3;
}"""

const CITY_SKY := """shader_type sky;
uniform vec3 top_color : source_color;
uniform vec3 mid_color : source_color;
uniform vec3 horizon_color : source_color;
uniform vec3 sun_color : source_color;
uniform float stars = 0.5;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 43.7);
}

void sky() {
	vec3 dir = EYEDIR;
	float h = max(dir.y, 0.0);
	vec3 col = mix(horizon_color, mid_color, smoothstep(0.0, 0.24, h));
	col = mix(col, top_color, smoothstep(0.17, 0.6, h));
	if (!AT_CUBEMAP_PASS && dir.z < -0.05 && dir.y > 0.0) {
		vec2 p = dir.xy / -dir.z;
		float d = distance(p, vec2(0.0, 0.18));
		col += sun_color * 0.07 * exp(-d * 9.0);
		float star = step(0.993, hash(floor(p * 130.0) + 200.0));
		col += vec3(0.9, 0.95, 1.0) * star * stars * smoothstep(0.12, 0.5, p.y);
		float band = (p.y - 0.18) / 0.15;
		float cut = step(fract(p.y * 36.0), clamp(0.3 - band * 0.5, 0.0, 0.8)) * step(band, 0.35);
		float disc = (1.0 - smoothstep(0.147, 0.152, d)) * (1.0 - cut);
		vec3 face = mix(vec3(1.0, 0.16, 0.42), sun_color, smoothstep(-0.9, 0.5, band));
		col = mix(col, face * 0.7, disc * 0.85);
		float column = floor(p.x * 30.0);
		float tall = 0.018 + 0.085 * hash(vec2(column + 300.0, 4.0));
		tall *= smoothstep(0.0, 0.4, abs(p.x) + 0.12);
		if (p.y < tall) {
			col = mix(horizon_color, top_color, 0.6);
			vec2 cell = floor(p * 150.0) + 500.0;
			col += sun_color * 0.3 * step(0.82, hash(cell));
		}
	}
	COLOR = col;
}"""

# clouds, stars, an optional planet and three layers of mountains.
# There is no sun disc, so nothing glares.
const LAND_SKY := """shader_type sky;
uniform vec3 top_color : source_color;
uniform vec3 mid_color : source_color;
uniform vec3 horizon_color : source_color;
uniform vec3 hill_color : source_color;
uniform float stars = 0.0;
uniform float snow = 0.7;
uniform float clouds = 0.5;
uniform float peaks = 1.0;
uniform float planet = 0.0;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 43.7);
}

float soft_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float low = mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x);
	float high = mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x);
	return mix(low, high, f.y);
}

float ridge(float x, float s) {
	float r = (1.0 - abs(sin(x * 2.1 + s))) * 0.5;
	r += (1.0 - abs(sin(x * 5.3 + s * 2.7))) * 0.28;
	r += (1.0 - abs(sin(x * 11.7 + s * 1.3))) * 0.15;
	r += (1.0 - abs(sin(x * 25.0 + s * 3.1))) * 0.07;
	return r;
}

void sky() {
	vec3 dir = EYEDIR;
	float h = max(dir.y, 0.0);
	vec3 col = mix(horizon_color, mid_color, smoothstep(0.0, 0.22, h));
	col = mix(col, top_color, smoothstep(0.17, 0.6, h));
	if (!AT_CUBEMAP_PASS && dir.z < -0.05 && dir.y > -0.05) {
		vec2 p = dir.xy / -dir.z;
		if (stars > 0.01) {
			float star = step(0.992, hash(floor(p * 130.0) + 200.0));
			col += vec3(0.9, 0.95, 1.0) * star * stars * smoothstep(0.1, 0.4, p.y);
		}
		if (planet > 0.5) {
			vec2 e = (p - vec2(-0.2, 0.36)) / 0.09;
			float d = length(e);
			if (d < 1.0) {
				float land = soft_noise(e * 2.6 + 30.0) * 0.6 + soft_noise(e * 6.0 + 60.0) * 0.4;
				vec3 globe = mix(vec3(0.05, 0.2, 0.5), vec3(0.16, 0.38, 0.2), smoothstep(0.5, 0.6, land));
				globe = mix(globe, vec3(0.75), smoothstep(0.55, 0.75, soft_noise(e * 4.0 + 90.0)));
				float shade = clamp(0.75 + e.x * 0.5 + e.y * 0.3, 0.08, 1.0);
				col = mix(col, globe * shade, 1.0 - smoothstep(0.96, 1.0, d));
			}
		}
		if (clouds > 0.01) {
			vec2 q = p * vec2(3.0, 9.0) + 40.0;
			float cloud = soft_noise(q) * 0.65 + soft_noise(q * 2.3) * 0.35;
			vec3 white = mix(horizon_color, vec3(0.92, 0.94, 0.97), 0.55);
			col = mix(col, white, smoothstep(0.52, 0.8, cloud) * clouds * smoothstep(0.1, 0.3, p.y));
		}
		if (p.y < (0.07 + 0.20 * ridge(p.x, 1.7)) * peaks) {
			col = mix(horizon_color, hill_color, 0.38);
			float cap = smoothstep(0.155, 0.175, p.y / max(peaks, 0.01) + 0.02 * sin(p.x * 60.0));
			col = mix(col, mix(horizon_color, vec3(0.88, 0.92, 0.96), 0.7), cap * snow);
		}
		if (p.y < (0.03 + 0.13 * ridge(p.x, 4.4)) * peaks) {
			col = mix(horizon_color, hill_color, 0.64);
		}
		if (p.y < (0.01 + 0.07 * ridge(p.x * 1.4, 8.1)) * peaks) {
			col = mix(horizon_color, hill_color, 0.85);
		}
	}
	COLOR = col;
}"""

const ROAD_CODE := """shader_type spatial;
render_mode world_vertex_coords;
//BEND
uniform float travel = 0.0;
uniform float car_x = 0.0;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 tar_color = vec3(0.105, 0.108, 0.130);
uniform vec3 left_glow = vec3(1.0, 0.15, 0.45);
uniform vec3 right_glow = vec3(0.15, 0.8, 1.0);
uniform float lamps = 1.0;
varying vec3 world;

void vertex() {
	world = VERTEX;
	VERTEX = curve(VERTEX);
}

void fragment() {
	float z = world.z - travel;
	float fine = texture(grain, vec2(world.x, z) / 6.0).r;

	// lane marks between the five lanes, solid at the edges
	float ax = fwidth(world.x) + 0.001;
	float az = fwidth(world.z) / 10.0 + 0.001;
	float across = abs((fract(world.x / 3.0) - 0.5) * 3.0);
	float stripe = 1.0 - smoothstep(0.08 - ax, 0.08 + ax, across);
	float dash = 1.0 - smoothstep(0.45 - az, 0.45 + az, fract(z / 10.0));
	stripe *= mix(dash, 1.0, step(6.0, abs(world.x)));

	vec3 tar = tar_color * 0.36 * (0.8 + fine * 0.45);
	ALBEDO = mix(tar, vec3(0.95), stripe);
	ROUGHNESS = 0.75;
	SPECULAR = 0.2;

	float edge = max(8.2 - abs(world.x), 0.0);
	vec3 light = (world.x < 0.0 ? left_glow : right_glow) * exp(-edge * 1.8) * 0.28;
	float ahead = max(-world.z, 0.0);
	float off = (world.x - car_x) / (1.7 + ahead * 0.09);
	light += vec3(1.0, 0.93, 0.8) * exp(-off * off) * smoothstep(1.0, 8.0, ahead) * exp(-ahead * 0.045) * 0.16 * lamps;
	EMISSION = light + vec3(0.8, 0.8, 0.85) * stripe * 0.3;
}"""

const GROUND_CODE := """shader_type spatial;
render_mode world_vertex_coords;
//BEND
uniform float travel = 0.0;
uniform vec3 neon : source_color = vec3(0.32, 0.16, 0.5);
varying vec3 world;

void vertex() {
	world = VERTEX;
	VERTEX = curve(VERTEX);
}

void fragment() {
	vec2 g = vec2(world.x, world.z - travel) / 3.0;
	vec2 w = vec2(fwidth(world.x), fwidth(world.z)) / 3.0;
	vec2 d = abs(fract(g + 0.5) - 0.5);
	vec2 l = vec2(1.0) - smoothstep(vec2(0.012), vec2(0.014) + w * 1.5, d);
	ALBEDO = vec3(0.03, 0.02, 0.055);
	ROUGHNESS = 0.9;
	SPECULAR = 0.1;
	EMISSION = neon * max(l.x, l.y) * 0.7 * exp(-length(VERTEX) * 0.018);
}"""

const TOWER_CODE := """shader_type spatial;
render_mode world_vertex_coords;
//BEND
uniform vec3 wall : source_color;
uniform vec3 warm : source_color = vec3(1.0, 0.72, 0.38);
uniform vec3 cool : source_color = vec3(0.35, 0.8, 1.0);
uniform float seed = 0.0;
uniform float lit = 0.5;
varying vec3 local;
varying vec3 facing;

float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 43.7);
}

void vertex() {
	local = VERTEX - MODEL_MATRIX[3].xyz;
	facing = NORMAL;
	VERTEX = curve(VERTEX);
}

void fragment() {
	vec2 uv = abs(facing.x) > 0.5 ? local.zy : local.xy;
	uv = uv / vec2(1.15, 1.5) + 200.0;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);
	float pane = step(0.16, f.x) * step(f.x, 0.84) * step(0.22, f.y) * step(f.y, 0.78);
	pane *= 1.0 - step(0.5, abs(facing.y));
	float pick = hash(cell + seed);
	float on = step(1.0 - lit, pick) * pane;
	vec3 tone = mix(warm, cool, step(0.78, hash(cell.yx + seed + 40.0)));
	float haze = smoothstep(40.0, 130.0, -VERTEX.z);
	vec3 average = warm * lit * 0.25 * (1.0 - step(0.5, abs(facing.y)));
	ALBEDO = mix(wall, vec3(0.02, 0.025, 0.05), pane);
	ROUGHNESS = mix(0.85, 0.35, pane);
	EMISSION = mix(tone * on * (0.35 + pick * 0.5), average, haze);
}"""

var theme := ""
var land := {}   # this map's entry in MapThemes; empty for the city
var moods: Array[Dictionary] = []
var now := {}
var start := {}
var goal := {}
var blend := 1.0
var travel := 0.0
var road_length := 0.0   # total distance, used to shape the bends
var bend := Vector2.ZERO
var bend_power := Vector2.ZERO
var horizon_dim := 0.28
var block_count := 9
var blocks: Array[MeshInstance3D] = []
var rails: MeshInstance3D
var ground: MeshInstance3D
var water: MeshInstance3D
var water_level := -100.0
var fronds: ArrayMesh
var bent: Array[ShaderMaterial] = []
var cache_size := -1
var city_sky: ShaderMaterial
var land_sky: ShaderMaterial
var sky_material: ShaderMaterial
var road_material: ShaderMaterial
var ground_material: ShaderMaterial
var water_material: ShaderMaterial
var leaf_material: ShaderMaterial
var tower_materials: Array[ShaderMaterial] = []
var environment: Environment
var sun: DirectionalLight3D


func _ready() -> void:
	# vehicles, coins and scenery all share these two shaders, so they follow the bends
	CarFactory.Kit.shared = _shader(SHARED_CODE)
	var decal_shader := Shader.new()
	decal_shader.code = DECAL_CODE.replace("//BEND", BEND_CODE)
	CarFactory._decal_shader = decal_shader
	leaf_material = _shader(LEAF_CODE)
	fronds = _fronds()
	_make_sky()
	_make_light()
	_make_road()

func _shader(code: String) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = code.replace("//BEND", BEND_CODE)
	var material := ShaderMaterial.new()
	material.shader = shader
	return material

func _make_sky() -> void:
	city_sky = _shader(CITY_SKY)
	land_sky = _shader(LAND_SKY)
	sky_material = city_sky
	var sky := Sky.new()
	sky.sky_material = sky_material
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.1
	environment.glow_enabled = false
	environment.adjustment_enabled = true
	environment.adjustment_contrast = CONTRAST
	environment.adjustment_saturation = SATURATION
	environment.fog_enabled = true
	environment.fog_sky_affect = 0.0
	var holder := WorldEnvironment.new()
	holder.environment = environment
	add_child(holder)

func _make_light() -> void:
	# from behind the player, so the backs of vehicles are fully lit
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 28, 0)
	sun.shadow_enabled = false
	add_child(sun)

func _plane(size: Vector2, material: Material, at: Vector3) -> MeshInstance3D:
	var mesh := PlaneMesh.new()
	mesh.size = size
	mesh.subdivide_depth = 80   # enough points for a smooth bend
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.extra_cull_margin = 60.0
	add_child(node)
	return node

func _make_road() -> void:
	var source := FastNoiseLite.new()
	source.frequency = 0.02
	var grain := NoiseTexture2D.new()
	grain.width = 256
	grain.height = 256
	grain.noise = source
	grain.seamless = true
	grain.generate_mipmaps = true
	road_material = _shader(ROAD_CODE)
	road_material.set_shader_parameter("grain", grain)
	ground_material = _shader(GROUND_CODE)
	water_material = _shader(WATER_CODE)
	_plane(Vector2(16.6, 260), road_material, Vector3(0, 0, -110))
	ground = _plane(Vector2(220, 260), ground_material, Vector3(0, -0.08, -110))
	water = _plane(Vector2(520, 260), water_material, Vector3(0, -5.2, -110))
	water.hide()

# ---------------------------------------------------------------- maps

func load_map(key: String) -> void:
	if theme == key:
		return
	theme = key
	land = MapThemes.THEMES.get(key, {})
	for block in blocks:
		block.queue_free()
	blocks.clear()
	if rails:
		rails.queue_free()
	tower_materials.clear()
	bend = Vector2.ZERO
	if land.is_empty():
		_setup_city()
	else:
		_setup_land()
	environment.sky.sky_material = sky_material
	_find_bent()
	_send_bend()
	set_mood(0, true)
	scroll(0.0)

func _setup_city() -> void:
	block_count = 9
	bend_power = Vector2.ZERO
	horizon_dim = 0.28
	environment.fog_density = 0.003 * HAZE
	sky_material = city_sky
	ground.show()
	water.hide()
	leaf_material.set_shader_parameter("color", Color("2a7a63"))
	road_material.set_shader_parameter("tar_color", Vector3(0.105, 0.108, 0.130))
	road_material.set_shader_parameter("left_glow", Vector3(1.0, 0.15, 0.45))
	road_material.set_shader_parameter("right_glow", Vector3(0.15, 0.8, 1.0))
	moods.clear()
	for mood: Dictionary in CITY_MOODS:
		var made := {}
		for key: String in mood:
			var value: Variant = mood[key]
			made[key] = Color(value as String) if value is String and key != "title" else value
		moods.append(made)
	_make_rails(["3a3357", "", true])
	_make_city()

func _setup_land() -> void:
	block_count = 12
	bend_power = land["bend"]
	horizon_dim = 0.18
	environment.fog_density = land["fog"] * HAZE
	sky_material = land_sky
	for key: String in ["snow", "clouds", "peaks", "planet"]:
		land_sky.set_shader_parameter(key, land[key])
	ground.hide()
	var pool: Array = land["water"]
	water.visible = not pool.is_empty()
	water_level = -100.0
	if water.visible:
		water_level = pool[0]
		water.position.y = water_level
		water_material.set_shader_parameter("deep", Color(pool[1] as String))
		water_material.set_shader_parameter("crest", Color(pool[2] as String))
		water_material.set_shader_parameter("glow", pool[3])
	leaf_material.set_shader_parameter("color", Color(land["leaf"] as String))
	road_material.set_shader_parameter("tar_color", land["tar"])
	road_material.set_shader_parameter("left_glow", land["edge_light"])
	road_material.set_shader_parameter("right_glow", land["edge_light"])
	moods.clear()
	for row: Array in land["moods"]:
		moods.append({
			"title": row[0], "top": Color(row[1] as String), "mid": Color(row[2] as String),
			"horizon": Color(row[3] as String), "hill": Color(row[4] as String),
			"light": Color(row[5] as String), "ambient": Color(row[6] as String),
			"energy": row[7], "ambient_energy": row[8], "lit": row[9], "stars": row[10],
		})
	_make_rails(land["rail"])
	for i in block_count:
		_add_block(_land_block(i))

func _add_block(mesh: ArrayMesh) -> void:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.extra_cull_margin = 40.0
	add_child(node)
	blocks.append(node)

func _long_box(kit: CarFactory.Kit, size: Vector2, material: Material, at: Vector2) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, size.y, 260)
	mesh.subdivide_depth = 80
	kit.add(mesh, material, Transform3D(Basis.IDENTITY, Vector3(at.x, at.y, -110)))

func _make_rails(style: Array) -> void:
	var kit := CarFactory.Kit.new()
	var body: String = style[0]
	for side: float in [-1.0, 1.0]:
		if land.is_empty():
			var neon := CarFactory.glow("ff2f74" if side < 0.0 else "2fd2ff", 2.0)
			_long_box(kit, Vector2(0.28, 0.5), CarFactory.matte(body, 0.6), Vector2(side * 8.35, 0.25))
			_long_box(kit, Vector2(0.10, 0.09), neon, Vector2(side * 8.18, 0.52))
		else:
			var line: String = style[1]
			var stripe := CarFactory.glow(line, 2.0) if style[2] else CarFactory.matte(line, 0.6)
			_long_box(kit, Vector2(0.12, 0.34), CarFactory.matte(body, 0.55, 0.2), Vector2(side * 8.3, 0.62))
			_long_box(kit, Vector2(0.14, 0.07), stripe, Vector2(side * 8.29, 0.62))
	rails = MeshInstance3D.new()
	rails.mesh = kit.bake()
	rails.extra_cull_margin = 60.0
	add_child(rails)

# ---------------------------------------------------------------- landscapes

# The waves repeat over the full loop, so the blocks always join up.
func _height(x: float, z: float) -> float:
	var u := absf(x) - EDGE_X
	if u <= 0.0:
		return -0.05
	var shape: Array = land["left"] if x < 0.0 else land["right"]
	var width: float = shape[0]
	var rise: float = shape[1]
	var far: float = shape[2]
	var rough: float = land["rough"]
	var length := BLOCK * block_count
	var wave := sin(TAU * 2.0 * z / length + x * 0.11) * 0.5
	wave += sin(TAU * 5.0 * z / length + x * 0.23 + 1.3) * 0.3
	wave += sin(TAU * 9.0 * z / length - x * 0.31) * 0.2
	wave *= minf(u * 0.22, 3.2) * rough
	return -0.05 + pow(smoothstep(0.0, width, u), 0.8) * rise + smoothstep(42.0, 95.0, u) * far + wave

func _land_block(index: int) -> ArrayMesh:
	var middle := index * BLOCK
	var kit := _terrain(middle)
	for group: Array in land["trees"]:
		var left: int = group[1]
		var right: int = group[2]
		var low: float = group[3]
		var high: float = group[4]
		for i in left + right:
			var x := -EDGE_X - randf_range(4.0, 34.0) if i < left else EDGE_X + randf_range(3.5, 22.0)
			var z := randf_range(-9.5, 9.5)
			var y := _height(x, middle + z)
			if y > water_level + 0.3:
				_plant(kit, group[0], Vector3(x, y - 0.2, z), randf_range(low, high), group[5])
	var stones: Array = land["boulders"]
	var amount: int = stones[0]
	for i in amount:
		var side := -1.0 if randf() < 0.6 else 1.0
		var x := side * (EDGE_X + randf_range(1.6, 8.0))
		var z := randf_range(-9.0, 9.0)
		var size := randf_range(0.5, 1.3)
		kit.box(Vector3(size, size * 0.8, size * 1.1), CarFactory.matte(stones[1], 0.95), Vector3(x, _height(x, middle + z) + size * 0.2, z), Vector3(randf(), randf() * 3.0, randf()))
	var rail: Array = land["rail"]
	var post := CarFactory.matte(rail[0], 0.6, 0.2)
	for side: float in [-1.0, 1.0]:
		for z: float in [-10.0, -5.0, 0.0, 5.0]:
			kit.box(Vector3(0.12, 0.9, 0.12), post, Vector3(side * 8.42, 0.4, z))
	if index % 3 == 1:   # bend warning board
		kit.box(Vector3(0.12, 2.0, 0.12), post, Vector3(9.3, 1.0, 0))
		kit.box(Vector3(1.5, 1.1, 0.08), CarFactory.matte("ffd21c", 0.6), Vector3(9.3, 2.2, 0))
		for i in 2:
			for half: float in [-1.0, 1.0]:
				kit.box(Vector3(0.5, 0.13, 0.1), CarFactory.matte("17181c"), Vector3(9.05 + i * 0.5, 2.2 + half * 0.16, 0.02), Vector3(0, 0, -half * 0.75))
	if index == 5:
		_landmark(kit, middle, land["feature"])
	return kit.bake()

# low, faceted slopes; steep faces turn to rock
func _terrain(middle: float) -> CarFactory.Kit:
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var finish := PackedVector2Array()
	var faces := PackedInt32Array()
	var soil: Array = land["ground"]
	var rock: Array = land["rock"]
	var steep: float = land["steep"]
	var bands: bool = land["bands"]
	var steps := [0.0, 1.5, 4.0, 8.0, 13.0, 20.0, 29.0, 40.0, 54.0, 72.0, 95.0]
	for side: float in [-1.0, 1.0]:
		for c in steps.size() - 1:
			var near: float = steps[c]
			var far: float = steps[c + 1]
			var xa := side * (EDGE_X + near)
			var xb := side * (EDGE_X + far)
			for r in 5:
				var z0 := -10.0 + r * 4.0
				var z1 := z0 + 4.0
				var p00 := Vector3(xa, _height(xa, middle + z0), z0)
				var p01 := Vector3(xa, _height(xa, middle + z1), z1)
				var p10 := Vector3(xb, _height(xb, middle + z0), z0)
				var p11 := Vector3(xb, _height(xb, middle + z1), z1)
				for tri: Array in [[p00, p10, p11], [p00, p11, p01]]:
					var a: Vector3 = tri[0]
					var b: Vector3 = tri[1]
					var d: Vector3 = tri[2]
					var normal := (d - a).cross(b - a).normalized()
					if normal.y < 0.0:
						var swap := b
						b = d
						d = swap
						normal = -normal
					var color := Color(soil[randi() % soil.size()] as String)
					if normal.y < steep or randf() < 0.03:
						var pick := randi() % rock.size()
						if bands:   # canyon walls are layered by height
							pick = posmod(int((a.y + b.y + d.y) / 6.0), rock.size())
						color = Color(rock[pick] as String)
					color.a = 0.0
					for v: Vector3 in [a, b, d]:
						faces.append(points.size())
						points.append(v)
						normals.append(normal)
						colors.append(color)
						finish.append(Vector2(0.95, 0.0))
	var kit := CarFactory.Kit.new()
	kit.points = points
	kit.normals = normals
	kit.colors = colors
	kit.finish = finish
	kit.faces = faces
	return kit

func _blob(kit: CarFactory.Kit, radius: float, material: Material, at: Vector3) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 1.7
	mesh.radial_segments = 8
	mesh.rings = 4
	kit.add(mesh, material, Transform3D(Basis.IDENTITY, at))

func _plant(kit: CarFactory.Kit, kind: String, foot: Vector3, tall: float, hexes: Array) -> void:
	var up := Vector3.UP
	var hex := "ffffff"
	if not hexes.is_empty():
		hex = hexes[randi() % hexes.size()]
	var paint := CarFactory.matte(hex, 0.9)
	var bark := CarFactory.matte("6b4a34", 0.95)
	match kind:
		"pine", "snow_pine":
			kit.tube(tall * 0.035, tall * 0.3, bark, foot + up * tall * 0.13)
			for i in 3:
				var wide := tall * (0.25 - i * 0.055)
				var y := tall * (0.36 + i * 0.2)
				kit.tube(wide, tall * 0.42, paint, foot + up * y, Vector3.ZERO, 0.0)
				if kind == "snow_pine":   # a white cap over each layer
					kit.tube(wide * 0.62, tall * 0.27, CarFactory.matte("eef4f9", 0.9), foot + up * (y + tall * 0.09), Vector3.ZERO, 0.0)
		"round":
			kit.tube(tall * 0.045, tall * 0.6, bark, foot + up * tall * 0.3, Vector3.ZERO, tall * 0.025)
			_blob(kit, tall * 0.27, paint, foot + up * tall * 0.74)
			var turn := randf() * TAU
			for i in 2:
				var out := Vector3(cos(turn + i * 2.6), 0, sin(turn + i * 2.6)) * tall * 0.17
				_blob(kit, tall * 0.2, paint, foot + up * tall * (0.6 + i * 0.05) + out)
		"cactus":
			kit.tube(tall * 0.09, tall, paint, foot + up * tall * 0.5, Vector3.ZERO, tall * 0.075)
			for half: float in [-1.0, 1.0]:
				var y := tall * (0.45 if half < 0.0 else 0.58)
				kit.box(Vector3(tall * 0.24, tall * 0.1, tall * 0.1), paint, foot + Vector3(half * tall * 0.15, y, 0))
				kit.tube(tall * 0.055, tall * 0.3, paint, foot + Vector3(half * tall * 0.25, y + tall * 0.12, 0))
		"palm":
			var lean := randf_range(-0.14, 0.14)
			var top := foot
			for part in 5:
				var joint := foot + Vector3(lean * part * part * 0.35, tall * (0.1 + part * 0.19), 0)
				kit.tube(0.2 - part * 0.018, tall * 0.21, CarFactory.matte("8a6a4a", 0.95), joint, Vector3(0, 0, -lean * part * 0.5))
				top = joint + up * tall * 0.1
			kit.add(fronds, leaf_material, Transform3D(Basis.from_euler(Vector3(0, randf() * TAU, 0)), top))
		"spire":
			kit.tube(tall * 0.3, tall, paint, foot + up * tall * 0.45, Vector3(randf_range(-0.15, 0.15), 0, randf_range(-0.15, 0.15)), tall * 0.05)
		"ember":   # glowing cracks in the rock
			kit.box(Vector3(tall, 0.12, 0.22), CarFactory.glow(hex, 2.0), foot + up * 0.32, Vector3(0, randf() * PI, 0.2))

func _landmark(kit: CarFactory.Kit, middle: float, style: Array) -> void:
	match style[0]:
		"cabin":
			var x := -EDGE_X - 11.0
			var y := _height(x, middle)
			kit.box(Vector3(4.6, 5.0, 4.4), CarFactory.matte(style[1], 0.9), Vector3(x, y + 0.8, 0))
			for half: float in [-1.0, 1.0]:
				kit.box(Vector3(0.25, 3.6, 5.2), CarFactory.matte(style[2], 0.8), Vector3(x + half * 1.3, y + 4.2, 0), Vector3(0, 0, half * 0.95))
			kit.box(Vector3(0.08, 1.0, 1.2), CarFactory.glow("ffd9a0", 1.4), Vector3(x + 2.32, y + 2.0, 0.9))
		"arch":   # natural stone over the road, well above every vehicle
			var stone := CarFactory.matte(style[1], 0.95)
			for side: float in [-1.0, 1.0]:
				kit.box(Vector3(3.4, 13.0, 4.0), stone, Vector3(side * 11.4, 4.5, 0), Vector3(0, 0.2, side * 0.08))
				kit.box(Vector3(5.4, 2.6, 3.6), stone, Vector3(side * 8.4, 11.2, 0), Vector3(0, 0, -side * 0.5))
			kit.box(Vector3(13.5, 2.6, 3.4), stone, Vector3(0, 12.6, 0), Vector3(0, 0, 0.03))
		"lighthouse":
			var x := EDGE_X + 11.0
			var white := CarFactory.matte("f4f4f0", 0.7)
			var red := CarFactory.matte("d8392f", 0.7)
			kit.box(Vector3(6.5, 4.5, 6.5), CarFactory.matte("b0a084", 0.95), Vector3(x, water_level - 0.4, 0), Vector3(0, 0.4, 0))
			for i in 5:
				kit.tube(1.5 - i * 0.14, 2.4, red if i % 2 == 1 else white, Vector3(x, water_level + 3.0 + i * 2.4, 0), Vector3.ZERO, 1.36 - i * 0.14)
			kit.tube(0.7, 1.2, CarFactory.glow("ffe9b0", 2.4), Vector3(x, water_level + 14.8, 0))
			kit.tube(1.1, 1.0, red, Vector3(x, water_level + 15.9, 0), Vector3.ZERO, 0.0)
		"dome":
			for i in 2:
				var x := -EDGE_X - 9.0 - i * 10.0
				var z := -4.0 + i * 8.0
				var y := _height(x, middle + z)
				kit.ball(4.2 - i, CarFactory.matte("dfe4ec", 0.4, 0.2), Vector3(x, y, z))
				kit.tube(4.32 - i, 0.25, CarFactory.glow("4be3ff", 2.0), Vector3(x, y + 0.7, z))
				kit.tube(0.06, 5.0, CarFactory.matte("aab0bc", 0.5, 0.4), Vector3(x + 2.0, y + 4.6, z))

# ---------------------------------------------------------------- neon city

func _fronds() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		var angle := TAU * i / 10.0
		var out := Vector3(cos(angle), 0, sin(angle))
		var side := Vector3(-out.z, 0, out.x)
		var reach := 1.0 if i % 2 == 0 else 0.82
		for s in 5:
			var near := s * 0.52 * reach
			var far := (s + 1) * 0.52 * reach
			var a := out * near + Vector3.UP * (0.5 * near - 0.30 * near * near)
			var b := out * far + Vector3.UP * (0.5 * far - 0.30 * far * far)
			var wa := side * 0.30 * sin(PI * (s + 0.4) / 5.6)
			var wb := side * 0.30 * sin(PI * (s + 1.4) / 5.6)
			tool.set_normal((Vector3.UP + out * 0.4).normalized())
			for v: Vector3 in [a - wa, b - wb, b + wb, a - wa, b + wb, a + wa]:
				tool.add_vertex(v)
	return tool.commit()

func _make_city() -> void:
	var walls := ["3b2c69", "50306e", "2b3d72", "5c3065", "333359"]
	for i in walls.size():
		var material := _shader(TOWER_CODE)
		material.set_shader_parameter("wall", Color(walls[i] as String))
		material.set_shader_parameter("seed", i * 13.0)
		tower_materials.append(material)
	for i in block_count:
		_add_block(_city_block(i))

func _city_block(index: int) -> ArrayMesh:
	var kit := CarFactory.Kit.new()
	var bark := CarFactory.matte("6a4a56")
	var post := CarFactory.matte("463d68", 0.5, 0.3)
	var neons := ["ff2f74", "2fd2ff", "ffb13d", "b45cff"]
	for side: float in [-1.0, 1.0]:
		for z: float in [-5.0, 5.0]:
			# front row, then a taller row behind it
			for row in 2:
				var width := randf_range(6.0, 8.0)
				var height := randf_range(6.0, 14.0) + row * randf_range(6.0, 13.0)
				var x := side * (17.5 + row * 10.0)
				var tower: ShaderMaterial = tower_materials[randi() % tower_materials.size()]
				kit.box(Vector3(width, height, 8.4), tower, Vector3(x, height / 2.0, z))
				if randf() < 0.45:
					var trim := CarFactory.glow(neons[randi() % neons.size()] as String, 1.4)
					kit.box(Vector3(width + 0.15, 0.14, 8.55), trim, Vector3(x, height, z))
				if row == 0 and randf() < 0.5:
					var sign_glow := CarFactory.glow(neons[randi() % neons.size()] as String, 1.5)
					var face := side * (17.5 - width / 2.0 - 0.45)
					kit.box(Vector3(0.8, 3.6, 0.2), CarFactory.matte("0d0a1a"), Vector3(face, 4.6, z + 2.0))
					for bar in 4:
						kit.box(Vector3(0.52, 0.5, 0.26), sign_glow, Vector3(face, 3.4 + bar * 0.8, z + 2.0))
			# palms
			var foot := Vector3(side * 11.4, 0, z + randf_range(-1.5, 1.5))
			var lean := randf_range(-0.12, 0.12)
			var top := foot
			for part in 5:
				var joint := foot + Vector3(lean * part * part * 0.35, 0.6 + part * 1.1, 0)
				kit.tube(0.19 - part * 0.018, 1.2, bark, joint, Vector3(0, 0, -lean * part * 0.5))
				top = joint + Vector3(0, 0.6, 0)
			kit.add(fronds, leaf_material, Transform3D(Basis.from_euler(Vector3(0, randf() * TAU, 0)), top))
		# street lamp and rail posts
		kit.tube(0.08, 6.4, post, Vector3(side * 9.2, 3.2, 0))
		kit.box(Vector3(2.0, 0.1, 0.14), post, Vector3(side * 8.3, 6.4, 0))
		kit.box(Vector3(0.9, 0.08, 0.26), CarFactory.glow("ffcf8a", 2.2), Vector3(side * 7.7, 6.32, 0))
		for z: float in [-10.0, -5.0, 0.0, 5.0]:
			kit.box(Vector3(0.12, 0.8, 0.12), post, Vector3(side * 8.6, 0.4, z))
	if index == 0:
		# a neon gate every 180 metres
		var pink := CarFactory.glow("ff2f74", 2.2)
		var cyan := CarFactory.glow("2fd2ff", 2.2)
		for side: float in [-1.0, 1.0]:
			kit.box(Vector3(0.6, 10.4, 0.6), post, Vector3(side * 9.8, 5.2, 7))
			kit.box(Vector3(0.12, 9.6, 0.66), pink if side < 0.0 else cyan, Vector3(side * 9.45, 5.0, 7))
		kit.box(Vector3(20.2, 1.3, 0.5), post, Vector3(0, 10.4, 7))
		kit.box(Vector3(19.4, 0.1, 0.56), pink, Vector3(0, 11.0, 7))
		kit.box(Vector3(19.4, 0.1, 0.56), cyan, Vector3(0, 9.8, 7))
		for i in 7:
			for half: float in [-1.0, 1.0]:
				kit.box(Vector3(0.7, 0.13, 0.56), CarFactory.glow("ffb13d", 2.0), Vector3(-6.0 + i * 2.0 + half * 0.22, 10.4, 7), Vector3(0, 0, -half * 0.8))
	return kit.bake()

# ---------------------------------------------------------------- movement

func _find_bent() -> void:
	bent = [road_material, ground_material, water_material, leaf_material, CarFactory.Kit.shared]
	bent.append_array(tower_materials)
	for key: String in CarFactory._cache:
		if key.begins_with("decal"):
			bent.append(CarFactory._cache[key])
	cache_size = CarFactory._cache.size()

func _send_bend() -> void:
	for material in bent:
		material.set_shader_parameter("bend", bend)

func scroll(amount: float) -> void:
	travel = fposmod(travel + amount, WRAP)
	road_material.set_shader_parameter("travel", travel)
	if ground.visible:
		ground_material.set_shader_parameter("travel", travel)
	if water.visible:
		water_material.set_shader_parameter("travel", travel)
	var length := BLOCK * block_count
	for i in blocks.size():
		blocks[i].position.z = fposmod(i * BLOCK + travel, length) - length + BLOCK
	if CarFactory._cache.size() != cache_size:   # a new car added materials
		_find_bent()
		_send_bend()
	if bend_power != Vector2.ZERO:
		road_length += amount
		var side := (sin(road_length / 170.0) + 0.6 * sin(road_length / 97.0 + 1.0)) / 1.6
		bend = Vector2(side * bend_power.x, sin(road_length / 230.0) * bend_power.y)
		_send_bend()

func set_mood(index: int, instant := false) -> String:
	goal = moods[index % moods.size()]
	start = now.duplicate()
	blend = 0.0
	if instant:
		blend = 1.0
		now = goal.duplicate()
		_apply()
	return goal["title"]

func update_mood(delta: float) -> void:
	if blend >= 1.0:
		return
	var before := int(blend * 24.0)
	blend = minf(1.0, blend + delta / 6.0)
	if int(blend * 24.0) == before:
		return   # the sky is only redrawn 24 times per change, not every frame
	for key: String in goal:
		if key != "title":
			now[key] = lerp(start[key], goal[key], smoothstep(0.0, 1.0, blend))
	_apply()

func _apply() -> void:
	var horizon: Color = now["horizon"]
	horizon = horizon.darkened(horizon_dim)
	var lit: float = now["lit"]
	sky_material.set_shader_parameter("top_color", now["top"])
	sky_material.set_shader_parameter("mid_color", now["mid"])
	sky_material.set_shader_parameter("horizon_color", horizon)
	sky_material.set_shader_parameter("stars", now["stars"])
	if land.is_empty():
		sky_material.set_shader_parameter("sun_color", now["sun"])
	else:
		sky_material.set_shader_parameter("hill_color", now["hill"])
	road_material.set_shader_parameter("lamps", lit + (0.4 if land.is_empty() else 0.0))
	for material in tower_materials:
		material.set_shader_parameter("lit", lit)
	environment.ambient_light_color = now["ambient"]
	environment.ambient_light_energy = float(now["ambient_energy"]) * SHADE
	environment.fog_light_color = horizon
	sun.light_color = now["light"]
	sun.light_energy = float(now["energy"]) * SUN_POWER

func set_quality(high: bool) -> void:
	# modern phones have far more pixels than a fast game needs
	var window := get_window().size
	var longest := maxf(float(maxi(window.x, window.y)), 1.0)
	var view := get_viewport()
	view.msaa_3d = Viewport.MSAA_2X if high else Viewport.MSAA_DISABLED
	view.scaling_3d_scale = clampf((1200.0 if high else 850.0) / longest, 0.4, 1.0)
