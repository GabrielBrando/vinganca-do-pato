extends Node2D
## Partida: liga jogador, caçadores, itens, câmera, HUD e menus.
## Também concentra as regras de pontuação e recompensa:
##   - derrotar caçador -> pontos x multiplicador, solta pão (e às vezes item)
##   - pegar pão       -> pontos, +0.1 no multiplicador, + Fúria
##   - QUÁÁÁ-BOOM      -> limpa a tela, mas custa Fúria, ZERA o multiplicador
##                        e os caçadores derrotados assim não soltam pão.

const WORLD_SIZE := Vector2(360, 480)
const MAX_MULT := 8.0
const BREAD_FURY := 5.0

const PICKUP := preload("res://scenes/pickup.tscn")
const POOF := preload("res://scripts/fx/poof.gd")
const FLYING_BIT := preload("res://scripts/fx/flying_bit.gd")
const POPUP := preload("res://scripts/fx/popup_text.gd")
const SHOCKWAVE := preload("res://scripts/fx/shockwave.gd")
const HAT_TEX := preload("res://assets/sprites/hat.png")
const FEATHER_TEX := preload("res://assets/sprites/feather.png")

const YELLS := ["AI!", "MAMÃE!", "ERA SÓ HOBBY!", "MEU BONÉ!", "QUE PATO É ESSE?!",
	"SOCORRO!", "VOU PROCESSAR!", "NÃO VALE!", "UI UI UI!", "PATO MALUCO!",
	"EU SÓ QUERIA JANTAR!", "CHAMA O IBAMA!"]
const WAVE_QUIPS := [
	"Os caçadores chegaram. Mal sabem eles...",
	"Agora eles atiram de volta! Que ousadia!",
	"Chegou o Chefão no dirigível. Bora estourar!",
	"Eles chamaram os primos.",
	"Ninguém avisou que o pato era armado?",
	"O sindicato dos caçadores está em pânico.",
	"Isso já virou documentário.",
]

var score := 0
var multiplier := 1.0
var kills := 0
var bread_eaten := 0
var game_over := false

@onready var entities: Node2D = $Entities
@onready var player: Area2D = $Entities/Player
@onready var camera: Camera2D = $Camera
@onready var spawner: Node = $Spawner
@onready var hud: CanvasLayer = $HUD
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var game_over_screen: CanvasLayer = $GameOver


func _ready() -> void:
	Game.world = self
	Game.play_music()
	player.position = Vector2(WORLD_SIZE.x / 2.0, 400)
	player.bounds = Rect2(Vector2(12, 24), WORLD_SIZE - Vector2(24, 40))
	player.died.connect(_on_player_died)
	player.pulse_fired.connect(_on_pulse)
	camera.target = player
	camera.limit_left = 0
	camera.limit_right = int(WORLD_SIZE.x)
	camera.limit_top = 0
	camera.limit_bottom = int(WORLD_SIZE.y)
	camera.position = Vector2(WORLD_SIZE.x / 2.0, WORLD_SIZE.y / 2.0)
	camera.reset_smoothing()
	spawner.wave_started.connect(_on_wave_started)
	hud.show_banner("TEMPORADA DE CAÇA: DIA 1", WAVE_QUIPS[0])
	Game.play_sfx("wave")


func _process(_delta: float) -> void:
	hud.refresh(self)


# ------------------------------------------------------------ caçadores
func on_enemy_killed(enemy: Node2D, from_pulse: bool) -> void:
	kills += 1
	var pos := enemy.global_position
	var value: int = enemy.score_value
	if from_pulse:
		value = int(value * 0.25)
	var gained := int(value * multiplier)
	score += gained
	_spawn_poof(pos, 1.6 if enemy.big else 1.0)
	_spawn_hat(pos)
	Game.play_sfx("big_explode" if enemy.big else "explode", -4.0 if enemy.big else -8.0)
	camera.add_trauma(0.55 if enemy.big else 0.18)
	popup_text(pos + Vector2(0, 10), "+%d" % gained, Color(1, 1, 1), 9)
	if randf() < (1.0 if enemy.big else 0.45):
		popup_text(pos - Vector2(0, 14), YELLS.pick_random(), Color(1.0, 0.55, 0.3), 9, 1.1)
	if from_pulse:
		return
	for i in enemy.bread:
		call_deferred("_spawn_pickup", pos, 0)
	if randf() < enemy.drop_chance:
		# capacete é mais raro que munição
		var kind := 2 if (randf() < 0.35 and not player.has_shield) else 1
		call_deferred("_spawn_pickup", pos, kind)


func _spawn_pickup(pos: Vector2, kind: int) -> void:
	var p := PICKUP.instantiate()
	p.kind = kind
	p.position = pos
	entities.add_child(p)


