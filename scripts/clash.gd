class_name Clash
extends RefCounted

# Element numbers: 0 air, 1 water, 2 earth, 3 fire, 4 metal
# Balanced elemental cycle:
#   Water -> Fire (quenches flames)
#   Fire  -> Air, Metal (burns wind & melts steel)
#   Air   -> Earth (deflects/erodes rock)
#   Earth -> Water (dams/shatters waves & ice)
#   Metal -> Earth, Water (slices through stone & ice)
const BEATS := {
	0: [2],      # air beats earth
	1: [3],      # water beats fire
	2: [1],      # earth beats water
	3: [0, 4],   # fire beats air and melts metal
	4: [2, 1],   # metal slices earth and ice/water
}


static func beats(attacker: int, defender: int) -> bool:
	if not BEATS.has(attacker):
		return false
	return defender in BEATS[attacker]


# Returns a named elemental reaction when two different elements collide
static func reaction(a: int, b: int) -> String:
	if a == b or a < 0 or b < 0:
		return ""
	var lo := mini(a, b)
	var hi := maxi(a, b)
	if hi == 4:
		return "sparks" if lo == 3 else "clang"
	if lo == 1 and hi == 3:
		return "steam"    # water + fire
	if lo == 2 and hi == 3:
		return "lava"     # earth + fire
	if lo == 0 and hi == 1:
		return "frost"    # air + water
	if lo == 0 and hi == 3:
		return "blaze"    # air + fire
	if lo == 0 and hi == 2:
		return "dust"     # air + earth
	if lo == 1 and hi == 2:
		return "mud"      # water + earth
	return ""
