class_name SaveStore
extends RefCounted

const PATH := "user://save.cfg"
const TEMP := "user://save.tmp"
const BACKUP := "user://save.bak"
const SECTION := "player"
const STARTER := [0, 1]   # maps every player owns: Neon City and Green Pass

var coins := 0
var best := 0
var runs: Array = []
var owned: Array = [0]
var selected := 0
var maps: Array = STARTER.duplicate()
var map := 0
var mission := 0
var tokens: Array = []   # purchases already paid out
var music_on := true
var sfx_on := true
var vibration := true
var show_fps := false
var sensitivity := 1.0   # steering: 0.4 to 2.0
var quality := 1   # 0 = battery saver, 1 = high

func read() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) != OK:
		file = ConfigFile.new()
		if file.load(BACKUP) != OK:
			return   # first launch
	var old_sound: bool = file.get_value(SECTION, "sound", true)
	coins = maxi(0, int(file.get_value(SECTION, "coins", 0)))
	best = maxi(0, int(file.get_value(SECTION, "best", 0)))
	runs = file.get_value(SECTION, "runs", [])
	mission = maxi(0, int(file.get_value(SECTION, "mission", 0)))
	tokens = file.get_value(SECTION, "tokens", [])
	music_on = file.get_value(SECTION, "music", old_sound)
	sfx_on = file.get_value(SECTION, "sfx", old_sound)
	vibration = file.get_value(SECTION, "vibration", true)
	show_fps = file.get_value(SECTION, "show_fps", false)
	sensitivity = clampf(float(file.get_value(SECTION, "sensitivity", 1.0)), 0.4, 2.0)
	quality = clampi(int(file.get_value(SECTION, "quality", 1)), 0, 1)
	owned = _clean(file.get_value(SECTION, "owned", []), [0], CarFactory.CARS.size())
	selected = int(file.get_value(SECTION, "selected", 0))
	if selected not in owned:
		selected = 0
	maps = _clean(file.get_value(SECTION, "maps", []), STARTER, MapCatalog.MAPS.size())
	map = int(file.get_value(SECTION, "map", 0))
	if map not in maps:
		map = 0

# keeps only valid, unique row numbers, on top of the free ones
func _clean(saved: Array, free: Array, count: int) -> Array:
	var made := free.duplicate()
	for entry in saved:
		var index := int(entry)
		if index >= 0 and index < count and index not in made:
			made.append(index)
	return made

# writes to a temporary file first, so a crash mid-save cannot lose progress
func write() -> void:
	var file := ConfigFile.new()
	var values := {
		"coins": coins, "best": best, "runs": runs, "owned": owned,
		"selected": selected, "maps": maps, "map": map,
		"mission": mission, "tokens": tokens,
		"music": music_on, "sensitivity": sensitivity, "sfx": sfx_on, "show_fps": show_fps, "vibration": vibration, "quality": quality,
	}
	for key: String in values:
		file.set_value(SECTION, key, values[key])
	var error := file.save(TEMP)
	if error != OK:
		push_warning("Could not save: %s" % error_string(error))
		return
	if FileAccess.file_exists(PATH):
		DirAccess.copy_absolute(PATH, BACKUP)
	error = DirAccess.rename_absolute(TEMP, PATH)
	if error != OK:
		push_warning("Could not replace save: %s" % error_string(error))

func add_run(points: int) -> void:
	best = maxi(best, points)
	runs.push_front(points)
	if runs.size() > 10:
		runs.resize(10)
