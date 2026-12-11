class_name Bend
extends RefCounted

# Element numbers: 0 air, 1 water, 2 earth, 3 fire, 4 metal
const AIR := 0
const WATER := 1
const EARTH := 2
const FIRE := 3
const METAL := 4
const RANGE := 45.0   # every shot travels about this far, whatever the element

# Timing of your extra clips (seconds). Tune with the clip lengths printed in the Output panel.
const EARTHBLOCK := {"start": 0.0, "peak": 0.55, "end": 1.5}
# waterBend: fluid hand sweep runs from "start" to "gather", then a snappy push sends the water out
const WATERBEND := {"start": 0.45, "gather": 1.95, "speed": 1.45}

# LIGHT attacks (J or left click): small shots.
#  pat   = shape: single, double, fan3, fan4, ring
#  speed = playback speed multiplier for that element's bending rhythm
#  fire  = how FIRE does this step differently (the kicks throw a spinning fire wheel)
const COMBO := [
	{"clip": "attack",   "start": 0.60, "end": 1.45, "releases": [1.05],       "from": "hand", "dmg": 1.0, "size": 1.0, "pat": "single", "speed": 1.05},
	{"clip": "kick",     "start": 0.40, "end": 1.25, "releases": [0.80],       "from": "foot", "dmg": 1.2, "size": 1.1, "pat": "double", "speed": 1.05,
		"fire": {"kind": "spin", "pat": "single", "scale": 1.5, "speed": 22.0, "damage": 9.0, "knockback": 3.0}},
	{"clip": "uppercut", "start": 0.0,  "end": 0.5,  "releases": [0.30],       "from": "hand", "dmg": 1.1, "size": 1.0, "pat": "single", "speed": 1.05},
	{"clip": "attack",   "start": 0.60, "end": 2.25, "releases": [1.05, 1.80], "from": "hand", "dmg": 1.0, "size": 1.0, "pat": "single", "speed": 1.05},
	{"clip": "kick",     "start": 1.20, "end": 0.20, "releases": [0.80],       "from": "foot", "dmg": 1.3, "size": 1.1, "pat": "ring",   "speed": 1.05,
		"fire": {"kind": "spin", "pat": "single", "scale": 1.9, "speed": 20.0, "damage": 10.0, "knockback": 3.5}},
	{"clip": "uppercut", "start": 0.5,  "end": 1.0,  "releases": [0.80],       "from": "hand", "dmg": 1.2, "size": 1.1, "pat": "fan3",   "speed": 1.05},
]

