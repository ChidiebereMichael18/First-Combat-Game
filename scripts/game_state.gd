extends Node

const MENU_PATH := "res://scenes/main_menu.tscn"
const FIGHTER_PATH := "res://scenes/fighter.tscn"
const STORY_PATH := "res://scenes/story_world.tscn"
const ROUNDS_TO_WIN := 2

# Edit these to your real arena files. Arenas whose file doesn't exist are hidden from the menu.
const ARENAS := [
	{"name": "Waterfall Courtyard", "path": "res://scenes/arena2.tscn"},
	{"name": "Temple Stage",        "path": "res://scenes/arena3.tscn"},
]

const CHARACTERS := [
	{"name": "Ninja (Air)",       "path": "res://assets/models/Ch24_nonPBR.fbx",              "element": 0},
	{"name": "Abe (Air)",         "path": "res://assets/characters/abe.fbx",                  "element": 0},
	{"name": "Kachujin (Water)",  "path": "res://assets/characters/Kachujin G Rosales.fbx",   "element": 1},
	{"name": "Lola (Earth)",      "path": "res://assets/characters/Lola B Styperek.fbx",      "element": 2},
	{"name": "Exo Red (Fire)",    "path": "res://assets/characters/exo_red.fbx",              "element": 3},
	{"name": "Knight D (Fire)",   "path": "res://assets/characters/Knight D Pelegrini.fbx",   "element": 3},
]

var arena_index := 0
var story_chapter := 0      # 0 Republic City, 1 Northern Water Tribe, 2 Ba Sing Se, 3 Fire Nation
var team_size := 1          # fighters per side, 1 to 4
var player_element := 3     # 0 air, 1 water, 2 earth, 3 fire
var player_character := 0   # index into CHARACTERS
var difficulty := 1         # 0 easy, 1 normal, 2 hard
var master_volume := 0.8
var sfx_volume := 0.85
var music_volume := 0.55
var quality := 2            # 0 low (phones), 1 medium, 2 high
var menu_start := "title"
var wins := [0, 0]
var round_number := 1
var touch_mode := 0         # 0 auto, 1 on, 2 off

func _ready() -> void:
	load_settings()
	apply_settings()


func available_arenas() -> Array:
	var out: Array = []
	for i in ARENAS.size():
		if ResourceLoader.exists(ARENAS[i]["path"]):
			out.append(i)
	return out


func touch_enabled() -> bool:
	if touch_mode == 1:
		return true
	if touch_mode == 2:
		return false
	return DisplayServer.is_touchscreen_available() or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")

func arena_paths() -> Array:
	var out: Array = []
	for a in ARENAS:
		out.append(a["path"])
	return out


func current_arena_path() -> String:
	var idx := clampi(arena_index, 0, ARENAS.size() - 1)
	return ARENAS[idx]["path"]


func reset_match() -> void:
	wins = [0, 0]
	round_number = 1


func apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))
	if has_node("/root/Audio"):
		get_node("/root/Audio").call("apply_volumes")
	var vp := get_viewport()
	match quality:
		0:
			vp.scaling_3d_scale = 0.67
			vp.msaa_3d = Viewport.MSAA_DISABLED
		1:
			vp.scaling_3d_scale = 0.85
			vp.msaa_3d = Viewport.MSAA_2X
		_:
			vp.scaling_3d_scale = 1.0
			vp.msaa_3d = Viewport.MSAA_2X


func save_settings() -> void:
	var cf := ConfigFile.new()
	cf.set_value("settings", "master_volume", master_volume)
	cf.set_value("settings", "sfx_volume", sfx_volume)
	cf.set_value("settings", "music_volume", music_volume)
	cf.set_value("settings", "quality", quality)
	cf.set_value("choices", "player_element", player_element)
	cf.set_value("choices", "player_character", player_character)
	cf.set_value("choices", "difficulty", difficulty)
	cf.set_value("settings", "touch_mode", touch_mode)
	cf.save("user://settings.cfg")


func load_settings() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://settings.cfg") != OK:
		return
	master_volume = cf.get_value("settings", "master_volume", master_volume)
	sfx_volume = cf.get_value("settings", "sfx_volume", sfx_volume)
	music_volume = cf.get_value("settings", "music_volume", music_volume)
	quality = cf.get_value("settings", "quality", quality)
	player_element = cf.get_value("choices", "player_element", player_element)
	player_character = cf.get_value("choices", "player_character", player_character)
	difficulty = cf.get_value("choices", "difficulty", difficulty)
	touch_mode = cf.get_value("settings", "touch_mode", touch_mode)
