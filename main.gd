extends Node3D

enum State { MENU, COUNTDOWN, DRIVE, CRASHED }

# speed: metres per second; multiply by 3.6 for km/h
const START_SPEED := 26.0
const GAIN_START := 1.7    # speed gained each second at the start
const GAIN_END := 0.7      # speed gained each second near the car's top speed
const NITRO_PACE := 1.45
# camera: 1.0 = the old close view, 0.6 = everything about 60% of that size
const CAMERA_ZOOM := 0.6

# traffic: grows from the first value to the second over DENSITY_TIME seconds
const DENSITY_TIME := 120.0
const ROW_TIME_START := 1.35   # seconds between rows of traffic
const ROW_TIME_END := 0.42
const PAIR_CHANCE := 0.5       # chance of two vehicles in a row at full density
const TRIPLE_CHANCE := 0.25    # chance of three

const LIMIT := 7.4
const RAIL := 7.05             # the car's side meets the rail here: game over
const RAIL_WARNING := 6.5
const SPAWN_Z := -135.0
const TRAFFIC_RATE := 0.75     # how fast traffic closes in, compared with the road
const MISSIONS := [
	["coins", 20, "Collect %s Retros in one run"],
	["close", 8, "Make %s close calls in one run"],
	["distance", 2500, "Drive %s metres in one run"],
	["score", 1500, "Score %s points in one run"],
]
const SHIELD_CODE := """shader_type spatial;
render_mode unshaded, blend_add, shadows_disabled;
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = vec3(0.75, 0.4, 1.0);
	ALPHA = min(rim + 0.14, 1.0);
}"""

class Vehicle:
	var node: MeshInstance3D
	var blinker: MeshInstance3D
	var size: Vector3
	var lane := 0
	var open_lane := 0   # the lane its row leaves free; it never turns into it
	var nearest := 99.0
	var passed := false
	var decided := false
	var turn := 0
	var wait := 0.0

class Pickup:
	var node: MeshInstance3D
	var kind := ""

var save := SaveStore.new()
var world: RaceWorld
var audio: GameAudio
var hud: GameHud
var billing: StoreBilling
var camera: Camera3D
var look := Vector3(0, 1, -6)
var rig: Node3D
var car: Node3D
var flames: Node3D
var bubble: MeshInstance3D
var pieces: Array[Dictionary] = []
var fire: CPUParticles3D
var blast: CPUParticles3D
var sparks: CPUParticles3D
var streaks: Array[CPUParticles3D] = []

var types: Array[Dictionary] = []
var pickup_meshes := {}
var blinker_mesh: Mesh
var pool := {}
var vehicles: Array[Vehicle] = []
var pickups: Array[Pickup] = []

var state := State.MENU
var paused := false
var clock := 0.0
var countdown := 0.0
var run_time := 0.0
var speed := START_SPEED
var pace := 1.0
var target_x := 0.0
var gap := 10.0
var open_lane := 2
var level := 1
var score := 0.0
var distance := 0.0
var run_coins := 0
var close_calls := 0
var combo := 0
var combo_time := 0.0
var nitro := 0.5
var boost := false
var zoom := 0.0
var kick := 0.0
var tick := 0
var shielded := false
var safe_time := 0.0
var shake := 0.0
var slow_time := 0.0
var result_wait := 0.0
var results := {}
var message := ""
var message_time := 0.0
var touches := {}
var boost_finger := -1
var frame_time := 1.0 / 60.0
var check_time := 0.0
var meter: Label
var meter_time := 0.0
var car_half := 0.95     # the real size of the current car, used for crashes
var car_front := -2.1
var car_back := 2.0

