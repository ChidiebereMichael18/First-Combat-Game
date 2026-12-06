extends Control

# On-screen controls for phones and tablets.
const STICK_RADIUS := 85.0
const DEAD_ZONE := 0.15

var player = null
var enabled := false
var was_enabled := false
var touches := {}            # touch index -> {"kind", "start", "t", "done"}
var stick_index := -1
var stick_center := Vector2.ZERO
var stick_vec := Vector2.ZERO
var last_release_ms := -10000
var last_release_pos := Vector2.ZERO
var dodge_armed := false
var light_held := false
var repeat_t := 0.0
var hint_t := 9.0


func _screen_size() -> Vector2:
	return get_viewport().get_visible_rect().size


func set_enabled(on: bool) -> void:
	enabled = on
	if not on and was_enabled:
		_release_all()
	was_enabled = on


func _exit_tree() -> void:
	_release_all()
	if is_instance_valid(player):
		player.set("touch_mode", false)


func _release_all() -> void:
	for i in touches.keys():
		if touches[i]["kind"] == "guard":
			_call("_guard_end")
	touches.clear()
	stick_index = -1
	stick_vec = Vector2.ZERO
	light_held = false
	_apply_move()


# ---------- Layout ----------
func _buttons() -> Dictionary:
	var s := _screen_size()
	var a := Vector2(s.x - 150.0, s.y - 150.0)
	return {
		"light": {"pos": a, "r": 66.0, "label": "HIT", "color": Color(0.85, 0.3, 0.12), "size": 26},
		"heavy": {"pos": a + Vector2(-128, 26), "r": 52.0, "label": "BIG", "color": Color(0.7, 0.2, 0.2), "size": 20},
		"special": {"pos": a + Vector2(-100, -108), "r": 52.0, "label": "SPECIAL", "color": Color(0.35, 0.3, 0.85), "size": 16},
		"guard": {"pos": a + Vector2(34, -134), "r": 52.0, "label": "SHIELD", "color": Color(0.15, 0.55, 0.65), "size": 16},
		"pause": {"pos": Vector2(s.x - 48.0, 48.0), "r": 28.0, "label": "II", "color": Color(0.2, 0.2, 0.25), "size": 22},
	}


func _button_at(p: Vector2) -> String:
	var b := _buttons()
	for k in b.keys():
		if p.distance_to(b[k]["pos"]) <= float(b[k]["r"]) * 1.15:
			return k
	return ""


# ---------- Input ----------
func _input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_down(event.index, event.position)
		else:
			_up(event.index)
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouse:
		get_viewport().set_input_as_handled()      # touches also arrive as mouse clicks: ignore those


func _down(i: int, p: Vector2) -> void:
	var s := _screen_size()
	var b := _button_at(p)
	if b != "":
		touches[i] = {"kind": b, "start": p, "t": Time.get_ticks_msec(), "done": false}
		_press(b)
		return
	if p.x < s.x * 0.5 and stick_index == -1:
		stick_index = i
		stick_center = Vector2(clampf(p.x, STICK_RADIUS + 10.0, s.x * 0.5), clampf(p.y, STICK_RADIUS + 10.0, s.y - STICK_RADIUS - 10.0))
		stick_vec = Vector2.ZERO
		dodge_armed = Time.get_ticks_msec() - last_release_ms < 320 and p.distance_to(last_release_pos) < 160.0
		touches[i] = {"kind": "stick", "start": p, "t": Time.get_ticks_msec(), "done": false}
		return
	touches[i] = {"kind": "swipe", "start": p, "t": Time.get_ticks_msec(), "done": false}


func _drag(i: int, p: Vector2) -> void:
	if not touches.has(i):
		return
	var t: Dictionary = touches[i]
	if t["kind"] == "stick":
		stick_vec = (p - stick_center) / STICK_RADIUS
		if stick_vec.length() > 1.0:
			stick_vec = stick_vec.normalized()
		_apply_move()
		if dodge_armed and stick_vec.length() > 0.45:
			dodge_armed = false
			_call("_dodge")
	elif t["kind"] == "swipe" and not t["done"]:
		var start: Vector2 = t["start"]
		if start.y - p.y > 70.0 and Time.get_ticks_msec() - int(t["t"]) < 700:
			t["done"] = true
			_jump()


func _up(i: int) -> void:
	if not touches.has(i):
		return
	var kind: String = touches[i]["kind"]
	if kind == "stick":
		last_release_ms = Time.get_ticks_msec()
		last_release_pos = touches[i]["start"]
		stick_index = -1
		stick_vec = Vector2.ZERO
		_apply_move()
	elif kind == "guard":
		_call("_guard_end")
	elif kind == "light":
		light_held = false
	touches.erase(i)


