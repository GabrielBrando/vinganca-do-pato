extends Node2D
## Onda de choque do QUÁÁÁ-BOOM: anéis que se expandem a partir do pato.

var radius := 0.0
var max_radius := 520.0
var duration := 0.55
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	var k := _t / duration
	radius = max_radius * ease(k, 0.4)
	queue_redraw()
	if k >= 1.0:
		queue_free()


func _draw() -> void:
	var k := clampf(_t / duration, 0.0, 1.0)
	var a := 1.0 - k
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.95, 0.6, 0.18 * a))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, Color(1.0, 0.85, 0.3, a), 6.0)
	draw_arc(Vector2.ZERO, radius * 0.8, 0, TAU, 64, Color(1, 1, 1, a * 0.8), 2.0)
	draw_arc(Vector2.ZERO, radius * 0.55, 0, TAU, 48, Color(1.0, 0.5, 0.2, a * 0.6), 3.0)
