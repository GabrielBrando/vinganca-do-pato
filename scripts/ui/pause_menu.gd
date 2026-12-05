extends CanvasLayer
## Menu de pausa (Esc / P / Start).

var _first: Button


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	var root := MenuUtil.full_rect(self)
	MenuUtil.dim(root)
	var box := MenuUtil.centered_box(root)
	MenuUtil.label(box, "PAUSA", 18, UITheme.GOLD)
	MenuUtil.label(box, "O pato foi ao banheiro.", 9, Color(1, 1, 1, 0.7))
	_first = MenuUtil.button(box, "CONTINUAR", toggle)
	MenuUtil.button(box, "RECOMEÇAR", Game.start_game)
	MenuUtil.button(box, "MENU PRINCIPAL", Game.go_to_menu)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if Game.world and Game.world.game_over:
			return
		toggle()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	visible = not visible
	get_tree().paused = visible
	if visible:
		_first.grab_focus()
