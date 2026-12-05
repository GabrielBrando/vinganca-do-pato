extends Control
## Menu de entrada.

var _menu: VBoxContainer
var _howto: Control
var _duck: AnimatedSprite2D
var _t := 0.0


func _ready() -> void:
	Game.play_music()

	var title := MenuUtil.label(self, "VINGANÇA\nDO PATO", 34, UITheme.GOLD)
	title.position = Vector2(0, 30)
	title.size = Vector2(320, 90)
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_constant_override("line_spacing", -6)
	var sub := MenuUtil.label(self, "A temporada de caça acabou... pra eles!", 10, Color.WHITE)
	sub.position = Vector2(0, 122)
	sub.size = Vector2(320, 14)

	_duck = AnimatedSprite2D.new()
	_duck.sprite_frames = SpriteLib.frames("player")
	_duck.play("fly")
	_duck.position = Vector2(160, 190)
	_duck.scale = Vector2(2, 2)
	add_child(_duck)

	_menu = VBoxContainer.new()
	_menu.position = Vector2(90, 250)
	_menu.size = Vector2(140, 0)
	_menu.add_theme_constant_override("separation", 6)
	add_child(_menu)
	var play := MenuUtil.button(_menu, "JOGAR", Game.start_game)
	MenuUtil.button(_menu, "COMO JOGAR", _show_howto.bind(true))
	if OS.get_name() != "Web":
		MenuUtil.button(_menu, "SAIR", get_tree().quit)

	var best := MenuUtil.label(self, "RECORDE: %d" % Game.high_score, 10, UITheme.GOLD)
	best.position = Vector2(0, 372)
	best.size = Vector2(320, 14)
	var credits := MenuUtil.label(self, "Jogos Digitais - Atividade Complementar\nNenhum pato real foi ferido. Já os caçadores...", 8, Color(1, 1, 1, 0.6))
	credits.position = Vector2(0, 440)
	credits.size = Vector2(320, 30)

	_build_howto()
	play.grab_focus()


func _build_howto() -> void:
	_howto = MenuUtil.full_rect(self)
	MenuUtil.dim(_howto, 0.85)
	var box := MenuUtil.centered_box(_howto, 290)
	MenuUtil.label(box, "COMO JOGAR", 14, UITheme.GOLD)
	var text := """Você é o PATO. Eles são os caçadores. Inverteu!

MOVER: Setas / WASD
ATIRAR: Z / J / Espaço (segure)
RASANTE: C / K / Shift - esquiva rápida e
   invencível. Encostar em chumbinho
   durante o rasante = NHAC! (+Fúria)
QUÁÁÁ-BOOM: X / L - grasnado que limpa a
   tela. Custa metade da Fúria, ZERA o
   multiplicador e não rende pão.
PAUSA: Esc / P

PÃO: pontos, +0.1 no multiplicador e Fúria.
CAIXA DE MUNIÇÃO: metralhadora mais forte.
CAPACETE: aguenta um tiro.

Um tiro e o pato vira assado. Cada dia da
temporada traz mais caçadores!"""
	var l := MenuUtil.label(box, text, 9, Color.WHITE)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	MenuUtil.button(box, "VOLTAR", _show_howto.bind(false))
	_howto.visible = false


func _show_howto(show: bool) -> void:
	_howto.visible = show
	_menu.visible = not show
	if show:
		_howto.find_children("*", "Button", true, false)[0].grab_focus()
	else:
		_menu.get_child(1).grab_focus()


func _process(delta: float) -> void:
	_t += delta
	_duck.position.y = 190 + sin(_t * 2.0) * 6.0
	_duck.rotation = sin(_t * 1.3) * 0.08


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if (event.position - _duck.global_position).length() < 32:
			Game.play_sfx("quack", 0.0, 0.2)