func _ready() -> void:
	var window := get_window()
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	window.content_scale_size = Vector2i(720, 1280)
	get_tree().set_quit_on_go_back(false)
	Input.emulate_touch_from_mouse = true   # lets you test with a mouse
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	save.read()

	# the world comes first: it prepares the shaders every vehicle uses
	world = RaceWorld.new()
	add_child(world)
	_load_map()
	audio = GameAudio.new()
	add_child(audio)

	camera = Camera3D.new()
	camera.near = 0.2
	camera.far = 300.0
	camera.fov = 74
	camera.position = Vector3(3, 2.4, 7.5)
	add_child(camera)

	rig = Node3D.new()
	add_child(rig)
	_make_bubble()
	_make_particles()
	_make_streaks()
	_change_car()

	types = CarFactory.traffic_types()
	pickup_meshes = CarFactory.pickup_meshes()
	var lamp := CarFactory.Kit.new()
	lamp.box(Vector3(0.24, 0.2, 0.08), CarFactory.glow("ffa01f", 3.4), Vector3.ZERO)
	blinker_mesh = lamp.bake()

	hud = GameHud.new()
	add_child(hud)
	hud.setup(save)
	hud.drive_pressed.connect(start_run)
	hud.home_pressed.connect(go_home)
	hud.pause_pressed.connect(set_paused.bind(true))
	hud.resume_pressed.connect(set_paused.bind(false))
	hud.car_changed.connect(_change_car)
	hud.map_changed.connect(_load_map)
	hud.settings_changed.connect(_apply_settings)
	hud.clicked.connect(func() -> void: audio.play("click"))
	if OS.is_debug_build():   # never appears in the release version
		meter = Label.new()
		meter.position = Vector2(6, 2 + hud.top_inset)
		meter.add_theme_font_size_override("font_size", 16)
		meter.add_theme_color_override("font_outline_color", Color.BLACK)
		meter.add_theme_constant_override("outline_size", 5)
		hud.root.add_child(meter)

	billing = StoreBilling.new()
	add_child(billing)
	billing.packs_updated.connect(hud.update_packs)
	billing.purchased.connect(hud.retros_added)
	hud.buy_pack.connect(billing.buy)
	billing.setup(save)

	_apply_settings()
	go_home()
	_warm_up()

func _load_map() -> void:
	var spec: Dictionary = MapCatalog.MAPS[save.map]
	world.load_map(spec["theme"])

func _apply_settings() -> void:
	audio.set_levels(save.music_on, save.sfx_on)
	world.set_quality(save.quality == 1)
	meter.visible = save.show_fps

func _update_meter(real: float) -> void:
	if not meter.visible:
		return
	meter_time -= real
	if meter_time > 0.0:
		return
	meter_time = 0.5
	meter.text = "%d fps | %.1f ms | %d draws | %d%% res | traffic %d%%" % [
		Engine.get_frames_per_second(),
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		int(get_viewport().scaling_3d_scale * 100.0),
		int(_density() * 100.0)]
		
# draws every vehicle once behind the menu, so none of them stutters in mid-race
func _warm_up() -> void:
	var shown: Array[MeshInstance3D] = []
	for type in types:
		shown.append(_take(type["mesh"]))
	for mesh: Mesh in pickup_meshes.values():
		shown.append(_take(mesh))
	for i in shown.size():
		shown[i].position = Vector3((i % 5 - 2) * 3.0, 0, -50.0 - i * 4.0)
	await get_tree().create_timer(0.5).timeout
	for node in shown:
		_give(node)

func _make_bubble() -> void:
	var shader := Shader.new()
	shader.code = SHIELD_CODE
	var material := ShaderMaterial.new()
	material.shader = shader
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	mesh.material = material
	bubble = MeshInstance3D.new()
	bubble.mesh = mesh
	bubble.scale = Vector3(1.7, 1.4, 2.8)
	bubble.position.y = 0.7
	bubble.hide()
	rig.add_child(bubble)

func _particles(amount: int, life: float, size: float, from: Color, to: Color, push: float, gravity: float) -> CPUParticles3D:
	var ball := SphereMesh.new()
	ball.radius = size
	ball.height = size * 2.0
	ball.radial_segments = 8
	ball.rings = 4
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	ball.material = material
	var ramp := Gradient.new()
	ramp.set_color(0, from)
	ramp.set_color(1, to)
	var node := CPUParticles3D.new()
	node.mesh = ball
	node.emitting = false
	node.one_shot = true
	node.amount = amount
	node.lifetime = life
	node.explosiveness = 0.95
	node.direction = Vector3.UP
	node.spread = 180.0
	node.initial_velocity_min = push * 0.3
	node.initial_velocity_max = push
	node.gravity = Vector3(0, gravity, 0)
	node.scale_amount_min = 0.5
	node.scale_amount_max = 1.6
	node.color_ramp = ramp
	add_child(node)
	return node

func _make_particles() -> void:
	fire = _particles(34, 1.0, 0.5, Color(1.0, 0.75, 0.25, 0.9), Color(0.8, 0.1, 0.2, 0.0), 8.0, 2.0)
	blast = _particles(46, 0.7, 0.85, Color(1.0, 0.9, 0.55, 0.9), Color(1.0, 0.25, 0.05, 0.0), 13.0, 3.0)
	sparks = _particles(50, 0.8, 0.07, Color(1.0, 0.9, 0.6, 1.0), Color(1.0, 0.3, 0.1, 0.0), 16.0, -20.0)

