class_name UITheme
extends RefCounted
## Tema visual dos menus, montado por código (cores da paleta do jogo).

const BG := Color(0.106, 0.086, 0.22, 0.92)
const ACCENT := Color(0.243, 0.878, 0.816)
const GOLD := Color(1.0, 0.824, 0.247)
const PINK := Color(1.0, 0.3, 0.43)
const TEXT := Color(0.957, 0.957, 0.973)


static func build() -> Theme:
	var t := Theme.new()
	t.default_font_size = 10

	t.set_color("font_color", "Label", TEXT)
	t.set_color("font_outline_color", "Label", Color(0.05, 0.04, 0.12))
	t.set_constant("outline_size", "Label", 3)

	t.set_stylebox("normal", "Button", _box(Color(0.176, 0.137, 0.341), Color(0.36, 0.3, 0.6)))
	t.set_stylebox("hover", "Button", _box(Color(0.24, 0.19, 0.45), ACCENT))
	t.set_stylebox("focus", "Button", _box(Color(0.24, 0.19, 0.45), ACCENT, 2))
	t.set_stylebox("pressed", "Button", _box(ACCENT.darkened(0.4), GOLD))
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", GOLD)
	t.set_color("font_focus_color", "Button", GOLD)
	t.set_color("font_pressed_color", "Button", TEXT)
	t.set_font_size("font_size", "Button", 11)

	var panel := _box(BG, Color(0.36, 0.3, 0.6), 1)
	panel.set_content_margin_all(10)
	t.set_stylebox("panel", "PanelContainer", panel)
	return t


static func _box(bg: Color, border: Color, width := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(width)
	s.set_corner_radius_all(3)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	return s
