extends Enemy
## Caçador a Jato: inimigo com comportamento inteligente (steering behaviors).
##
## Máquina de estados:
##   ENTER     -> entra na tela
##   STALK     -> persegue um ponto ACIMA do jogador mantendo distância,
##                se afasta dos outros caçadores (separação) e desvia dos
##                tiros do jogador que estão vindo em sua direção.
##   TELEGRAPH -> para e pisca em vermelho, mirando na posição FUTURA do
##                jogador (prevê para onde ele está indo).
##   STRIKE    -> investe em linha reta na direção travada.
##   LEAVE     -> depois de alguns ataques, vai embora.

enum State { ENTER, STALK, TELEGRAPH, STRIKE, LEAVE }

const MAX_SPEED := 120.0
const MAX_FORCE := 320.0
const STRIKE_SPEED := 300.0
const STALK_DISTANCE := 130.0

var state := State.ENTER
var vel := Vector2(0, 90)
var _timer := 0.0
var _strikes := 0
var _strike_dir := Vector2.DOWN
var _side := 1.0


func _setup() -> void:
	add_to_group("hunters")
	sprite.sprite_frames = SpriteLib.frames("jetpack")
	sprite.play("fly")
	_side = -1.0 if randf() < 0.5 else 1.0


func _move(delta: float) -> void:
	_timer += delta
	var p := player()
	match state:
		State.ENTER:
			_steer(Vector2(0, MAX_SPEED), delta)
			if position.y > 50.0:
				_change(State.STALK)
		State.STALK:
			if p == null:
				_change(State.LEAVE)
			else:
				var target := p.global_position + Vector2(_side * 40.0, -STALK_DISTANCE)
				target.y = maxf(target.y, 30.0)
				var desired := _arrive(target)
				desired += _separation() + _dodge_bullets()
				_steer(desired, delta)
				if _timer > 1.4 / (1.0 + 0.08 * level):
					_change(State.TELEGRAPH)
		State.TELEGRAPH:
			vel = vel.move_toward(Vector2.ZERO, 600.0 * delta)
			sprite.modulate = Color(1, 0.3, 0.3) if int(_timer * 16.0) % 2 == 0 else Color.WHITE
			if _timer > 0.45:
				sprite.modulate = Color.WHITE
				_strike_dir = _predict_aim(p)
				_strikes += 1
				Game.play_sfx("dash", -10.0, 0.2)
				_change(State.STRIKE)
		State.STRIKE:
			vel = _strike_dir * STRIKE_SPEED * speed_mult
			if _timer > 0.9:
				_side = -_side
				_change(State.LEAVE if _strikes >= 2 + int(level / 3.0) else State.STALK)
		State.LEAVE:
			_steer(Vector2(_side * 40.0, MAX_SPEED * 1.6), delta)

	position += vel * delta
	if vel.length() > 5.0:
		# inclina (desajeitado) conforme a velocidade lateral
		sprite.rotation = lerp_angle(sprite.rotation, clampf(vel.x / 250.0, -0.6, 0.6), 10.0 * delta)


func _change(s: State) -> void:
	state = s
	_timer = 0.0


func _steer(desired: Vector2, delta: float) -> void:
	var steering := (desired - vel).limit_length(MAX_FORCE)
	vel = (vel + steering * delta).limit_length(MAX_SPEED * speed_mult * 1.6)


## "Arrive": vai até o alvo desacelerando ao se aproximar.
func _arrive(target: Vector2) -> Vector2:
	var to := target - global_position
	var d := to.length()
	var speed := MAX_SPEED * speed_mult * clampf(d / 60.0, 0.0, 1.0)
	return to.normalized() * speed if d > 0.5 else Vector2.ZERO


## Separação: evita se amontoar com outros caçadores.
func _separation() -> Vector2:
	var push := Vector2.ZERO
	for other in get_tree().get_nodes_in_group("hunters"):
		if other == self:
			continue
		var d: Vector2 = global_position - other.global_position
		var l := d.length()
		if l < 36.0 and l > 0.01:
			push += d / l * (36.0 - l) * 4.0
	return push


## Desvio: se um tiro do jogador está subindo em direção a ele, sai de lado.
func _dodge_bullets() -> Vector2:
	var push := Vector2.ZERO
	for b in get_tree().get_nodes_in_group("player_bullets"):
		var d: Vector2 = global_position - b.global_position
		if d.y < 0.0 and d.y > -110.0 and absf(d.x) < 16.0:
			push.x += (1.0 if d.x >= 0.0 else -1.0) * 140.0
	return push.limit_length(200.0)


## Mira prevendo a posição futura do jogador (interceptação).
func _predict_aim(p: Node2D) -> Vector2:
	if p == null:
		return Vector2.DOWN
	var to := p.global_position - global_position
	var t := to.length() / (STRIKE_SPEED * speed_mult)
	var predicted: Vector2 = p.global_position + p.velocity * clampf(t, 0.0, 0.6)
	return (predicted - global_position).normalized()