# streaks of air beside the road; they never cross the lanes
func _make_streaks() -> void:
	var box := BoxMesh.new()
	box.size = Vector3(0.05, 0.05, 7.0)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(1, 1, 1, 0.35)
	box.material = material
	for side: float in [-1.0, 1.0]:
		var node := CPUParticles3D.new()
		node.mesh = box
		node.amount = 14
		node.lifetime = 0.8
		node.emitting = false
		node.position = Vector3(side * 11.5, 4.0, -70.0)
		node.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		node.emission_box_extents = Vector3(2.5, 3.0, 20.0)
		node.direction = Vector3(0, 0, 1)
		node.spread = 0.0
		node.gravity = Vector3.ZERO
		node.initial_velocity_min = 110.0
		node.initial_velocity_max = 150.0
		add_child(node)
		streaks.append(node)

func _stop_streaks() -> void:
	for node in streaks:
		node.emitting = false

func _burst(node: CPUParticles3D, at: Vector3) -> void:
	node.position = at
	node.restart()

func _change_car() -> void:
	if car:
		car.queue_free()
	car = CarFactory.build_player(save.selected)
	rig.add_child(car)
	flames = car.get_node("Flames")
	pieces.clear()
	for part in car.get_children():
		if part.has_meta("piece"):
			var node: Node3D = part
			pieces.append({"node": node, "home": node.transform, "move": Vector3.ZERO, "spin": Vector3.ZERO})
	# measure the car, so crashes match what is on screen
	var spec: Dictionary = CarFactory.CARS[save.selected]
	var body: Array = spec["body"]
	car_half = _spec("track") + 0.12
	for station: Array in body:
		car_half = maxf(car_half, station[1])
	car_front = body[0][0]
	car_back = body[body.size() - 1][0]

func _spec(key: String) -> float:
	var spec: Dictionary = CarFactory.CARS[save.selected]
	return spec[key]

# ---------------------------------------------------------------- missions

func _mission() -> Dictionary:
	var base: Array = MISSIONS[save.mission % MISSIONS.size()]
	var tier := int(save.mission / float(MISSIONS.size()))
	var amount: int = base[1]
	var target := int(amount * (1.0 + tier * 0.5))
	var line: String = base[2]
	return {"kind": base[0], "target": target, "reward": 100 + save.mission * 20, "text": line % GameHud.commas(target)}

func _mission_line() -> String:
	var mission := _mission()
	return "MISSION: %s (+%d)" % [mission["text"], mission["reward"]]

# ---------------------------------------------------------------- game flow

func _reset() -> void:
	Engine.time_scale = 1.0
	paused = false
	for vehicle in vehicles:
		_give(vehicle.node)
	vehicles.clear()
	for pickup in pickups:
		_give(pickup.node)
	pickups.clear()
	for piece in pieces:
		var node: Node3D = piece["node"]
		node.transform = piece["home"]
	car.rotation = Vector3.ZERO
	car.visible = true
	rig.position = Vector3.ZERO
	camera.h_offset = 0.0
	camera.v_offset = 0.0
	target_x = 0.0
	run_time = 0.0
	speed = START_SPEED
	pace = 1.0
	gap = 10.0
	open_lane = 2
	level = 1
	score = 0.0
	distance = 0.0
	run_coins = 0
	close_calls = 0
	combo = 0
	combo_time = 0.0
	nitro = 0.5
	zoom = 0.0
	kick = 0.0
	shielded = false
	safe_time = 0.0
	shake = 0.0
	message_time = 0.0
	touches.clear()
	_set_boost(false)
	_stop_streaks()
	bubble.hide()
	flames.hide()
	audio.muffled(false)
	hud.flash_screen(Color(1, 1, 1, 0))
	world.road_material.set_shader_parameter("car_x", 0.0)

func go_home() -> void:
	state = State.MENU
	_reset()
	audio.stop_engine()
	world.set_mood(0, true)
	hud.show_menu(_mission_line())

func start_run() -> void:
	_reset()
	state = State.COUNTDOWN
	countdown = 3.0
	world.set_mood(0, true)
	audio.start_engine()
	audio.play("beep")
	hud.show_drive()
	hud.update_drive(0, 0, 0, "")
	hud.update_dial(0.0, 0.0, nitro, false)

