extends Node
## Gera os caçadores aos poucos e com dificuldade crescente.
##
## O "nível" sobe continuamente com o tempo (1 + tempo / SECONDS_PER_LEVEL).
## Conforme ele sobe:
##   - os caçadores aparecem com mais frequência e se movem mais rápido;
##   - os de balão começam a atirar (nível 2) e vêm em formação;
##   - entram os Caçadores a Jato (nível 2) e o Dirigível do Chefão (nível 3);
##   - os tiros ficam mais rápidos e os padrões mais densos.
## Inimigos derrotados ou que saem da tela são substituídos por novos
## (respawn contínuo).

signal wave_started(number: int)

const SECONDS_PER_LEVEL := 25.0
const BALLOONIST := preload("res://scenes/enemies/balloonist.tscn")
const JETPACK := preload("res://scenes/enemies/jetpack.tscn")
const BLIMP := preload("res://scenes/enemies/blimp.tscn")

var elapsed := 0.0
var level := 1.0
var wave := 1
var active := true

var _balloon_cd := 2.0
var _jet_cd := 6.0
var _blimp_cd := 12.0


func _physics_process(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	level = 1.0 + elapsed / SECONDS_PER_LEVEL
	var new_wave := int(level)
	if new_wave != wave:
		wave = new_wave
		wave_started.emit(wave)

	_balloon_cd -= delta
	if _balloon_cd <= 0.0:
		_balloon_cd = maxf(0.38, 1.35 - 0.11 * (level - 1.0)) * randf_range(0.8, 1.2)
		if level >= 2.0 and randf() < 0.2:
			_spawn_formation()
		else:
			_spawn_balloonist(Vector2(randf_range(30, 330), -30), randf_range(15, 45))

	if level >= 2.0:
		_jet_cd -= delta
		if _jet_cd <= 0.0:
			_jet_cd = maxf(1.6, 6.5 - 0.55 * level) * randf_range(0.8, 1.2)
			var jet := _make(JETPACK, Vector2(randf_range(40, 320), -30))
			jet.score_value = 250
			jet.bread = 2

	if level >= 3.0:
		_blimp_cd -= delta
		var max_blimps := mini(1 + int((level - 3.0) / 3.0), 3)
		if _blimp_cd <= 0.0 and get_tree().get_nodes_in_group("blimps").size() < max_blimps:
			_blimp_cd = maxf(7.0, 16.0 - level) * randf_range(0.9, 1.1)
			var b := _make(BLIMP, Vector2(randf_range(70, 290), -40))
			b.add_to_group("blimps")


func _spawn_balloonist(pos: Vector2, amp: float) -> Node:
	var e := _make(BALLOONIST, pos)
	e.amplitude = amp
	return e


## Formação em "V" de 5 balões.
func _spawn_formation() -> void:
	var cx := randf_range(80, 280)
	for i in 5:
		var off := i - 2
		var e := _spawn_balloonist(Vector2(cx + off * 24, -30 - absi(off) * 18), 12.0)
		e.phase = 0.0


func _make(scene: PackedScene, pos: Vector2) -> Node:
	var e := scene.instantiate()
	e.position = pos
	e.level = level
	e.speed_mult = minf(1.0 + 0.07 * (level - 1.0), 2.0)
	Game.world.entities.add_child(e)
	return e
