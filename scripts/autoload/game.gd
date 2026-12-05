extends Node
## Autoload "Game": estado global do jogo.
## - mapa de controles (registrado por código para ficar tudo em um lugar)
## - recorde salvo em disco
## - tocador de efeitos sonoros e música
## - troca de cenas e referência para o mundo ativo

const SAVE_PATH := "user://pato_save.cfg"
const MENU_SCENE := "res://scenes/main_menu.tscn"
const GAME_SCENE := "res://scenes/game.tscn"

const SFX_NAMES := ["shoot", "hit", "explode", "big_explode", "pickup", "powerup",
	"pulse", "dash", "shield", "wave", "select", "absorb", "quack", "death"]

var high_score: int = 0
## Mundo de jogo ativo (scripts/game/world.gd). Nulo fora da partida.
var world: Node = null
## Tema dos menus (CanvasLayers não herdam o tema da janela, então aplicamos à mão).
var ui_theme: Theme

var _sfx: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_index := 0
var _music: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_input()
	_load()
	for sfx_name in SFX_NAMES:
		_sfx[sfx_name] = load("res://assets/audio/%s.wav" % sfx_name)
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://assets/audio/music.wav")
	_music.volume_db = -9.0
	_music.finished.connect(_music.play)
	add_child(_music)
	ui_theme = UITheme.build()
	get_tree().root.theme = ui_theme


# ---------------------------------------------------------------- controles
func _setup_input() -> void:
	_add_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_add_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)
	_add_action("move_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1.0)
	_add_action("move_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)
	_add_action("shoot", [KEY_Z, KEY_J, KEY_SPACE], [JOY_BUTTON_A])
	_add_action("dash", [KEY_C, KEY_K, KEY_SHIFT], [JOY_BUTTON_B])
	_add_action("pulse", [KEY_X, KEY_L], [JOY_BUTTON_Y, JOY_BUTTON_X])
	_add_action("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])


func _add_action(action: String, keys: Array, buttons: Array = [], axis := -1, axis_dir := 0.0) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.3)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
	for b in buttons:
		var jb := InputEventJoypadButton.new()
		jb.button_index = b
		InputMap.action_add_event(action, jb)
	if axis >= 0:
		var ja := InputEventJoypadMotion.new()
		ja.axis = axis
		ja.axis_value = axis_dir
		InputMap.action_add_event(action, ja)


# ---------------------------------------------------------------- recorde
func submit_score(score: int) -> bool:
	if score > high_score:
		high_score = score
		_save()
		return true
	return false


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		high_score = int(cfg.get_value("score", "high", 0))


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("score", "high", high_score)
	cfg.save(SAVE_PATH)


# ---------------------------------------------------------------- áudio
func play_sfx(sfx_name: String, volume_db := 0.0, pitch_jitter := 0.06) -> void:
	var stream: AudioStream = _sfx.get(sfx_name)
	if stream == null:
		return
	# procura um canal livre; se não houver, reaproveita em rodízio
	var player: AudioStreamPlayer = null
	for p in _pool:
		if not p.playing:
			player = p
			break
	if player == null:
		player = _pool[_pool_index]
		_pool_index = (_pool_index + 1) % _pool.size()
	player.stream = stream
	player.volume_db = volume_db - 4.0
	player.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	player.play()


func play_music() -> void:
	if not _music.playing:
		_music.play()


# ---------------------------------------------------------------- cenas
func go_to(scene_path: String) -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0
	world = null
	get_tree().change_scene_to_file(scene_path)


func start_game() -> void:
	go_to(GAME_SCENE)


func go_to_menu() -> void:
	go_to(MENU_SCENE)