func set_paused(value: bool) -> void:
	if state != State.DRIVE and state != State.COUNTDOWN:
		return
	if paused == value:
		return
	paused = value
	touches.clear()
	_set_boost(false)
	_stop_streaks()
	audio.hold_engine(value)
	audio.muffled(value)
	if paused:
		hud.count("")
		hud.go("pause")
	else:
		state = State.COUNTDOWN   # a fresh 3-2-1 before control returns
		countdown = 3.0
		hud.go("drive")

func _notification(what: int) -> void:
	if hud == null:
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		set_paused(true)
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()

func _go_back() -> void:
	if hud.current in ["garage", "maps", "retros"]:
		hud.go(hud.garage_from)
	elif hud.current == "settings":
		hud.go("menu")
	elif paused or hud.current == "results":
		go_home()
	elif state == State.DRIVE or state == State.COUNTDOWN:
		set_paused(true)
	elif state == State.MENU:
		get_tree().quit()

# ---------------------------------------------------------------- input

func _set_boost(value: bool) -> void:
	if value and (nitro < 0.08 or state != State.DRIVE):
		return
	if value and not boost:
		audio.play("boost")
	boost = value
	if not value:
		boost_finger = -1

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_go_back()
			return
		if event.keycode == KEY_P:
			set_paused(not paused)
			return
	if state != State.DRIVE or paused:
		return
	if event is InputEventKey and event.keycode in [KEY_UP, KEY_W, KEY_SPACE] and not event.echo:
		_set_boost(event.pressed)
	elif event is InputEventScreenTouch:
		if event.pressed:
			if hud.over_pause(event.position):
				return
			touches[event.index] = true
			if event.double_tap or touches.size() > 1:
				_set_boost(true)
				boost_finger = event.index
		else:
			touches.erase(event.index)
			if event.index == boost_finger:
				_set_boost(false)
	elif event is InputEventScreenDrag and touches.has(event.index):
		if touches.size() > 1 and event.index == boost_finger:
			return   # the second finger only holds nitro
		var width := get_viewport().get_visible_rect().size.x
		target_x = clampf(target_x + event.relative.x * 16.0 * save.sensitivity / width, -LIMIT, LIMIT)

# ---------------------------------------------------------------- frame

func _process(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01)
	delta = minf(delta, 0.05)
	_update_meter(real)
	if paused:
		return
	clock += delta
	world.update_mood(delta)
	match state:
		State.MENU:
			_menu_frame(delta)
		State.COUNTDOWN:
			_countdown_frame(delta)
		State.DRIVE:
			_drive_frame(delta)
		State.CRASHED:
			_crash_frame(delta, real)

func _spin_wheels(amount: float) -> void:
	for piece in pieces:
		var node: Node3D = piece["node"]
		if node.has_meta("wheel"):
			var radius: float = node.get_meta("wheel")
			node.rotation.x = fmod(node.rotation.x - amount / radius, TAU)

func _aim(at: Vector3, towards: Vector3, delta: float, rate: float) -> void:
	var weight := 1.0 - exp(-rate * delta)
	camera.position = camera.position.lerp(at, weight)
	look = look.lerp(towards, weight)
	camera.look_at(look)

# drops closer to the road as you go faster, and looks into the bends
func _chase(delta: float, rate: float, rush: float) -> void:
	var x := rig.position.x
	var into := world.bend * 1100.0
	var back := 1.0 / CAMERA_ZOOM
	var up := lerpf(1.0, back, 0.45)   # rises less than it pulls back, to stay under the gates
	_aim(
		Vector3(x * 0.75, (6.4 - rush * 1.1 - zoom * 0.5) * up, (12.2 - rush * 1.4 - zoom * 0.6) * back),
		Vector3(x * 0.55 + into.x, 1.4 + into.y, -8), delta, rate)
		
		
func _rush() -> float:
	return clampf((speed - START_SPEED) / 60.0, 0.0, 1.0)

# 0 at the start of a run, 1 when traffic is at its heaviest
func _density() -> float:
	return clampf(run_time / DENSITY_TIME, 0.0, 1.0)

# strong acceleration at first, easing off near this car's top speed
func _gain_speed(delta: float) -> void:
	var top := _spec("top")
	var progress := clampf((speed - START_SPEED) / (top - START_SPEED), 0.0, 1.0)
	speed = minf(top, speed + lerpf(GAIN_START, GAIN_END, progress) * pace * delta)

