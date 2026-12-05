extends Enemy
## Caçador de Balão: desce balançando em zigue-zague (senoide). A partir do
## nível 2 dispara chumbinho mirando no pato de tempos em tempos.

var base_x := 0.0
var amplitude := 30.0
var frequency := 2.0
var phase := 0.0
var fall_speed := 50.0
var _shot_cd := 0.0


func _setup() -> void:
	sprite.sprite_frames = SpriteLib.frames("balloonist")
	sprite.play("fly")
	base_x = position.x
	phase = randf() * TAU
	_shot_cd = randf_range(1.2, 3.0)


func _move(delta: float) -> void:
	position.y += fall_speed * speed_mult * delta
	position.x = base_x + sin(age * frequency + phase) * amplitude
	if level >= 2.0 and position.y > 20.0 and position.y < 300.0:
		_shot_cd -= delta
		if _shot_cd <= 0.0:
			_shot_cd = randf_range(2.2, 4.0) / (1.0 + 0.15 * (level - 2.0))
			fire(aim_dir(), 95.0)