# Element-specific light combos so each bending style feels distinct
const ELEMENT_COMBOS := [
	# AIR: fast, agile, sweeping gusts
	[
		{"clip": "attack",   "start": 0.60, "end": 1.40, "releases": [1.02],       "from": "hand", "dmg": 1.0, "size": 1.0, "pat": "single", "speed": 1.25},
		{"clip": "kick",     "start": 0.40, "end": 1.20, "releases": [0.78],       "from": "foot", "dmg": 1.15,"size": 1.1, "pat": "double", "speed": 1.22},
		{"clip": "uppercut", "start": 0.0,  "end": 0.52, "releases": [0.30],       "from": "hand", "dmg": 1.1, "size": 1.05,"pat": "fan3",   "speed": 1.20},
		{"clip": "attack",   "start": 0.60, "end": 2.20, "releases": [1.05, 1.80], "from": "hand", "dmg": 1.0, "size": 1.0, "pat": "single", "speed": 1.28},
		{"clip": "kick",     "start": 1.20, "end": 0.20, "releases": [0.78],       "from": "foot", "dmg": 1.3, "size": 1.15,"pat": "ring",   "speed": 1.20},
	],
	# WATER: fluid Tai-Chi circular arcs, flowing water whips & ice fans
	[
		{"clip": "waterBend", "start": 0.45, "end": 1.35, "releases": [1.05],       "from": "hand", "dmg": 1.0,  "size": 1.0, "pat": "single", "speed": 1.45},
		{"clip": "attack",    "start": 0.60, "end": 1.40, "releases": [1.02],       "from": "hand", "dmg": 1.1,  "size": 1.05,"pat": "double", "speed": 1.15},
		{"clip": "waterBend", "start": 1.85, "end": 0.90, "releases": [1.30],       "from": "hand", "dmg": 1.15, "size": 1.1, "pat": "fan3",   "speed": 1.40},
		{"clip": "cast2",     "start": 0.55, "end": 1.50, "releases": [1.00, 1.32], "from": "hand", "dmg": 1.0,  "size": 1.05,"pat": "single", "speed": 1.35},
		{"clip": "uppercut",  "start": 0.0,  "end": 0.58, "releases": [0.32],       "from": "hand", "dmg": 1.25, "size": 1.12,"pat": "ring",   "speed": 1.10},
	],
	# EARTH: martial punches, kicks & uppercuts on Light (magic/earthBlock reserved for Special & Shield!)
	[
		{"clip": "attack",   "start": 0.60, "end": 1.45, "releases": [1.05],       "from": "hand", "dmg": 1.15,"size": 1.05,"pat": "single", "speed": 1.05},
		{"clip": "kick",     "start": 0.40, "end": 1.25, "releases": [0.80],       "from": "foot", "dmg": 1.2, "size": 1.1, "pat": "double", "speed": 1.05},
		{"clip": "uppercut", "start": 0.0,  "end": 0.55, "releases": [0.32],       "from": "hand", "dmg": 1.2, "size": 1.1, "pat": "single", "speed": 1.05},
		{"clip": "attack",   "start": 0.60, "end": 2.25, "releases": [1.05, 1.80], "from": "hand", "dmg": 1.1, "size": 1.05,"pat": "single", "speed": 1.08},
		{"clip": "kick",     "start": 1.20, "end": 0.20, "releases": [0.80],       "from": "foot", "dmg": 1.3, "size": 1.15,"pat": "ring",   "speed": 1.05},
		{"clip": "uppercut", "start": 0.5,  "end": 1.0,  "releases": [0.80],       "from": "hand", "dmg": 1.25,"size": 1.1, "pat": "fan3",   "speed": 1.05},
	],
	# FIRE: martial arts combinations — right punch, left punch, spinning flame kick, rising uppercut
	[
		{"clip": "attack",   "start": 0.60, "end": 2.20, "releases": [1.02, 1.78], "from": "hand", "dmg": 1.0, "size": 1.0, "pat": "single", "speed": 1.22},
		{"clip": "kick",     "start": 0.40, "end": 1.22, "releases": [0.78],       "from": "foot", "dmg": 1.2, "size": 1.05,"pat": "double", "speed": 1.18,
			"fire": {"kind": "spin", "pat": "single", "scale": 1.4, "speed": 24.0, "damage": 9.0, "knockback": 3.0}},
		{"clip": "uppercut", "start": 0.0,  "end": 0.54, "releases": [0.30],       "from": "hand", "dmg": 1.15,"size": 1.05,"pat": "fan3",   "speed": 1.16},
		{"clip": "attack",   "start": 0.60, "end": 1.40, "releases": [1.02],       "from": "hand", "dmg": 1.1, "size": 1.0, "pat": "double", "speed": 1.20},
		{"clip": "kick",     "start": 1.20, "end": 0.20, "releases": [0.78],       "from": "foot", "dmg": 1.3, "size": 1.1, "pat": "ring",   "speed": 1.18,
			"fire": {"kind": "spin", "pat": "single", "scale": 1.7, "speed": 22.0, "damage": 10.0, "knockback": 3.5}},
		{"clip": "uppercut", "start": 0.5,  "end": 1.0,  "releases": [0.80],       "from": "hand", "dmg": 1.25,"size": 1.1, "pat": "fan4",   "speed": 1.18},
	],
	# METAL (Kuvira / Lin Beifong): razor-fast steel strips, spinning saw-discs & whip slashes
	[
		{"clip": "attack",   "start": 0.60, "end": 1.38, "releases": [1.00],       "from": "hand", "dmg": 1.1, "size": 1.0, "pat": "single", "speed": 1.28},
		{"clip": "kick",     "start": 0.40, "end": 1.18, "releases": [0.76],       "from": "foot", "dmg": 1.2, "size": 1.05,"pat": "double", "speed": 1.25},
		{"clip": "attack",   "start": 0.60, "end": 2.15, "releases": [1.02, 1.75], "from": "hand", "dmg": 1.05,"size": 1.0, "pat": "fan3",   "speed": 1.30},
		{"clip": "uppercut", "start": 0.0,  "end": 0.50, "releases": [0.28],       "from": "hand", "dmg": 1.25,"size": 1.1, "pat": "single", "speed": 1.22},
		{"clip": "kick",     "start": 1.20, "end": 0.20, "releases": [0.78],       "from": "foot", "dmg": 1.35,"size": 1.15,"pat": "ring",   "speed": 1.25},
	],
]