func _menu_frame(delta: float) -> void:
	world.scroll(START_SPEED * delta)
	_spin_wheels(START_SPEED * delta)
	rig.position.x = sin(clock * 0.7) * 0.4
	car.rotation.y = -cos(clock * 0.7) * 0.02
	camera.fov = lerpf(camera.fov, 66.0, 1.0 - exp(-3.0 * delta))
	_aim(Vector3(sin(clock * 0.3) * 3.6, 2.3 + sin(clock * 0.4) * 0.4, 8.2), Vector3(0, 1.5, -4), delta, 2.0)

func _countdown_frame(delta: float) -> void:
	if vehicles.is_empty():   # a new run rolls in; a resumed one stays frozen
		world.scroll(START_SPEED * delta)
		_spin_wheels(START_SPEED * delta)
	camera.fov = lerpf(camera.fov, 74.0 + _rush() * 16.0, 1.0 - exp(-4.0 * delta))
	_chase(delta, 4.0, _rush())
	var before := ceili(countdown)
	countdown -= delta
	if countdown <= 0.0:
		state = State.DRIVE
		hud.count("")
		audio.play("go")
		_say("GO!", GameHud.SUN)
		return
	hud.count(str(ceili(countdown)))
	if ceili(countdown) != before:
		audio.play("beep")

func _drive_frame(delta: float) -> void:
	run_time += delta
	var steer := Input.get_axis("ui_left", "ui_right")
	if steer == 0.0:
		steer = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A))
	target_x = clampf(target_x + steer * 13.0 * save.sensitivity * delta, -LIMIT, LIMIT)
	safe_time = maxf(0.0, safe_time - delta)

	if boost:
		nitro -= delta / _spec("nitro")
		if nitro <= 0.0:
			nitro = 0.0
			_set_boost(false)
	else:
		nitro = minf(1.0, nitro + delta * 0.03)
	pace = lerpf(pace, NITRO_PACE if boost else 1.0, 1.0 - exp(-6.0 * delta))
	zoom = lerpf(zoom, 1.0 if boost else 0.0, 1.0 - exp(-7.0 * delta))

	_gain_speed(delta)
	var rush := _rush()
	var step := speed * pace * delta
	world.scroll(step)
	_spin_wheels(step)
	distance += step
	score += step * 0.4 * (1.5 if boost else 1.0)

	kick = maxf(0.0, kick - delta * 0.8)
	var next_level := int((speed - START_SPEED) / 8.0) + 1
	if next_level > level:
		level = next_level
		kick = 1.0
		audio.play("go")
		if level % 2 == 1:
			_say(world.set_mood(int(level / 2.0)), GameHud.SUN)
		else:
			_say("SPEED UP!", GameHud.SUN)

	combo_time -= delta
	if combo_time <= 0.0:
		combo = 0

	# steering with a little yaw and body roll
	var old_x := rig.position.x
	rig.position.x = lerpf(old_x, target_x, 1.0 - exp(-_spec("grip") * delta))
	world.road_material.set_shader_parameter("car_x", rig.position.x)
	if absf(rig.position.x) >= RAIL:   # always fatal; a shield does not help here
		_crash("HIT THE BARRIER", true)
		return
	var sideways := clampf((rig.position.x - old_x) / maxf(delta, 0.001), -20.0, 20.0)
	var settle := 1.0 - exp(-12.0 * delta)
	car.rotation.y = lerpf(car.rotation.y, -sideways * 0.018, settle)
	car.rotation.z = lerpf(car.rotation.z, sideways * 0.006, settle)
	car.visible = safe_time <= 0.0 or fmod(safe_time, 0.2) < 0.13
	flames.visible = zoom > 0.05
	flames.scale = Vector3(1, 1, maxf(0.05, zoom * randf_range(0.8, 1.25)))
	bubble.visible = shielded

	gap -= step
	if gap <= 0.0:
		_spawn_row()
	if not _move_vehicles(step * TRAFFIC_RATE, delta):
		return
	_move_pickups(step * TRAFFIC_RATE, delta)

	shake = maxf(0.0, shake - delta * 1.8)
	var rumble := shake + zoom * 0.02 + rush * 0.012
	camera.h_offset = randf_range(-rumble, rumble)
	camera.v_offset = randf_range(-rumble, rumble)
	camera.fov = lerpf(camera.fov, 74.0 + rush * 16.0 + zoom * 8.0 + kick * 5.0, 1.0 - exp(-5.0 * delta))
	_chase(delta, 11.0, rush)
	for node in streaks:
		node.emitting = rush > 0.2 or boost
		node.speed_scale = 0.7 + rush * 0.6 + zoom * 0.4
	audio.drive(speed * pace, zoom)

	message_time = maxf(0.0, message_time - delta)
	tick += 1
	if tick % 3 == 0:   # the display does not need to redraw every frame
		var near_rail := absf(rig.position.x) > RAIL_WARNING
		var status := "TOO CLOSE TO THE EDGE!" if near_rail else (message if message_time > 0.0 else ("SHIELD ON: 1 HIT" if shielded else ""))
		hud.update_drive(int(score), run_coins, combo, status)
		hud.update_dial(speed * pace * 3.6, speed * pace / (_spec("top") * NITRO_PACE), nitro, boost)
	_watch_performance(delta)

