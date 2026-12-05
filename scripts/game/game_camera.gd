extends Camera2D
## Câmera especial:
##  - segue o pato na horizontal com suavização (o mundo é mais largo que a tela)
##  - "trauma" -> tremor de tela proporcional a explosões
##  - "punch" de zoom no QUÁÁÁ-BOOM

const MAX_OFFSET := Vector2(9, 7)

var target: Node2D
var trauma := 0.0
var _zoom_kick := 0.0
var _noise := FastNoiseLite.new()
var _time := 0.0


func _ready() -> void:
	_noise.frequency = 2.5
	position_smoothing_enabled = true
	position_smoothing_speed = 4.0


func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)


func punch(amount: float) -> void:
	_zoom_kick = amount


func _process(delta: float) -> void:
	_time += delta
	if target and is_instance_valid(target):
		# antecipa um pouco o movimento do pato (look-ahead)
		var lead: float = target.velocity.x * 0.15 if "velocity" in target else 0.0
		position.x = target.position.x + lead
	trauma = maxf(0.0, trauma - delta * 1.6)
	var s := trauma * trauma
	offset = Vector2(
		MAX_OFFSET.x * s * _noise.get_noise_2d(_time * 60.0, 0.0),
		MAX_OFFSET.y * s * _noise.get_noise_2d(0.0, _time * 60.0))
	rotation = 0.03 * s * _noise.get_noise_2d(_time * 40.0, 100.0)
	_zoom_kick = move_toward(_zoom_kick, 0.0, delta * 0.5)
	zoom = Vector2.ONE * (1.0 + _zoom_kick)
