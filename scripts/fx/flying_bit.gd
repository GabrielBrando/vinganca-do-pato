extends Sprite2D
## Pedacinho que voa em arco e cai girando (boné do caçador, penas do pato).

var velocity := Vector2.ZERO
var spin := 0.0
var gravity := 300.0
var life := 1.4


func _process(delta: float) -> void:
	velocity.y += gravity * delta
	position += velocity * delta
	rotation += spin * delta
	life -= delta
	if life < 0.4:
		modulate.a = life / 0.4
	if life <= 0.0:
		queue_free()