# lowers the 3D resolution in small steps until the game holds 60
func _watch_performance(delta: float) -> void:
	frame_time = lerpf(frame_time, delta, 0.05)
	check_time += delta
	if check_time < 1.0:
		return
	check_time = 0.0
	var view := get_viewport()
	if frame_time > 1.0 / 56.0:
		view.scaling_3d_scale = maxf(0.4, view.scaling_3d_scale - 0.08)
		if view.scaling_3d_scale < 0.6:
			view.msaa_3d = Viewport.MSAA_DISABLED

func _say(text: String, color: Color) -> void:
	message = text
	message_time = 1.1
	hud.pop_status(color)

# ---------------------------------------------------------------- traffic

# reuses nodes, so nothing is built while driving
func _take(mesh: Mesh) -> MeshInstance3D:
	if not pool.has(mesh):
		pool[mesh] = []
	var free: Array = pool[mesh]
	var node: MeshInstance3D
	if free.is_empty():
		node = MeshInstance3D.new()
		node.mesh = mesh
		node.extra_cull_margin = 20.0   # bends draw it a little to one side
		add_child(node)
	else:
		node = free.pop_back()
	node.rotation = Vector3.ZERO
	node.show()
	return node

func _give(node: MeshInstance3D) -> void:
	node.hide()
	var free: Array = pool[node.mesh]
	free.append(node)

func _lane_x(lane: int) -> float:
	return (lane - 2) * 3.0

# More rows and fuller rows as time passes. One lane always stays open, and it
# moves by at most one lane per row, so there is always a way through.
func _spawn_row() -> void:
	var density := _density()
	open_lane = clampi(open_lane + randi_range(-1, 1), 0, 4)
	var lanes: Array[int] = []
	for lane in 5:
		if lane != open_lane:
			lanes.append(lane)
	lanes.shuffle()
	var triple := TRIPLE_CHANCE * clampf((density - 0.4) / 0.6, 0.0, 1.0)
	var pair := PAIR_CHANCE * density
	var count := 1
	var pick := randf()
	if pick < triple:
		count = 3
	elif pick < triple + pair:
		count = 2
	for i in count:
		_add_vehicle(lanes[i], SPAWN_Z + randf_range(-1.0, 1.0))
	var seconds := lerpf(ROW_TIME_START, ROW_TIME_END, density) * randf_range(0.85, 1.15)
	gap = maxf(20.0, seconds * speed)

	var roll := randf()
	if roll < 0.34:
		for i in 4:
			_add_pickup("coin", open_lane, SPAWN_Z + 3.6 - i * 2.4)
	elif roll < 0.41:
		_add_pickup("nitro", open_lane, SPAWN_Z)
	elif roll < 0.44 and not shielded:
		_add_pickup("shield", open_lane, SPAWN_Z)

func _add_vehicle(lane: int, z: float) -> void:
	var type: Dictionary = types[randi() % types.size()]
	var vehicle := Vehicle.new()
	vehicle.node = _take(type["mesh"])
	vehicle.size = type["size"]
	vehicle.lane = lane
	vehicle.open_lane = open_lane
	vehicle.node.position = Vector3(_lane_x(lane), 0, z)
	if vehicle.node.get_child_count() == 0:
		var lamp := MeshInstance3D.new()
		lamp.mesh = blinker_mesh
		lamp.extra_cull_margin = 20.0
		vehicle.node.add_child(lamp)
	vehicle.blinker = vehicle.node.get_child(0)
	vehicle.blinker.hide()
	vehicles.append(vehicle)

func _lane_clear(lane: int, z: float) -> bool:
	for other in vehicles:
		if other.lane == lane and absf(other.node.position.z - z) < 10.0:
			return false
	return true

