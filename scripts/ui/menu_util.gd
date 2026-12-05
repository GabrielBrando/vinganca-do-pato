class_name MenuUtil
extends RefCounted
## Atalhos para montar menus por código.


static func full_rect(parent: Node) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.theme = Game.ui_theme
	parent.add_child(c)
	return c


static func dim(parent: Node, alpha := 0.6) -> ColorRect:
	var r := ColorRect.new()
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.color = Color(0.05, 0.04, 0.12, alpha)
	parent.add_child(r)
	return r


static func centered_box(parent: Node, width := 220.0) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = width
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	panel.add_child(vb)
	return vb


static func label(parent: Node, text: String, size := 10, color := Color.WHITE, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
	parent.add_child(l)
	return l


static func button(parent: Node, text: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(func() -> void:
		Game.play_sfx("select", -6.0)
		callback.call())
	b.focus_entered.connect(func() -> void: Game.play_sfx("select", -16.0, 0.0))
	parent.add_child(b)
	return b
