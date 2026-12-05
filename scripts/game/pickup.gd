extends Area2D
## Item coletável (sistema de recompensas).
##   BREAD  -> pontos + aumenta o multiplicador + enche a barra de Fúria
##   WEAPON -> caixa de munição: melhora a metralhadora (até 4 níveis)
##   SHIELD -> capacete: aguenta um tiro
## Os itens caem e somem pela parte de baixo da tela: para pegá-los o pato
## precisa se arriscar perto dos caçadores.

enum Kind { BREAD, WEAPON, SHIELD }

const MAGNET_RADIUS := 42.0

var kind := Kind.BREAD
var velocity := Vector2.ZERO
var _age := 0.0
var _taken := false

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group("pickups")
	var key: String = ["bread", "pickup_weapon", "pickup_shield"][kind]
	sprite.sprite_frames = SpriteLib.frames(key)
	sprite.play("default")
	if kind == Kind.BREAD:
		velocity = Vector2(randf_range(-60, 60), randf_range(-90, -30))
	else:
		velocity = Vector2(randf_range(-20, 20), -40)


func _physics_process(delta: float) -> void:
	_age += delta
	var fall := 70.0 if kind == Kind.BREAD else 45.0
	velocity = velocity.move_toward(Vector2(0, fall), 160.0 * delta)
	var p = Game.world.player if Game.world else null
	if p and p.alive:
		var to: Vector2 = p.global_position - global_position
		if to.length() < MAGNET_RADIUS:
			velocity = velocity.lerp(to.normalized() * 260.0, 10.0 * delta)
	position += velocity * delta
	if kind != Kind.BREAD:
		sprite.rotation = sin(_age * 4.0) * 0.25
	if position.y > 500.0:
		queue_free()


func collect(player: Node) -> void:
	if _taken:
		return
	_taken = true
	Game.world.on_pickup(self, player)
	queue_free()