# some cars indicate, then change lane while still far ahead
func _consider_turn(vehicle: Vehicle) -> void:
	vehicle.decided = true
	if level < 2 or vehicle.size.z > 5.0 or randf() > 0.12 + level * 0.02:
		return
	var turn := 1 if randf() < 0.5 else -1
	var lane := vehicle.lane + turn
	if lane < 0 or lane > 4 or lane == vehicle.open_lane:
		return
	if not _lane_clear(lane, vehicle.node.position.z):
		return
	vehicle.lane = lane
	vehicle.turn = turn
	vehicle.wait = 0.7
	vehicle.blinker.position = Vector3(turn * vehicle.size.x * 0.45, 0.95, vehicle.size.z / 2.0 + 0.05)

# returns false when the run has ended
func _move_vehicles(step: float, delta: float) -> bool:
	for vehicle: Vehicle in vehicles.duplicate():
		var node := vehicle.node
		node.position.z += step
		if not vehicle.decided and node.position.z > -108.0:
			_consider_turn(vehicle)
		if vehicle.turn != 0:
			vehicle.wait -= delta
			vehicle.blinker.visible = fmod(clock, 0.3) < 0.17
			if vehicle.wait <= 0.0:
				var goal := _lane_x(vehicle.lane)
				node.position.x = move_toward(node.position.x, goal, 6.0 * delta)
				node.rotation.y = -vehicle.turn * 0.08
				if is_equal_approx(node.position.x, goal):
					vehicle.turn = 0
					node.rotation.y = 0.0
					vehicle.blinker.hide()

		var side := absf(node.position.x - rig.position.x)
		var touch := vehicle.size.x / 2.0 + car_half - 0.04
		var rear := node.position.z + vehicle.size.z / 2.0
		var nose := node.position.z - vehicle.size.z / 2.0
		# the nose is checked where it was before this step, so a fast vehicle
		# can never skip past the car between two frames
		if rear > car_front and nose - step < car_back:
			vehicle.nearest = minf(vehicle.nearest, side)
			if side < touch and safe_time <= 0.0:
				if not _use_shield():
					_crash("CRASHED", false)
					return false
				vehicles.erase(vehicle)
				_give(node)
				continue
		elif nose > car_back and not vehicle.passed:
			vehicle.passed = true
			if vehicle.nearest >= touch and vehicle.nearest < touch + 0.6:
				_close_call()
		if node.position.z > 28.0:
			vehicles.erase(vehicle)
			_give(node)
	return true

func _close_call() -> void:
	close_calls += 1
	combo = mini(combo + 1, 5)
	combo_time = 4.0
	nitro = minf(1.0, nitro + 0.16)
	score += 10 * combo
	_say("CLOSE ONE  +%d" % (10 * combo), GameHud.PINK)
	audio.play("close")
	if save.vibration:
		Input.vibrate_handheld(25)

func _use_shield() -> bool:
	if not shielded:
		return false
	shielded = false
	safe_time = 0.6
	shake = 0.35
	_burst(sparks, rig.position + Vector3(0, 1, -1))
	hud.flash_screen(Color(0.75, 0.4, 1.0, 0.4))
	audio.play("shield")
	_say("SHIELD SAVED YOU", GameHud.CYAN)
	return true

# ---------------------------------------------------------------- pickups

func _add_pickup(kind: String, lane: int, z: float) -> void:
	var pickup := Pickup.new()
	pickup.kind = kind
	pickup.node = _take(pickup_meshes[kind])
	pickup.node.position = Vector3(_lane_x(lane), 0.9, z)
	pickups.append(pickup)

func _move_pickups(step: float, delta: float) -> void:
	for pickup: Pickup in pickups.duplicate():
		var node := pickup.node
		node.position.z += step
		node.position.y = 0.9 + sin(clock * 4.0 + node.position.z * 0.3) * 0.12
		node.rotation.y += delta * 3.5
		var caught := absf(node.position.z) < 2.3 and absf(node.position.x - rig.position.x) < 1.5
		if caught:
			_collect(pickup.kind)
		if caught or node.position.z > 26.0:
			pickups.erase(pickup)
			_give(node)

func _collect(kind: String) -> void:
	match kind:
		"coin":
			run_coins += 1
			audio.play("coin")
		"nitro":
			nitro = minf(1.0, nitro + 0.5)
			audio.play("pickup")
			_say("NITRO", GameHud.CYAN)
		"shield":
			shielded = true
			audio.play("pickup", 0.8)
			_say("SHIELD UP", GameHud.CYAN)

# ---------------------------------------------------------------- crash

