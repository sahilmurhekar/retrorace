class_name CarFactory
extends RefCounted

# the 20 cars in the store, built from the shapes below plus CarCatalog.EXTRA
static var CARS: Array = CarCatalog.build(SHAPES)

# Body, cabin and roof are lofted from stations: [z, half width, bottom, top].
# The front of every car points to -z.
const SHAPES := [
	{   # 0 sports car
		"square": 3.4,
		"body": [[-2.1, 0.70, 0.32, 0.52], [-1.9, 0.86, 0.28, 0.62], [-1.2, 0.95, 0.26, 0.80], [-0.4, 0.90, 0.26, 0.86], [0.5, 0.92, 0.26, 0.90], [1.3, 0.99, 0.28, 1.00], [1.85, 0.95, 0.34, 0.98], [2.0, 0.88, 0.42, 0.92]],
		"cabin": [[-0.95, 0.55, 0.70, 0.80], [-0.3, 0.66, 0.70, 1.18], [0.25, 0.66, 0.70, 1.30], [0.8, 0.62, 0.70, 1.22], [1.5, 0.50, 0.70, 0.98]],
		"roof": [[-0.2, 0.50, 1.10, 1.23], [0.25, 0.54, 1.15, 1.335], [0.8, 0.50, 1.10, 1.25]],
		"wheel": 0.37, "track": 0.86, "axles": [-1.3, 1.25],
		"tail": [0.76, 2.0, 0.66], "wing": [1.28, 1.75, 1.9],
	},
	{   # 1 long sedan
		"square": 4.2,
		"body": [[-2.2, 0.78, 0.34, 0.66], [-2.0, 0.90, 0.30, 0.80], [-1.0, 0.94, 0.28, 0.88], [0.2, 0.93, 0.28, 0.90], [1.4, 0.95, 0.30, 0.94], [2.0, 0.90, 0.34, 0.92], [2.2, 0.82, 0.42, 0.84]],
		"cabin": [[-0.7, 0.60, 0.70, 0.86], [-0.1, 0.70, 0.70, 1.34], [0.7, 0.70, 0.70, 1.38], [1.5, 0.58, 0.70, 0.92]],
		"roof": [[-0.05, 0.56, 1.20, 1.38], [0.3, 0.60, 1.20, 1.425], [0.8, 0.56, 1.20, 1.40]],
		"wheel": 0.37, "track": 0.84, "axles": [-1.4, 1.35],
		"tail": [0.70, 2.2, 0.62], "wing": [],
	},
	{   # 2 off-roader
		"square": 6.0,
		"body": [[-2.0, 0.86, 0.50, 1.05], [-1.8, 0.97, 0.46, 1.18], [-0.7, 1.00, 0.45, 1.26], [1.5, 1.00, 0.45, 1.30], [1.95, 0.96, 0.50, 1.26], [2.05, 0.90, 0.56, 1.20]],
		"cabin": [[-0.9, 0.74, 1.00, 1.20], [-0.4, 0.82, 1.00, 1.86], [1.3, 0.82, 1.00, 1.92], [1.75, 0.74, 1.00, 1.30]],
		"roof": [[-0.4, 0.72, 1.70, 1.90], [0.4, 0.76, 1.70, 1.98], [1.35, 0.72, 1.70, 1.95]],
		"wheel": 0.48, "track": 0.90, "axles": [-1.25, 1.25],
		"tail": [1.02, 2.05, 0.72], "wing": [],
	},
	{   # 3 open-wheel racer
		"square": 3.0,
		"body": [[-2.3, 0.14, 0.30, 0.44], [-1.6, 0.20, 0.28, 0.60], [-0.6, 0.34, 0.24, 0.78], [0.1, 0.42, 0.24, 0.82], [0.8, 0.38, 0.24, 1.05], [1.6, 0.24, 0.28, 0.80], [2.0, 0.16, 0.34, 0.62]],
		"cabin": [], "roof": [],
		"wheel": 0.41, "track": 0.86, "axles": [-1.35, 1.35],
		"tail": [0.56, 2.02, 0.14], "wing": [1.12, 1.85, 1.7],
	},
	{   # 4 grand tourer
		"square": 3.0,
		"body": [[-2.2, 0.66, 0.28, 0.46], [-1.9, 0.90, 0.24, 0.60], [-1.25, 1.00, 0.22, 0.80], [-0.4, 0.91, 0.22, 0.80], [0.5, 0.93, 0.22, 0.86], [1.3, 1.04, 0.24, 0.98], [1.9, 0.98, 0.32, 0.92], [2.1, 0.90, 0.40, 0.84]],
		"cabin": [[-1.0, 0.52, 0.62, 0.74], [-0.35, 0.62, 0.62, 1.10], [0.15, 0.62, 0.62, 1.20], [0.9, 0.54, 0.62, 1.08], [1.7, 0.38, 0.62, 0.90]],
		"roof": [[-0.25, 0.44, 1.00, 1.14], [0.15, 0.48, 1.00, 1.235], [0.8, 0.42, 1.00, 1.12]],
		"wheel": 0.38, "track": 0.90, "axles": [-1.3, 1.3],
		"tail": [0.68, 2.1, 0.70], "wing": [1.20, 1.85, 2.0],
	},
	{   # 5 wedge
		"square": 5.0,
		"body": [[-2.3, 0.72, 0.26, 0.36], [-1.4, 0.94, 0.22, 0.62], [-0.5, 0.95, 0.22, 0.80], [0.6, 0.98, 0.22, 0.90], [1.6, 1.02, 0.26, 0.98], [2.1, 0.98, 0.38, 0.94]],
		"cabin": [[-1.1, 0.60, 0.55, 0.68], [-0.2, 0.64, 0.60, 1.14], [0.4, 0.62, 0.60, 1.18], [1.6, 0.52, 0.60, 0.98]],
		"roof": [[-0.15, 0.48, 1.00, 1.165], [0.4, 0.48, 1.00, 1.215], [0.9, 0.42, 1.00, 1.13]],
		"wheel": 0.39, "track": 0.89, "axles": [-1.35, 1.3],
		"tail": [0.78, 2.1, 0.86], "wing": [1.16, 1.95, 1.8],
	},
]

