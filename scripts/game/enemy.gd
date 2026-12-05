class_name Enemy
extends Area2D
## Base de todos os inimigos: vida, piscar ao levar dano, morte, saída da tela
## e disparo de projéteis. As subclasses implementam o movimento em _move().

const ENEMY_BULLET := preload("res://scenes/enemy_bullet.tscn")

@export var max_hp := 1
@export var score_value := 100
@export var bread := 1          ## fatias de pão que solta ao ser derrotado
@export var drop_chance := 0.0   ## chance de soltar power-up (arma/escudo)
@export var big := false         ## explosão grande + tremor maior

var hp := 1
## Nível de dificuldade atual (definido pelo Spawner ao criar o inimigo).
var level := 1.0
var speed_mult := 1.0
var age := 0.0
var _flash := 0.0

@onready var sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	add_to_group("enemies")
	hp = max_hp
	_setup()


## Configuração específica (sobrescrever).
func _setup() -> void:
	pass


## Movimento específico (sobrescrever).
func _move(_delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	age += delta
	_move(delta)
	if _flash > 0.0:
		_flash -= delta
		sprite.modulate = Color(4, 4, 4) if _flash > 0.0 else Color.WHITE
	# saiu da tela -> some (o Spawner faz novos inimigos entrarem)
	if age > 1.0 and (position.y > 520.0 or position.y < -90.0 or position.x < -70.0 or position.x > 430.0):
		queue_free()


func hit(damage: int, from_pulse := false) -> void:
	if hp <= 0:
		return
	hp -= damage
	_flash = 0.06
	if hp <= 0:
		Game.world.on_enemy_killed(self, from_pulse)
		queue_free()
	else:
		Game.play_sfx("hit", -12.0)


func player() -> Node2D:
	if Game.world and Game.world.player and Game.world.player.alive:
		return Game.world.player
	return null


func fire(dir: Vector2, speed: float) -> void:
	var b := ENEMY_BULLET.instantiate()
	b.position = position + dir * 8.0
	b.velocity = dir * speed * (1.0 + 0.05 * (level - 1.0))
	Game.world.entities.add_child(b)


func aim_dir() -> Vector2:
	var p := player()
	if p == null:
		return Vector2.DOWN
	return (p.global_position - global_position).normalized()
