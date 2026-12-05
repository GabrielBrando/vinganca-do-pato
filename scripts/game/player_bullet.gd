extends Area2D
## Projétil do jogador. Causa dano ao primeiro inimigo que tocar.

const SPEED := 420.0

var direction := Vector2.UP
var damage := 1


func _ready() -> void:
	add_to_group("player_bullets")
	$Sprite.sprite_frames = SpriteLib.frames("player_bullet")
	$Sprite.play("default")
	rotation = direction.angle() + PI / 2.0
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	position += direction * SPEED * delta
	if position.y < -20.0 or position.x < -20.0 or position.x > 380.0:
		queue_free()


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemies") and area.has_method("hit") and not is_queued_for_deletion():
		area.hit(damage)
		queue_free()