static func combo_for(element: int) -> Array:
	if element >= 0 and element < ELEMENT_COMBOS.size():
		return ELEMENT_COMBOS[element]
	return COMBO

# HEAVY attack (H or right click): the power-punch clip, then one big shot of your element
const HEAVY := {"clip": "attack", "start": 2.50, "end": 3.00, "release": 2.75, "dmg": 1.0, "size": 1.0}
const HEAVY_STYLE := [
	{"speed": 32.0, "damage": 12.0, "knockback": 9.0, "scale": 1.85, "knockdown": true},                         # air (heavy horizontal tornado)
	{"kind": "blob", "speed": 18.0, "damage": 14.0, "knockback": 5.0, "scale": 2.2, "knockdown": true},          # water
	{"speed": 15.0, "damage": 16.0, "knockback": 5.0, "scale": 2.1, "knockdown": true},                          # earth
	{"speed": 20.0, "damage": 14.0, "knockback": 5.0, "scale": 2.3, "knockdown": true, "explode": 3.5},          # fire
	{"kind": "lance", "speed": 36.0, "damage": 17.0, "knockback": 5.5, "scale": 1.9, "knockdown": true},         # metal
]

# Base stats per element: air, water, earth, fire, metal
const STATS := [
	{"speed": 35.0, "damage": 5.0,  "knockback": 5.0, "arc": 0.0, "homing": 0.0, "pierce": true},
	{"speed": 20.0, "damage": 6.0,  "knockback": 3.0, "arc": 0.0, "homing": 4.0, "pierce": false},
	{"speed": 20.0, "damage": 8.0,  "knockback": 2.5, "arc": 0.5, "homing": 0.0, "pierce": false},
	{"speed": 26.0, "damage": 8.0,  "knockback": 1.5, "arc": 0.0, "homing": 0.0, "pierce": false},
	{"speed": 38.0, "damage": 9.0,  "knockback": 2.4, "arc": 0.0, "homing": 1.5, "pierce": false},
]

# The styles of J for each element. They cycle on every step of the combo.
const VARIANTS := [
	[{}],   # air
	[   # water: a thick ball, a long whip, an ice crystal
		{"kind": "blob", "speed": 17.0, "damage": 9.0, "knockback": 3.0, "homing": 3.0},
		{"kind": "whip", "speed": 34.0, "damage": 6.0, "knockback": 2.0, "homing": 0.0},
		{"kind": "ice",  "speed": 30.0, "damage": 8.0, "knockback": 2.0, "homing": 0.0},
	],
	[   # earth: clean Avatar-style boulders (fist-sized stone & heavy boulder)
		{"scale": 0.85, "speed": 26.0, "damage": 7.0, "knockback": 1.8},
		{"scale": 1.15, "speed": 22.0, "damage": 9.5, "knockback": 2.6},
	],
	[   # fire: red fire, blue fire, a round fireball
		{},
		{"kind": "blue", "speed": 34.0, "damage": 10.0, "knockback": 2.0},
		{"scale": 1.6, "speed": 22.0, "damage": 10.0, "knockback": 2.5},
	],
	[   # metal: Kuvira steel strip, spinning steel disc, piercing steel lance
		{"kind": "strip", "speed": 40.0, "damage": 8.5, "knockback": 2.0},
		{"kind": "disc",  "speed": 34.0, "damage": 9.5, "knockback": 2.8, "pierce": true},
		{"kind": "lance", "speed": 42.0, "damage": 10.0, "knockback": 2.4},
	],
]


# The shape and style of a light step for this element (fire throws a spinning wheel on kicks)
static func step_style(step: Dictionary, element: int) -> Dictionary:
	var pat: String = step.get("pat", "single")
	var extra := {}
	if element == FIRE and step.has("fire"):
		extra = step["fire"].duplicate()
		pat = extra.get("pat", pat)
	return {"pat": pat, "extra": extra}


