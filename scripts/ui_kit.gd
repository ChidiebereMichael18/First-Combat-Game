class_name UiKit
extends RefCounted


static func button(text: String, cb: Callable, color := Color(0.14, 0.19, 0.29), min_size := Vector2(300, 62), font := 24) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", font)
	b.add_theme_color_override("font_color", Color(0.97, 0.96, 0.94))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.82))
	b.add_theme_color_override("font_pressed_color", Color(0.95, 0.85, 0.62))
	b.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.75))
	b.add_theme_constant_override("outline_size", 2)

	for st in ["normal", "hover", "pressed", "focus"]:
		var s := StyleBoxFlat.new()
		if st == "hover":
			s.bg_color = color.lightened(0.16)
			s.border_color = Color(0.98, 0.82, 0.38, 0.92)
			s.set_border_width_all(2)
			s.border_width_bottom = 4
		elif st == "pressed":
			s.bg_color = color.darkened(0.18)
			s.border_color = Color(0.95, 0.76, 0.32, 0.85)
			s.set_border_width_all(2)
		elif st == "focus":
			s.bg_color = color.lightened(0.08)
			s.border_color = Color(0.98, 0.84, 0.42, 0.95)
			s.set_border_width_all(2)
		else:
			s.bg_color = color
			s.border_color = Color(0.92, 0.78, 0.44, 0.28)
			s.set_border_width_all(2)
			s.border_width_bottom = 3
		s.set_corner_radius_all(12)
		s.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
		s.shadow_size = 8
		s.shadow_offset = Vector2(0, 4)
		s.content_margin_left = 18
		s.content_margin_right = 18
		s.content_margin_top = 8
		s.content_margin_bottom = 8
		b.add_theme_stylebox_override(st, s)

	b.pressed.connect(cb)
	return b


static func set_selected(b: Button, selected: bool, accent := Color(0.98, 0.82, 0.38)) -> void:
	if b == null:
		return
	b.modulate = Color(1.0, 1.0, 1.0, 1.0) if selected else Color(0.68, 0.70, 0.76, 0.88)
	var ns := b.get_theme_stylebox("normal") as StyleBoxFlat
	if ns != null:
		ns.border_color = accent if selected else Color(0.92, 0.78, 0.44, 0.22)
		ns.set_border_width_all(3 if selected else 2)


static func label(text: String, size := 24, color := Color(0.97, 0.96, 0.94)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.88))
	l.add_theme_constant_override("outline_size", maxi(size / 7, 3))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


static func card(pad_x := 36, pad_y := 28) -> PanelContainer:
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.06, 0.08, 0.13, 0.90)
	s.border_color = Color(0.92, 0.76, 0.38, 0.48)
	s.set_border_width_all(2)
	s.set_corner_radius_all(18)
	s.shadow_color = Color(0.0, 0.0, 0.0, 0.58)
	s.shadow_size = 24
	s.shadow_offset = Vector2(0, 10)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	p.add_theme_stylebox_override("panel", s)
	return p


static func divider(width := 320.0, col := Color(0.95, 0.78, 0.36, 0.55)) -> CenterContainer:
	var c := CenterContainer.new()
	var bar := ColorRect.new()
	bar.custom_minimum_size = Vector2(width, 2)
	bar.color = col
	c.add_child(bar)
	return c
