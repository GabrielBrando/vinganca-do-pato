extends CanvasLayer
## Tela de fim de jogo com resumo da partida e recorde.

const TITLES := ["VIROU PATO ASSADO!", "PATO NO TUCUPI...", "QUÁ-QUÁ-QUAAAAH...",
	"DEPENADO!", "FOI PRO FORNO!", "PATO COM LARANJA..."]

var _box: VBoxContainer


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func open(score: int, best: int, new_record: bool, time_alive: float, wave: int, kills: int) -> void:
	var root := MenuUtil.full_rect(self)
	MenuUtil.dim(root, 0.65)
	_box = MenuUtil.centered_box(root, 240)
	MenuUtil.label(_box, TITLES.pick_random(), 16, UITheme.PINK)
	MenuUtil.label(_box, "PONTOS: %d" % score, 14, Color.WHITE)
	if new_record:
		var rec := MenuUtil.label(_box, "NOVO RECORDE!", 12, UITheme.GOLD)
		var tw := rec.create_tween().set_loops()
		tw.tween_property(rec, "modulate:a", 0.3, 0.3)
		tw.tween_property(rec, "modulate:a", 1.0, 0.3)
	else:
		MenuUtil.label(_box, "RECORDE: %d" % best, 10, UITheme.GOLD)
	MenuUtil.label(_box, "Sobreviveu %d s  -  Dia %d da temporada\n%d caçadores mandados pra casa" % [
		int(time_alive), wave, kills], 9, Color(1, 1, 1, 0.8), true)
	var again := MenuUtil.button(_box, "JOGAR DE NOVO", Game.start_game)
	MenuUtil.button(_box, "MENU PRINCIPAL", Game.go_to_menu)
	visible = true
	_box.get_parent().modulate.a = 0.0
	create_tween().tween_property(_box.get_parent(), "modulate:a", 1.0, 0.3)
	again.grab_focus()
