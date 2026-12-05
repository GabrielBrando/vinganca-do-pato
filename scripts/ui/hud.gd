extends CanvasLayer
## HUD: pontos, recorde, multiplicador, barra de Fúria (QUÁÁÁ-BOOM),
## recarga do rasante, nível da metralhadora, capacete e faixas de aviso.

const FURY_W := 110.0

var _score: Label
var _best: Label
var _mult: Label
var _fury_fill: ColorRect
var _fury_label: Label
var _dash_fill: ColorRect
var _weapon: Label
var _shield: Label
var _banner: PanelContainer
var _banner_title: Label
var _banner_sub: Label
var _flash: ColorRect
var _denied := 0.0
var _t := 0.0


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = Game.ui_theme
	add_child(root)

	_score = _label(root, Vector2(6, 4), 12)
	_best = _label(root, Vector2(6, 19), 8)
	_best.modulate = Color(1, 1, 1, 0.75)
	_mult = _label(root, Vector2(234, 2), 16)
	_mult.size.x = 80
	_mult.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	# barra de Fúria
	_label(root, Vector2(6, 448), 8).text = "FÚRIA"
	var bg := _rect(root, Rect2(6, 460, FURY_W, 8), Color(0.1, 0.08, 0.15, 0.8))
	_fury_fill = _rect(bg, Rect2(1, 1, 0, 6), Color(1, 0.55, 0.2))
	_rect(bg, Rect2(FURY_W / 2.0, -2, 1, 12), Color(1, 1, 1, 0.8))  # marca do custo
	_fury_label = _label(root, Vector2(40, 447), 8)

	# rasante
	_label(root, Vector2(214, 448), 8).text = "RASANTE"
	var dbg := _rect(root, Rect2(214, 460, 46, 8), Color(0.1, 0.08, 0.15, 0.8))
	_dash_fill = _rect(dbg, Rect2(1, 1, 44, 6), Color(0.4, 0.9, 1.0))

	_weapon = _label(root, Vector2(268, 446), 8)
	_shield = _label(root, Vector2(268, 458), 8)

	# faixa de aviso (nova onda)
	_banner = PanelContainer.new()
	_banner.position = Vector2(20, 150)
	_banner.custom_minimum_size = Vector2(280, 0)
	_banner.modulate.a = 0.0
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_banner)
	var vb := VBoxContainer.new()
	_banner.add_child(vb)
	_banner_title = Label.new()
	_banner_title.add_theme_font_size_override("font_size", 13)
	_banner_title.add_theme_color_override("font_color", UITheme.GOLD)
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_banner_title)
	_banner_sub = Label.new()
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.autowrap_mode = TextServer.AUTOWRAP_WORD
	_banner_sub.custom_minimum_size.x = 260
	vb.add_child(_banner_sub)

	_flash = _rect(root, Rect2(0, 0, 320, 480), Color(1, 1, 0.85, 0.0))


func refresh(world: Node) -> void:
	_t += get_process_delta_time()
	var p = world.player
	_score.text = "PONTOS %07d" % world.score
	_best.text = "RECORDE %07d" % maxi(Game.high_score, world.score)
	_mult.text = "x%.1f" % world.multiplier
	var m: float = world.multiplier
	_mult.add_theme_color_override("font_color",
		Color.WHITE.lerp(Color(1, 0.4, 0.2), clampf((m - 1.0) / 4.0, 0.0, 1.0)))

	var ratio: float = p.energy / p.MAX_ENERGY
	_fury_fill.size.x = (FURY_W - 2.0) * ratio
	var ready: bool = p.energy >= p.PULSE_COST
	_fury_fill.color = Color(1, 0.85, 0.2) if ready else Color(0.85, 0.45, 0.2)
	if _denied > 0.0:
		_denied -= get_process_delta_time()
		_fury_label.text = "FALTA FÚRIA! COMA PÃO!"
		_fury_label.modulate = Color(1, 0.3, 0.3)
	elif ready:
		_fury_label.text = "QUÁ-BOOM PRONTO! [X]"
		_fury_label.modulate = Color(1, 1, 0.4, 0.55 + 0.45 * sin(_t * 10.0))
	else:
		_fury_label.text = ""

	_dash_fill.size.x = 44.0 * clampf(p.dash_ratio(), 0.0, 1.0)
	_weapon.text = "ARMA NV.%d" % p.weapon_level
	_shield.text = "CAPACETE" if p.has_shield else ""
	_shield.add_theme_color_override("font_color", Color(0.6, 1, 0.5))


func show_banner(title: String, subtitle: String) -> void:
	_banner_title.text = title
	_banner_sub.text = subtitle
	var tw := create_tween()
	tw.tween_property(_banner, "modulate:a", 1.0, 0.25)
	tw.tween_interval(2.4)
	tw.tween_property(_banner, "modulate:a", 0.0, 0.5)


func flash() -> void:
	_flash.color.a = 0.75
	create_tween().tween_property(_flash, "color:a", 0.0, 0.4)


func flash_energy_denied() -> void:
	_denied = 1.0
	Game.play_sfx("quack", -6.0, 0.15)


func _label(parent: Node, pos: Vector2, font_size: int) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", font_size)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _rect(parent: Node, r: Rect2, c: Color) -> ColorRect:
	var cr := ColorRect.new()
	cr.position = r.position
	cr.size = r.size
	cr.color = c
	cr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(cr)
	return cr