# Creates one projectile and adds it to the scene
static func spawn(shooter: Node3D, scene: PackedScene, element: int, aim: Vector3, start: Vector3, floor_y: float, on_floor: bool, dmg: float, size: float, variant: int, extra: Dictionary, target: Node3D) -> Node3D:
	if scene == null:
		return null
	var p = scene.instantiate()
	var s: Dictionary = STATS[element].duplicate()
	s.merge(VARIANTS[element][variant % VARIANTS[element].size()], true)
	s.merge(extra, true)
	var spd: float = s["speed"]
	var kind: String = s.get("kind", "")

	# Everything is set BEFORE add_child, because the projectile reads lifetime in _ready()
	p.element = element
	p.variant = 1 if (kind == "ice" or kind == "blue") else 0
	p.speed = spd
	p.damage = dmg * float(s["damage"])
	p.knockback = s["knockback"]
	p.arc = s["arc"]
	p.homing = s["homing"]
	p.pierce = s["pierce"]
	p.lifetime = float(s.get("range", RANGE)) / spd
	p.knockdown = s.get("knockdown", false)
	p.explode_radius = s.get("explode", 0.0)
	p.direction = aim
	p.shooter = shooter
	p.target = target

	match kind:
		"ice":
			Fx.to_ice(p)
		"blue":
			Fx.recolor_fire(p, Color(0.3, 0.55, 1.0), Color(0.75, 0.92, 1.0))
		"spin":
			Fx.fire_wheel(p)
		"blob":
			var main = p.get_node_or_null("StreamMain")
			var thin = p.get_node_or_null("StreamThin")
			if main != null:
				main.set("length", 1.7)
				main.set("radius", 0.6)
			if thin != null:
				thin.visible = false
		"whip":
			var main2 = p.get_node_or_null("StreamMain")
			var thin2 = p.get_node_or_null("StreamThin")
			if main2 != null:
				main2.set("length", 6.5)
				main2.set("radius", 0.13)
			if thin2 != null:
				thin2.set("length", 5.0)
				thin2.set("radius", 0.07)
		"strip", "disc", "lance":
			Fx.to_metal(p, kind)
	if element == AIR:
		Fx.to_air_vfx(p)
	elif element == EARTH:
		# Always use the new Boulder for Light shots and Big Rock 1B for Heavy shots (no moon rock!)
		var use_scene: PackedScene = Fx.big_rock_scene if (p.knockdown and Fx.big_rock_scene != null) else (Fx.rock_scenes[0] if Fx.rock_scenes.size() > 0 else null)
		if use_scene != null:
			var spin := p.get_node_or_null("Spin")
			if spin != null:
				for c in spin.get_children():
					c.queue_free()
				var r := Fx.make_rock(use_scene, 1.25 if p.knockdown else 1.05, 1.0)
				r.position.y = -0.5
				spin.add_child(r)
	elif element == METAL and kind == "":
		Fx.to_metal(p, "strip")

	# Earth and water come up out of the ground in front of you first
	if (element == EARTH or element == WATER) and on_floor:
		var flat := Vector3(aim.x, 0.0, aim.z).normalized()
		p.rise_time = 0.22
		p.rise_height = maxf(start.y - floor_y, 0.8)
		start = Vector3(start.x, floor_y, start.z) + flat * 1.0

	shooter.get_parent().add_child(p)
	p.global_position = start
	if aim.length() > 0.01:
		p.look_at(p.global_position + aim, Vector3.UP)
	var mult := size * float(s.get("scale", 1.0))
	if element == EARTH:
		p.scale *= mult   # preserve the organic rock shape variation from _ready()
	else:
		p.scale = Vector3.ONE * mult
	if shooter.has_node("/root/Audio"):
		shooter.get_node("/root/Audio").call("shot", element, start)
	return p


# Fires the shape of an attack. `shoot` is a function(aim, origin, dmg, size, variant, extra).
static func pattern(pat: String, aim: Vector3, origin: Vector3, center: Vector3, dmg: float, size: float, variant: int, extra: Dictionary, shoot: Callable) -> void:
	match pat:
		"double":
			var side := aim.cross(Vector3.UP).normalized() * 0.45
			shoot.call(aim, origin + side, dmg * 0.7, size * 0.85, variant, extra)
			shoot.call(aim, origin - side, dmg * 0.7, size * 0.85, variant, extra)
		"fan3":
			for a in [-0.32, 0.0, 0.32]:
				shoot.call(aim.rotated(Vector3.UP, a), origin, dmg * 0.6, size * 0.85, variant, extra)
		"fan4":
			for a in [-0.48, -0.16, 0.16, 0.48]:
				shoot.call(aim.rotated(Vector3.UP, a), origin, dmg * 0.5, size * 0.8, variant, extra)
		"ring":
			var ex := extra.duplicate()
			ex["range"] = 13.0
			ex["speed"] = 20.0
			for i in 8:
				var a := TAU * float(i) / 8.0
				var d := Vector3(sin(a), 0.0, cos(a))
				shoot.call(d, center + d * 0.9, dmg * 0.6, size * 0.8, variant, ex)
		_:
			shoot.call(aim, origin, dmg, size, variant, extra)
