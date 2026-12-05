extends AnimatedSprite2D
## Nuvem de "POOF" de desenho animado. Some sozinha ao fim da animação.


func _ready() -> void:
	sprite_frames = SpriteLib.frames("poof")
	animation_finished.connect(queue_free)
	play("boom")