func _press(b: String) -> void:
	match b:
		"light":
			light_held = true
			repeat_t = 0.25
			_call("_attack")
		"heavy":
			_call("_heavy")
		"special":
			_call("_special")
		"guard":
			_call("_guard_start")
		"pause":
			MatchManager._toggle_pause()


func _call(method: String) -> void:
	if is_instance_valid(player) and player.has_method(method):
		player.call(method)


func _jump() -> void:
	Input.action_press("jump")
	await get_tree().create_timer(0.08).timeout
	Input.action_release("jump")


func _apply_move() -> void:
	var v := stick_vec
	if v.length() < DEAD_ZONE:
		v = Vector2.ZERO
	_set_action("right", maxf(v.x, 0.0))
	_set_action("left", maxf(-v.x, 0.0))
	_set_action("back", maxf(v.y, 0.0))
	_set_action("forward", maxf(-v.y, 0.0))


func _set_action(act: String, strength: float) -> void:
	if strength > 0.01:
		Input.action_press(act, strength)
	else:
		Input.action_release(act)


# ---------- Every frame ----------
func _process(delta: float) -> void:
	if not enabled:
		return
	if not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player")
		if player != null:
			player.set("touch_mode", true)
			var lab = player.get("element_label")
			if lab != null:
				lab.visible = false
	if light_held:
		repeat_t -= delta
		if repeat_t <= 0.0:
			repeat_t = 0.12
			_call("_attack")
	hint_t = maxf(0.0, hint_t - delta)
	queue_redraw()


func _cooldown(k: String) -> float:
	if not is_instance_valid(player):
		return 0.0
	match k:
		"light":
			return clampf(float(player.get("light_cd")) / maxf(float(player.get("light_cooldown")), 0.01), 0.0, 1.0)
		"heavy":
			return clampf(float(player.get("heavy_cd")) / maxf(float(player.get("heavy_cooldown")), 0.01), 0.0, 1.0)
		"special":
			return clampf(float(player.get("special_cd")) / 8.0, 0.0, 1.0)
		"guard":
			return clampf(float(player.get("wall_cd")) / maxf(float(player.get("wall_cooldown")), 0.01), 0.0, 1.0)
	return 0.0


func _is_down(k: String) -> bool:
	for i in touches.keys():
		if touches[i]["kind"] == k:
			return true
	return false


# ---------- Drawing ----------
func _text(t: String, center: Vector2, size: int, col := Color(1, 1, 1, 0.95)) -> void:
	var f: Font = ThemeDB.fallback_font
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var pos := Vector2(center.x - w * 0.5, center.y + size * 0.35)
	draw_string(f, pos + Vector2(1.5, 1.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, col.a * 0.8))
	draw_string(f, pos, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _draw() -> void:
	if not enabled:
		return
	var s := _screen_size()
	var active := stick_index != -1
	var center := stick_center if active else Vector2(170.0, s.y - 170.0)
	draw_circle(center, STICK_RADIUS, Color(1, 1, 1, 0.14 if active else 0.07))
	draw_arc(center, STICK_RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.45 if active else 0.2), 3.0)
	draw_circle(center + stick_vec * STICK_RADIUS, 34.0, Color(1, 1, 1, 0.5 if active else 0.2))

	var b := _buttons()
	for k in b.keys():
		var d: Dictionary = b[k]
		var col: Color = d["color"]
		var pos: Vector2 = d["pos"]
		var r: float = d["r"]
		draw_circle(pos, r, Color(col.r, col.g, col.b, 0.8 if _is_down(k) else 0.5))
		draw_arc(pos, r, 0.0, TAU, 40, Color(1, 1, 1, 0.6), 3.0)
		var cd := _cooldown(k)
		if cd > 0.0:
			draw_circle(pos, r, Color(0, 0, 0, 0.45))
			draw_arc(pos, r - 4.0, -PI * 0.5, -PI * 0.5 + TAU * cd, 40, Color(1, 1, 1, 0.9), 6.0)
		_text(d["label"], pos, int(d["size"]))

	if hint_t > 0.0:
		var a := minf(hint_t, 1.0)
		_text("Swipe up = jump (again: flip, again: lift)     Double-tap the stick, then push = dodge", Vector2(s.x * 0.5, 96.0), 18, Color(1, 1, 1, a))
