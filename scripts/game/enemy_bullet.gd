extends Area2D
## Projétil inimigo. Quem detecta a colisão é o jogador (player.gd).

var velocity := Vector2(0, 100)


func _ready() -> void:
	add_to_group("enemy_bullets")
	$Sprite.sprite_frames = SpriteLib.frames("enemy_bullet")
	$Sprite.play("default")


func _physics_process(delta: float) -> void:
	position += velocity * delta
	if position.y > 500.0 or position.y < -30.0 or position.x < -30.0 or position.x > 390.0:
		queue_free()
