extends Area2D
## O PATO! Jogador com uma metralhadora acoplada.
## Ações: mover (8 direções), atirar, dash (esquiva com invencibilidade que
## engole chumbinho) e QUÁÁÁ-BOOM (ação especial que gasta Fúria e zera o
## multiplicador de pontos).

signal died
signal pulse_fired(origin: Vector2)
signal shield_changed(active: bool)

const SPEED := 140.0
const FIRE_INTERVAL := 0.11
const DASH_SPEED := 430.0
const DASH_TIME := 0.15
const DASH_COOLDOWN := 0.85
const PULSE_COST := 50.0
const MAX_ENERGY := 100.0
const MAX_WEAPON := 4

const BULLET_SCENE := preload("res://scenes/player_bullet.tscn")

var bounds := Rect2(10, 24, 340, 444)
var velocity := Vector2.ZERO
var energy := 0.0
var weapon_level := 1
var has_shield := false
var alive := true
var controls_enabled := true

var _invuln := 0.0
var _fire_cd := 0.0
var _dash_t := 0.0
var _dash_cd := 0.0
var _dash_dir := Vector2.UP
var _ghost_cd := 0.0
## Modo de teste: `godot -- --autoplay` faz o pato voar e atirar sozinho
## e sem morrer (usado para gravar vídeos/prints de demonstração).
var _autoplay := "--autoplay" in OS.get_cmdline_user_args()
var _auto_t := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shield_sprite: AnimatedSprite2D = $Shield
@onready var collector: Area2D = $Collector


func _ready() -> void:
	sprite.sprite_frames = SpriteLib.frames("player")
	sprite.play("fly")
	shield_sprite.sprite_frames = SpriteLib.frames("shield")
	shield_sprite.play("default")
	shield_sprite.visible = false
	area_entered.connect(_on_hit_area)
	collector.area_entered.connect(_on_collect_area)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_invuln = maxf(0.0, _invuln - delta)
	_fire_cd = maxf(0.0, _fire_cd - delta)
	_dash_cd = maxf(0.0, _dash_cd - delta)

	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _autoplay:
		_auto_t += delta
		input = Vector2(sin(_auto_t * 0.9), sin(_auto_t * 0.37) * 0.4).limit_length(1.0)
		if energy >= MAX_ENERGY:
			try_pulse()

	# --- dash
	if controls_enabled and Input.is_action_just_pressed("dash") and _dash_cd <= 0.0:
		_dash_dir = input.normalized() if input.length() > 0.2 else Vector2.UP
		_dash_t = DASH_TIME
		_dash_cd = DASH_COOLDOWN
		Game.play_sfx("dash", -2.0)
		Game.play_sfx("quack", -9.0, 0.15)

	if _dash_t > 0.0:
		_dash_t -= delta
		velocity = _dash_dir * DASH_SPEED
		_ghost_cd -= delta
		if _ghost_cd <= 0.0:
			_ghost_cd = 0.025
			_spawn_ghost()
	else:
		velocity = input * SPEED

	position += velocity * delta
	position = position.clamp(bounds.position, bounds.end)

	# --- animação conforme a direção
	var anim := "fly"
	if velocity.x < -20.0:
		anim = "bank_left"
	elif velocity.x > 20.0:
		anim = "bank_right"
	if sprite.animation != anim:
		sprite.play(anim)

	# piscar durante invencibilidade pós-escudo
	sprite.visible = _invuln <= 0.0 or is_dashing() or int(_invuln * 20.0) % 2 == 0

	# --- tiro
	if controls_enabled and (_autoplay or Input.is_action_pressed("shoot")) and _fire_cd <= 0.0:
		_fire_cd = FIRE_INTERVAL
		_shoot()

	# --- ação especial
	if controls_enabled and Input.is_action_just_pressed("pulse"):
		try_pulse()


func is_dashing() -> bool:
	return _dash_t > 0.0


func is_invulnerable() -> bool:
	return _invuln > 0.0 or is_dashing() or not alive


func dash_ratio() -> float:
	return 1.0 - _dash_cd / DASH_COOLDOWN


func _shoot() -> void:
	var patterns := {
		1: [[Vector2(0, -10), 0.0]],
		2: [[Vector2(-4, -8), 0.0], [Vector2(4, -8), 0.0]],
		3: [[Vector2(-4, -8), 0.0], [Vector2(4, -8), 0.0], [Vector2(-8, -4), -0.18], [Vector2(8, -4), 0.18]],
		4: [[Vector2(0, -11), 0.0], [Vector2(-6, -8), 0.0], [Vector2(6, -8), 0.0],
			[Vector2(-8, -4), -0.22], [Vector2(8, -4), 0.22]],
	}
	for p in patterns[weapon_level]:
		var b := BULLET_SCENE.instantiate()
		b.position = position + p[0]
		b.direction = Vector2.UP.rotated(p[1])
		Game.world.entities.add_child(b)
	Game.play_sfx("shoot", -10.0)


func try_pulse() -> bool:
	if energy < PULSE_COST:
		Game.world.hud.flash_energy_denied()
		return false
	energy -= PULSE_COST
	_invuln = maxf(_invuln, 0.6)
	pulse_fired.emit(global_position)
	return true


func add_energy(amount: float) -> void:
	energy = clampf(energy + amount, 0.0, MAX_ENERGY)


func upgrade_weapon() -> bool:
	if weapon_level >= MAX_WEAPON:
		return false
	weapon_level += 1
	return true


func give_shield() -> void:
	has_shield = true
	shield_sprite.visible = true
	shield_changed.emit(true)


func _on_hit_area(area: Area2D) -> void:
	if not alive:
		return
	if area.is_in_group("enemy_bullets"):
		if is_dashing():
			# no rasante o pato "engole" o chumbo e ganha Fúria
			area.queue_free()
			add_energy(3.0)
			Game.play_sfx("absorb", -8.0)
			Game.world.popup_text(area.global_position, "NHAC!", Color(1.0, 0.82, 0.25))
			return
		if is_invulnerable():
			return
		area.queue_free()
		_take_hit()
	elif area.is_in_group("enemies"):
		if is_invulnerable():
			return
		_take_hit()


func _take_hit() -> void:
	if _autoplay:
		return
	if has_shield:
		has_shield = false
		shield_sprite.visible = false
		_invuln = 1.6
		shield_changed.emit(false)
		Game.play_sfx("shield")
		Game.world.on_shield_broken(global_position)
		return
	alive = false
	visible = false
	set_deferred("monitoring", false)
	collector.set_deferred("monitoring", false)
	died.emit()


func _on_collect_area(area: Area2D) -> void:
	if alive and area.has_method("collect"):
		area.collect(self)


func _spawn_ghost() -> void:
	var g := Sprite2D.new()
	g.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
	g.global_position = sprite.global_position
	g.modulate = Color(0.4, 1.0, 0.95, 0.6)
	g.z_index = -1
	Game.world.entities.add_child(g)
	var tw := g.create_tween()
	tw.tween_property(g, "modulate:a", 0.0, 0.2)
	tw.tween_callback(g.queue_free)