const DECAL_CODE := """shader_type spatial;
render_mode unshaded, blend_mix, shadows_disabled;
uniform vec4 tint : source_color = vec4(0.0, 0.0, 0.0, 0.6);
void fragment() {
	vec2 d = abs(UV - 0.5) * 2.0;
	float soft = (1.0 - smoothstep(0.35, 1.0, d.x)) * (1.0 - smoothstep(0.4, 1.0, d.y));
	ALBEDO = tint.rgb;
	ALPHA = tint.a * soft;
}"""

static var _cache := {}
static var _decal_shader: Shader

# Merges small meshes. All plain and glowing colours share one material, so a
# whole vehicle is drawn in about two calls.
class Kit:
	const SHARED_CODE := """shader_type spatial;
varying vec3 tint;
varying float power;
void vertex() {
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
	static var shared: ShaderMaterial

	var tools := {}
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var finish := PackedVector2Array()
	var faces := PackedInt32Array()

	func add(mesh: Mesh, material: Material, place := Transform3D.IDENTITY) -> void:
		if material is StandardMaterial3D and material.cull_mode == BaseMaterial3D.CULL_BACK:
			_merge(mesh, material, place)
			return
		if not tools.has(material):
			var fresh := SurfaceTool.new()
			fresh.begin(Mesh.PRIMITIVE_TRIANGLES)
			fresh.set_material(material)
			tools[material] = fresh
		var tool: SurfaceTool = tools[material]
		tool.append_from(mesh, 0, place)

	func _merge(mesh: Mesh, material: StandardMaterial3D, place: Transform3D) -> void:
		var arrays := mesh.surface_get_arrays(0)
		var new_points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var new_normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		var new_faces: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var first := points.size()
		points.append_array(place * new_points)
		normals.append_array(Transform3D(place.basis, Vector3.ZERO) * new_normals)
		var color := material.albedo_color
		color.a = 0.0
		if material.emission_enabled:
			color = material.emission
			color.a = clampf(material.emission_energy_multiplier / 4.0, 0.0, 1.0)
		var new_colors := PackedColorArray()
		new_colors.resize(new_points.size())
		new_colors.fill(color)
		colors.append_array(new_colors)
		var new_finish := PackedVector2Array()
		new_finish.resize(new_points.size())
		new_finish.fill(Vector2(material.roughness, material.metallic))
		finish.append_array(new_finish)
		for i in new_faces.size():
			new_faces[i] += first
		faces.append_array(new_faces)

	func box(size: Vector3, material: Material, at: Vector3, turn := Vector3.ZERO) -> void:
		var mesh := BoxMesh.new()
		mesh.size = size
		add(mesh, material, Transform3D(Basis.from_euler(turn), at))

	func tube(radius: float, height: float, material: Material, at: Vector3, turn := Vector3.ZERO, tip := -1.0) -> void:
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = radius
		mesh.top_radius = radius if tip < 0.0 else tip
		mesh.height = height
		mesh.radial_segments = 14
		mesh.rings = 1
		add(mesh, material, Transform3D(Basis.from_euler(turn), at))

	func ball(radius: float, material: Material, at: Vector3) -> void:
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 14
		mesh.rings = 7
		add(mesh, material, Transform3D(Basis.IDENTITY, at))

	func decal(size: Vector2, material: Material, at: Vector3) -> void:
		var mesh := PlaneMesh.new()
		mesh.size = size
		add(mesh, material, Transform3D(Basis.IDENTITY, at))

	func bake() -> ArrayMesh:
		var mesh := ArrayMesh.new()
		if not points.is_empty():
			if shared == null:
				var shader := Shader.new()
				shader.code = SHARED_CODE
				shared = ShaderMaterial.new()
				shared.shader = shader
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = points
			arrays[Mesh.ARRAY_NORMAL] = normals
			arrays[Mesh.ARRAY_COLOR] = colors
			arrays[Mesh.ARRAY_TEX_UV] = finish
			arrays[Mesh.ARRAY_INDEX] = faces
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			mesh.surface_set_material(0, shared)
		for tool: SurfaceTool in tools.values():
			tool.commit(mesh)
		return mesh

# ---------------------------------------------------------------- materials

static func matte(hex: String, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	var key := "matte%s%.2f%.2f" % [hex, rough, metal]
	if not _cache.has(key):
		var made := StandardMaterial3D.new()
		made.albedo_color = Color(hex)
		made.roughness = rough
		made.metallic = metal
		_cache[key] = made
	return _cache[key]

static func lacquer(hex: String) -> StandardMaterial3D:
	return matte(hex, 0.24, 0.4)

static func glass() -> StandardMaterial3D:
	return matte("0b0d1a", 0.06, 0.55)

static func glow(hex: String, energy := 2.4) -> StandardMaterial3D:
	var key := "glow%s%.2f" % [hex, energy]
	if not _cache.has(key):
		var made := StandardMaterial3D.new()
		made.albedo_color = Color.BLACK
		made.emission_enabled = true
		made.emission = Color(hex)
		made.emission_energy_multiplier = energy
		_cache[key] = made
	return _cache[key]

static func decal(tint: Color) -> ShaderMaterial:
	var key := "decal" + tint.to_html()
	if not _cache.has(key):
		if _decal_shader == null:
			_decal_shader = Shader.new()
			_decal_shader.code = DECAL_CODE
		var made := ShaderMaterial.new()
		made.shader = _decal_shader
		made.set_shader_parameter("tint", tint)
		_cache[key] = made
	return _cache[key]

# ---------------------------------------------------------------- geometry

static func _blend(stations: Array, i: int, t: float) -> PackedFloat32Array:
	var last := stations.size() - 1
	var a: Array = stations[maxi(i - 1, 0)]
	var b: Array = stations[i]
	var c: Array = stations[mini(i + 1, last)]
	var d: Array = stations[mini(i + 2, last)]
	var row := PackedFloat32Array()
	row.append(lerpf(b[0], c[0], t))
	for k in range(1, 4):
		row.append(cubic_interpolate(b[k], c[k], a[k], d[k], t))
	return row

# Sweeps a rounded rectangle through the stations. A higher "square" gives
# a boxier section.
static func loft_mesh(stations: Array, square := 3.4, steps := 4) -> ArrayMesh:
	const RING := 24
	var rows: Array[PackedFloat32Array] = []
	var last := stations.size() - 1
	for i in last:
		for s in steps:
			rows.append(_blend(stations, i, float(s) / steps))
	rows.append(_blend(stations, last, 0.0))

	var points := PackedVector3Array()
	var faces := PackedInt32Array()
	var bend := 2.0 / square
	for row: PackedFloat32Array in rows:
		var middle := (row[2] + row[3]) / 2.0
		var half := (row[3] - row[2]) / 2.0
		for j in RING:
			var angle := TAU * j / RING
			var c := cos(angle)
			var s := sin(angle)
			points.append(Vector3(
				signf(c) * pow(absf(c), bend) * row[1],
				middle + signf(s) * pow(absf(s), bend) * half,
				row[0]))
	for i in rows.size() - 1:
		for j in RING:
			var a := i * RING + j
			var b := i * RING + (j + 1) % RING
			var d := a + RING
			var c := b + RING
			faces.append_array(PackedInt32Array([a, d, b, b, d, c]))

	# end caps get their own vertices so their edges stay crisp
	for end in 2:
		var row_index := 0 if end == 0 else rows.size() - 1
		var row: PackedFloat32Array = rows[row_index]
		var center := points.size()
		points.append(Vector3(0, (row[2] + row[3]) / 2.0, row[0]))
		for j in RING:
			points.append(points[row_index * RING + j])
		for j in RING:
			var one := center + 1 + j
			var two := center + 1 + (j + 1) % RING
			if end == 0:
				faces.append_array(PackedInt32Array([center, one, two]))
			else:
				faces.append_array(PackedInt32Array([center, two, one]))

	var normals := PackedVector3Array()
	normals.resize(points.size())
	for i in range(0, faces.size(), 3):
		var a := faces[i]
		var b := faces[i + 1]
		var c := faces[i + 2]
		var normal := (points[c] - points[a]).cross(points[b] - points[a])
		normals[a] += normal
		normals[b] += normal
		normals[c] += normal
	for i in normals.size():
		normals[i] = normals[i].normalized()

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = faces
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

static func _wheel_into(kit: Kit, radius: float, width: float, at: Vector3) -> void:
	var turn := Vector3(0, 0, PI / 2.0)
	kit.tube(radius, width, matte("0c0c11", 0.9), at, turn)
	kit.tube(radius * 0.70, width + 0.02, matte("b9bfd0", 0.25, 0.9), at, turn)
	kit.tube(radius * 0.60, width + 0.03, matte("15151d", 0.6), at, turn)
	for i in 3:
		kit.box(Vector3(width + 0.05, radius * 1.24, 0.06), matte("b9bfd0", 0.25, 0.9), at, Vector3(i * PI / 3.0, 0, 0))

static func _piece(parent: Node3D, mesh: Mesh, at := Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.set_meta("piece", true)
	parent.add_child(node)
	return node

static func _stripe(stations: Array) -> Array:
	var made := []
	for s: Array in stations:
		made.append([s[0], 0.09, s[3] - 0.12, s[3] + 0.008])
	return made

# ---------------------------------------------------------------- player cars

static func build_player(style: int) -> Node3D:
	var car := Node3D.new()
	var spec: Dictionary = CARS[style]
	var coat := lacquer(spec["color"])
	var dark := matte("14131c", 0.55)
	var red := glow("ff2438", 3.0)
	var white := glow("fff2d0", 2.6)
	var square: float = spec["square"]
	var tail: Array = spec["tail"]
	var ty: float = tail[0]
	var tz: float = tail[1]
	var tw: float = tail[2]
	var radius: float = spec["wheel"]
	var track: float = spec["track"]
	var axles: Array = spec["axles"]
	var body: Array = spec["body"]
	var stripe: String = spec["stripe"]
	var open: bool = spec["shape"] == 3

	var shell := Kit.new()
	shell.add(loft_mesh(body, square), coat)
	shell.box(Vector3(tw * 2.0, 0.07, 0.06), red, Vector3(0, ty, tz))
	if stripe != "":
		var band := loft_mesh(_stripe(body), 8.0)
		for x: float in ([0.0] if open else [-0.16, 0.16]):
			shell.add(band, lacquer(stripe), Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
	if open:
		for side: float in [-1.0, 1.0]:
			var pod := loft_mesh([[-0.4, 0.14, 0.26, 0.60], [0.1, 0.22, 0.24, 0.68], [1.0, 0.12, 0.26, 0.50]], 4.0)
			shell.add(pod, coat, Transform3D(Basis.IDENTITY, Vector3(side * 0.48, 0, 0)))
			for z: float in axles:
				shell.box(Vector3(0.6, 0.04, 0.08), dark, Vector3(side * 0.5, radius, z))
		shell.ball(0.2, lacquer("ffcf2e"), Vector3(0, 0.98, 0.05))
		shell.box(Vector3(0.06, 0.05, 0.75), dark, Vector3(0, 1.14, -0.15))
		shell.box(Vector3(0.5, 0.05, 0.06), dark, Vector3(0, 1.14, 0.2))
	else:
		for z: float in axles:
			shell.tube(radius + 0.05, track * 2.0 + 0.1, matte("08080c", 0.95), Vector3(0, radius, z), Vector3(0, 0, PI / 2.0))
		shell.box(Vector3(1.5, 0.16, 0.14), dark, Vector3(0, 0.42, tz - 0.02))
		shell.box(Vector3(0.44, 0.13, 0.03), glow("ffe7a8", 0.7), Vector3(0, ty - 0.17, tz + 0.02))
		var front: Array = body[1]
		var nose: float = front[0]
		var nose_half: float = front[1]
		var nose_top: float = front[3]
		for side: float in [-1.0, 1.0]:
			shell.tube(0.07, 0.16, matte("8e94a8", 0.2, 1.0), Vector3(side * 0.42, 0.38, tz + 0.04), Vector3(PI / 2.0, 0, 0))
			shell.box(Vector3(0.36, 0.06, 0.12), white, Vector3(side * nose_half * 0.66, nose_top - 0.12, nose - 0.1))
			shell.box(Vector3(0.05, 0.10, 2.0), dark, Vector3(side * (track + 0.05), 0.30, 0))
	_piece(car, shell.bake())

	var cabin: Array = spec["cabin"]
	if not cabin.is_empty():
		var cockpit := Kit.new()
		cockpit.add(loft_mesh(cabin, square + 0.4), glass())
		_piece(car, cockpit.bake())
		var roof: Array = spec["roof"]
		var top := Kit.new()
		top.add(loft_mesh(roof, square + 1.0), coat)
		if stripe != "":
			var band := loft_mesh(_stripe(roof), 8.0)
			for x: float in [-0.16, 0.16]:
				top.add(band, lacquer(stripe), Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
		if spec["shape"] == 2 or spec["shape"] == 7:
			var first_roof: Array = roof[0]
			for x: float in [-0.45, -0.15, 0.15, 0.45]:
				top.box(Vector3(0.2, 0.12, 0.1), white, Vector3(x, first_roof[3] + 0.12, first_roof[0] + 0.1))
		_piece(car, top.bake())

	var splitter := Kit.new()
	var first: Array = body[0]
	splitter.box(Vector3(1.8, 0.05, 0.45), dark, Vector3.ZERO)
	_piece(car, splitter.bake(), Vector3(0, 0.27, first[0] + 0.12))

	var wing: Array = spec["wing"]
	if not wing.is_empty():
		var span: float = wing[2]
		var blade := Kit.new()
		blade.box(Vector3(span, 0.05, 0.42), dark, Vector3.ZERO, Vector3(-0.12, 0, 0))
		for side: float in [-1.0, 1.0]:
			blade.box(Vector3(0.04, 0.26, 0.5), coat, Vector3(side * span / 2.0, 0.0, 0))
			blade.box(Vector3(0.05, 0.42, 0.14), dark, Vector3(side * (0.1 if open else 0.55), -0.2, 0))
		blade.box(Vector3(span * 0.9, 0.03, 0.03), red, Vector3(0, 0.02, 0.22))
		_piece(car, blade.bake(), Vector3(0, wing[0], wing[1]))

	var tyre := Kit.new()
	_wheel_into(tyre, radius, 0.36 if open else 0.30, Vector3.ZERO)
	var tyre_mesh := tyre.bake()
	for z: float in axles:
		for side: float in [-1.0, 1.0]:
			var wheel := _piece(car, tyre_mesh, Vector3(side * track, radius, z))
			wheel.set_meta("wheel", radius)

	# soft contact shadow and coloured underglow
	var ground := Kit.new()
	var under := Color(spec["glow"] as String)
	under.a = 0.38
	ground.decal(Vector2(2.9, 5.6), decal(Color(0, 0, 0, 0.6)), Vector3(0, 0.02, 0))
	ground.decal(Vector2(3.6, 6.0), decal(under), Vector3(0, 0.03, 0))
	var base := MeshInstance3D.new()
	base.name = "Ground"
	base.mesh = ground.bake()
	car.add_child(base)

	# nitro flames, scaled by the game while boosting
	var flames := Node3D.new()
	flames.name = "Flames"
	flames.position = Vector3(0, 0.4, tz + 0.1)
	flames.visible = false
	car.add_child(flames)
	var jet := Kit.new()
	for side: float in ([0.0] if open else [-0.42, 0.42]):
		jet.tube(0.13, 1.3, glow("36c8ff", 3.0), Vector3(side, 0, 0.65), Vector3(PI / 2.0, 0, 0), 0.0)
		jet.tube(0.07, 0.8, glow("ffffff", 3.0), Vector3(side, 0, 0.42), Vector3(PI / 2.0, 0, 0), 0.0)
	var jet_node := MeshInstance3D.new()
	jet_node.mesh = jet.bake()
	flames.add_child(jet_node)
	return car

# ---------------------------------------------------------------- traffic

static func traffic_types() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for hex: String in ["3d7bff", "f4f4f8", "ff6a2b", "1fc7b6"]:
		list.append({"mesh": _sedan(hex), "size": Vector3(1.9, 1.5, 4.0)})
	for hex: String in ["a25bff", "ffd23d"]:
		list.append({"mesh": _van(hex), "size": Vector3(2.0, 2.1, 4.6)})
	for hex: String in ["f2f0fa", "ff4d5a"]:
		list.append({"mesh": _truck(hex), "size": Vector3(2.3, 3.2, 6.4)})
	list.append({"mesh": _bus("ffa02e"), "size": Vector3(2.3, 2.8, 6.4)})
	for hex: String in ["ff3d81", "4be3ff"]:
		list.append({"mesh": _bike(hex), "size": Vector3(0.7, 1.8, 2.3)})
	return list

static func _finish(kit: Kit, width: float, length: float, light_y: float, wheel: float) -> ArrayMesh:
	var back := length / 2.0
	var red := glow("ff2438", 2.6)
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(0.38, 0.13, 0.05), red, Vector3(side * (width / 2.0 - 0.32), light_y, back + 0.01))
		for z: float in [-length * 0.31, length * 0.31]:
			_wheel_into(kit, wheel, 0.28, Vector3(side * (width / 2.0 - 0.12), wheel, z))
	kit.box(Vector3(width * 0.86, 0.16, 0.14), matte("14131c"), Vector3(0, 0.45, back - 0.02))
	kit.box(Vector3(0.46, 0.14, 0.03), glow("ffe7a8", 0.6), Vector3(0, light_y - 0.2, back + 0.03))
	kit.decal(Vector2(width + 1.0, length + 1.4), decal(Color(0, 0, 0, 0.75)), Vector3(0, 0.02, 0))
	kit.decal(Vector2(width + 0.3, 4.4), decal(Color(1.0, 0.1, 0.2, 0.3)), Vector3(0, 0.03, back + 1.8))
	return kit.bake()

static func _sedan(hex: String) -> ArrayMesh:
	var kit := Kit.new()
	kit.add(loft_mesh([[-2.0, 0.70, 0.35, 0.72], [-1.7, 0.88, 0.30, 0.86], [-0.6, 0.92, 0.30, 0.98], [1.2, 0.93, 0.30, 1.04], [1.85, 0.88, 0.34, 1.02], [2.0, 0.80, 0.42, 0.95]], 4.0, 3), lacquer(hex))
	kit.add(loft_mesh([[-1.0, 0.60, 0.80, 0.90], [-0.3, 0.70, 0.80, 1.45], [0.7, 0.70, 0.80, 1.48], [1.5, 0.60, 0.80, 1.00]], 4.4, 3), glass())
	kit.add(loft_mesh([[-0.25, 0.57, 1.30, 1.49], [0.2, 0.60, 1.30, 1.53], [0.75, 0.57, 1.30, 1.50]], 5.0, 2), lacquer(hex))
	return _finish(kit, 1.86, 4.0, 0.82, 0.36)

static func _van(hex: String) -> ArrayMesh:
	var kit := Kit.new()
	kit.add(loft_mesh([[-2.3, 0.80, 0.42, 0.95], [-2.0, 0.95, 0.38, 1.12], [-1.2, 0.98, 0.36, 1.25], [2.1, 0.98, 0.36, 1.30], [2.3, 0.92, 0.44, 1.24]], 6.0, 3), lacquer(hex))
	kit.add(loft_mesh([[-1.4, 0.76, 1.00, 1.20], [-0.7, 0.84, 1.00, 1.98], [1.9, 0.84, 1.00, 2.02], [2.2, 0.78, 1.00, 1.30]], 6.0, 3), glass())
	kit.add(loft_mesh([[-0.7, 0.74, 1.80, 2.02], [0.6, 0.78, 1.80, 2.09], [1.95, 0.74, 1.80, 2.05]], 6.0, 2), lacquer(hex))
	return _finish(kit, 1.96, 4.6, 1.02, 0.42)

static func _truck(hex: String) -> ArrayMesh:
	var kit := Kit.new()
	var steel := matte("8e94a8", 0.35, 0.8)
	kit.add(loft_mesh([[-3.2, 1.00, 0.50, 2.35], [-2.9, 1.08, 0.45, 2.60], [-2.0, 1.08, 0.45, 2.70]], 9.0, 2), lacquer("3d5bd0"))
	kit.add(loft_mesh([[-1.85, 1.14, 0.90, 3.20], [3.15, 1.14, 0.90, 3.20]], 18.0, 1), matte(hex, 0.45, 0.1))
	kit.box(Vector3(1.6, 0.3, 6.0), matte("14131c"), Vector3(0, 0.72, 0))
	kit.box(Vector3(0.03, 2.1, 0.03), matte("14131c"), Vector3(0, 2.05, 3.17))
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(0.05, 2.0, 0.05), steel, Vector3(side * 0.35, 2.05, 3.18))
		kit.box(Vector3(0.03, 0.08, 4.8), glow("ff8a3c", 1.6), Vector3(side * 1.15, 1.1, 0.65))
		kit.box(Vector3(0.22, 0.07, 0.04), glow("ff2438", 2.4), Vector3(side * 0.8, 3.08, 3.17))
	return _finish(kit, 2.28, 6.4, 0.72, 0.46)

static func _bus(hex: String) -> ArrayMesh:
	var kit := Kit.new()
	kit.add(loft_mesh([[-3.2, 1.05, 0.45, 2.50], [-3.0, 1.12, 0.40, 2.75], [2.9, 1.12, 0.40, 2.80], [3.18, 1.06, 0.45, 2.70]], 10.0, 2), lacquer(hex))
	for side: float in [-1.0, 1.0]:
		for i in 6:
			kit.box(Vector3(0.03, 0.65, 0.78), glow("ffcf8a", 0.9), Vector3(side * 1.12, 1.95, -2.3 + i * 0.92))
	kit.box(Vector3(1.6, 0.7, 0.04), glow("ffcf8a", 0.8), Vector3(0, 2.0, 3.18))
	kit.box(Vector3(1.0, 0.18, 0.05), glow("4be3ff", 2.0), Vector3(0, 2.52, 3.17))
	return _finish(kit, 2.26, 6.4, 0.95, 0.46)

static func _bike(hex: String) -> ArrayMesh:
	var kit := Kit.new()
	var suit := matte("3a3560", 0.5)
	kit.add(loft_mesh([[-0.9, 0.10, 0.65, 0.95], [-0.4, 0.20, 0.50, 1.10], [0.3, 0.18, 0.55, 0.98], [1.0, 0.07, 0.85, 1.05]], 3.0, 3), lacquer(hex))
	kit.add(loft_mesh([[-0.35, 0.18, 1.10, 1.50], [0.05, 0.26, 1.00, 1.58], [0.45, 0.20, 0.90, 1.30]], 3.0, 3), suit)
	kit.ball(0.19, lacquer(hex), Vector3(0, 1.68, -0.25))
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(0.12, 0.5, 0.18), suit, Vector3(side * 0.22, 0.78, 0.2), Vector3(0.5, 0, 0))
		kit.box(Vector3(0.09, 0.09, 0.55), suit, Vector3(side * 0.27, 1.25, -0.45), Vector3(0.35, 0, 0))
	for z: float in [-0.8, 0.8]:
		_wheel_into(kit, 0.36, 0.16, Vector3(0, 0.36, z))
	kit.box(Vector3(0.24, 0.09, 0.05), glow("ff2438", 3.0), Vector3(0, 0.96, 1.02))
	kit.decal(Vector2(1.4, 3.2), decal(Color(0, 0, 0, 0.7)), Vector3(0, 0.02, 0))
	kit.decal(Vector2(1.0, 3.2), decal(Color(1.0, 0.1, 0.2, 0.3)), Vector3(0, 0.03, 2.2))
	return kit.bake()

# ---------------------------------------------------------------- pickups

static func pickup_meshes() -> Dictionary:
	var face := Vector3(PI / 2.0, 0, 0)
	var coin := Kit.new()
	coin.tube(0.46, 0.12, glow("ffa41f", 2.2), Vector3.ZERO, face)
	coin.tube(0.34, 0.15, glow("ffe08a", 2.2), Vector3.ZERO, face)
	coin.box(Vector3(0.1, 0.34, 0.18), glow("ff7a1f", 2.0), Vector3.ZERO)
	var nitro := Kit.new()
	nitro.tube(0.30, 0.85, glow("22a8ff", 2.2), Vector3.ZERO)
	nitro.tube(0.31, 0.16, glow("e8fbff", 2.2), Vector3.ZERO)
	nitro.tube(0.13, 0.22, matte("b9bfd0", 0.25, 0.9), Vector3(0, 0.52, 0))
	var shield := Kit.new()
	shield.ball(0.34, glow("c86bff", 2.2), Vector3.ZERO)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.48
	ring.outer_radius = 0.58
	ring.rings = 24
	ring.ring_segments = 8
	shield.add(ring, glow("f0d6ff", 2.2), Transform3D(Basis.from_euler(face), Vector3.ZERO))
	return {"coin": coin.bake(), "nitro": nitro.bake(), "shield": shield.bake()}