# ------------------------------------------------------------ recompensas
func on_pickup(pickup: Node2D, p: Node) -> void:
	match pickup.kind:
		0:  # pão
			bread_eaten += 1
			multiplier = minf(MAX_MULT, multiplier + 0.1)
			var gained := int(10 * multiplier)
			score += gained
			p.add_energy(BREAD_FURY)
			Game.play_sfx("pickup", -10.0)
		1:  # munição
			if p.upgrade_weapon():
				popup_text(pickup.global_position, "METRALHADORA NV.%d!" % p.weapon_level, Color(1, 0.8, 0.2), 10, 1.2)
			else:
				score += int(1000 * multiplier)
				popup_text(pickup.global_position, "+%d" % int(1000 * multiplier), Color(1, 0.8, 0.2), 10, 1.2)
			Game.play_sfx("powerup")
		2:  # capacete
			p.give_shield()
			popup_text(pickup.global_position, "CAPACETE!", Color(0.6, 1, 0.5), 10, 1.2)
			Game.play_sfx("powerup")


func on_shield_broken(pos: Vector2) -> void:
	camera.add_trauma(0.5)
	popup_text(pos - Vector2(0, 16), "PLONK!", Color(0.6, 1, 0.5), 11)
	_clear_bullets_near(pos, 70.0)


# ------------------------------------------------------------ ação especial
func _on_pulse(origin: Vector2) -> void:
	Game.play_sfx("pulse", 2.0, 0.0)
	camera.add_trauma(0.8)
	camera.punch(0.12)
	var sw := SHOCKWAVE.new()
	sw.position = origin
	entities.add_child(sw)
	popup_text(origin - Vector2(0, 26), "QUÁÁÁÁ-BOOM!", Color(1, 0.9, 0.3), 14, 1.2)
	if multiplier > 1.0:
		popup_text(origin + Vector2(0, 22), "multiplicador zerado...", Color(1, 0.5, 0.5), 8, 1.4)
	multiplier = 1.0
	hud.flash()
	_clear_bullets_near(origin, 9999.0)
	for e in get_tree().get_nodes_in_group("enemies"):
		if _on_screen(e.global_position):
			e.hit(12 if e.big else 999, true)


func _clear_bullets_near(pos: Vector2, radius: float) -> void:
	for b in get_tree().get_nodes_in_group("enemy_bullets"):
		if b.global_position.distance_to(pos) < radius:
			b.queue_free()


func _on_screen(pos: Vector2) -> bool:
	var view := Rect2(camera.get_screen_center_position() - Vector2(170, 250), Vector2(340, 500))
	return view.has_point(pos)


# ------------------------------------------------------------ morte do pato
func _on_player_died() -> void:
	game_over = true
	spawner.active = false
	var pos := player.global_position
	Game.play_sfx("death", 0.0, 0.0)
	_spawn_poof(pos, 2.0)
	for i in 14:
		var f := FLYING_BIT.new()
		f.texture = FEATHER_TEX
		f.position = pos
		f.velocity = Vector2.from_angle(randf() * TAU) * randf_range(40, 140) + Vector2(0, -60)
		f.gravity = 60.0
		f.spin = randf_range(-4, 4)
		f.life = 2.2
		entities.add_child(f)
	camera.add_trauma(1.0)
	popup_text(pos - Vector2(0, 20), "QUÁ... :(", Color(1, 1, 1), 12, 1.6)
	# câmera lenta dramática
	Engine.time_scale = 0.35
	await get_tree().create_timer(0.7, true, false, true).timeout
	Engine.time_scale = 1.0
	await get_tree().create_timer(0.6).timeout
	var record := Game.submit_score(score)
	game_over_screen.open(score, Game.high_score, record, spawner.elapsed, spawner.wave, kills)


func _on_wave_started(n: int) -> void:
	Game.play_sfx("wave")
	var quip: String = WAVE_QUIPS[mini(n - 1, WAVE_QUIPS.size() - 1)]
	hud.show_banner("TEMPORADA DE CAÇA: DIA %d" % n, quip)


# ------------------------------------------------------------ efeitos
func popup_text(pos: Vector2, text: String, color := Color.WHITE, size := 9, life := 0.9) -> void:
	var l := POPUP.new()
	l.text = text
	l.position = pos
	l.life = life
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.15))
	l.add_theme_constant_override("outline_size", 3)
	entities.add_child(l)


func _spawn_poof(pos: Vector2, s := 1.0) -> void:
	var p := POOF.new()
	p.position = pos
	p.scale = Vector2(s, s)
	p.z_index = 20
	entities.add_child(p)


func _spawn_hat(pos: Vector2) -> void:
	var h := FLYING_BIT.new()
	h.texture = HAT_TEX
	h.position = pos - Vector2(0, 6)
	h.velocity = Vector2(randf_range(-70, 70), randf_range(-170, -120))
	h.spin = randf_range(-12, 12)
	h.z_index = 21
	entities.add_child(h)
