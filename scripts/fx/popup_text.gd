extends Label
## Texto flutuante (pontos, gritos dos caçadores, "QUÁ!" etc.).

var rise := 28.0
var life := 0.9


func _ready() -> void:
	z_index = 50
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	size = Vector2(120, 14)
	position -= Vector2(60, 7)
	pivot_offset = size / 2.0
	scale = Vector2(0.4, 0.4)
	var tw := create_tween()
	tw.tween_property(self, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	position.y -= rise * delta
	life -= delta
	if life < 0.3:
		modulate.a = life / 0.3
	if life <= 0.0:
		queue_free()
