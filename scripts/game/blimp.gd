extends Enemy
## Dirigível do Chefão: inimigo resistente. Desce até uma altura, flutua e
## dispara leques mirados e anéis de chumbinho. Depois de um tempo, recua.
## Rende muito pão e tem boa chance de soltar power-up.

var hold_y := 110.0
var _cd := 1.2
var _volleys := 0
var _leaving := false


func _setup() -> void:
	sprite.sprite_frames = SpriteLib.frames("blimp")
	sprite.play("fly")
	hold_y = randf_range(70.0, 150.0)
	max_hp = 14 + int(level * 2.0)
	hp = max_hp


func _move(delta: float) -> void:
	if _leaving:
		position.y -= 45.0 * delta
		return
	if position.y < hold_y:
		position.y = move_toward(position.y, hold_y, 60.0 * delta)
		return
	position.x += sin(age * 1.3) * 18.0 * delta
	_cd -= delta
	if _cd < 0.35 and sprite.animation != "charge":
		sprite.play("charge")
	if _cd <= 0.0:
		_fire_pattern()
		sprite.play("fly")
		_volleys += 1
		_cd = maxf(0.9, 2.0 - 0.1 * level)
		if _volleys >= 5 + int(level / 2.0):
			_leaving = true


func _fire_pattern() -> void:
	if _volleys % 2 == 0:
		# leque mirado
		var base := aim_dir()
		var n := 3 if level < 4.0 else 5
		for i in n:
			fire(base.rotated((i - (n - 1) / 2.0) * 0.22), 105.0)
	else:
		# anel
		var n := 8 if level < 5.0 else 12
		var off := randf() * TAU
		for i in n:
			fire(Vector2.DOWN.rotated(off + TAU * i / n), 80.0)
	Game.play_sfx("shoot", -6.0, 0.0)