# "burst" blows the whole car apart; it is used when the car hits the rail
func _crash(reason: String, burst: bool) -> void:
	state = State.CRASHED
	_set_boost(false)
	_stop_streaks()
	touches.clear()
	car.visible = true
	flames.hide()
	bubble.hide()
	zoom = 0.0
	kick = 0.0
	shake = 1.0 if burst else 0.7
	slow_time = 0.75 if burst else 0.55
	result_wait = 1.7 if burst else 1.5
	Engine.time_scale = 0.3
	hud.flash_screen(Color(1.0, 0.75, 0.45, 0.6))
	hud.update_drive(int(score), run_coins, 0, "")
	audio.stop_engine()
	audio.play("crash", 0.85 if burst else 1.0)
	if save.vibration:
		Input.vibrate_handheld(400 if burst else 250)
	_burst(fire, rig.position + Vector3(0, 1, 0))
	_burst(sparks, rig.position + Vector3(signf(rig.position.x) if burst else 0.0, 0.8, -1.0))
	if burst:
		_burst(blast, rig.position + Vector3(0, 0.9, 0))
	var inward := -signf(rig.position.x) * 5.0 if burst else 0.0
	for i in pieces.size():
		var piece := pieces[i]
		var node: Node3D = piece["node"]
		var from := node.position
		if i == 0 and not burst:   # the shell slides and spins
			piece["move"] = Vector3(randf_range(-2, 2), 3.5, -6)
			piece["spin"] = Vector3(0, randf_range(3.0, 5.0) * (1.0 if randf() < 0.5 else -1.0), 0)
		elif i == 0:   # the shell is thrown up, tumbling
			piece["move"] = Vector3(inward * 0.8, 9.0, -7)
			piece["spin"] = Vector3(randf_range(3, 5), randf_range(-3, 3), -signf(inward) * 5.0)
		else:
			var power := 1.5 if burst else 1.0
			piece["move"] = Vector3(from.x * 6 + inward + randf_range(-4, 4), randf_range(5, 11), from.z * 3 - randf_range(2, 6)) * power
			piece["spin"] = Vector3(randf_range(-8, 8), randf_range(-8, 8), randf_range(-8, 8))
	_bank_run(reason)

func _bank_run(reason: String) -> void:
	var points := int(score)
	var record := points > save.best
	var earned := int(points / 25.0) + run_coins
	var mission := _mission()
	var progress := {"coins": run_coins, "close": close_calls, "distance": int(distance), "score": points}
	var done: int = progress[mission["kind"]]
	var target: int = mission["target"]
	var line := "%s\n%s / %s" % [mission["text"], GameHud.commas(done), GameHud.commas(target)]
	if done >= target:
		var reward: int = mission["reward"]
		earned += reward
		save.mission += 1
		line = "MISSION COMPLETE  +%d\nNext: %s" % [reward, _mission()["text"]]
	save.coins += earned
	save.add_run(points)
	save.write()
	results = {
		"score": points, "record": record, "reason": reason, "distance": int(distance),
		"close": close_calls, "earned": earned, "mission": line,
	}

func _crash_frame(delta: float, real: float) -> void:
	if slow_time > 0.0:
		slow_time -= real
		if slow_time <= 0.0:
			Engine.time_scale = 1.0
	for piece in pieces:
		_fly(piece, delta)
	shake = maxf(0.0, shake - real * 1.4)
	camera.h_offset = randf_range(-shake, shake)
	camera.v_offset = randf_range(-shake, shake)
	# pull towards the middle of the road, so the rail never hides the crash
	var side := -signf(rig.position.x) if absf(rig.position.x) > 3.0 else 1.0
	_aim(rig.position + Vector3(side * 3.2, 3.6, 9.0), rig.position + Vector3(0, 0.8, -3), delta, 2.5)
	if result_wait > 0.0:
		result_wait -= real
		if result_wait <= 0.0:
			hud.show_results(results)

func _fly(piece: Dictionary, delta: float) -> void:
	var node: Node3D = piece["node"]
	var home: Transform3D = piece["home"]
	var move: Vector3 = piece["move"]
	var spin: Vector3 = piece["spin"]
	var ground := 0.0 if home.origin.y < 0.05 else 0.2
	move.y -= 22.0 * delta
	node.position += move * delta
	if node.position.y < ground:
		node.position.y = ground
		move = Vector3(move.x * 0.6, -move.y * 0.4 if move.y < -2.0 else 0.0, move.z * 0.6)
		spin *= 0.6
	node.rotation += spin * delta
	piece["move"] = move
	piece["spin"] = spin
