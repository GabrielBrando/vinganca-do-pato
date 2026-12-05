extends Node2D
## Cenário rolando infinitamente: brejo montado com TileMapLayer (tilemap)
## dentro de um Parallax2D que se repete na vertical, mais nuvens em
## primeiro plano rolando mais rápido (efeito de profundidade).

enum T { WATER, WATER_RIPPLE, LILY, GRASS, GRASS_FLOWERS, REEDS, SAND, DECOY, SHELLS, ROCK }

const TILE := 16
const COLS := 26          # 416 px: cobre o mundo (360) com folga
const ROWS := 40          # 640 px: altura do trecho que se repete
const SCROLL_SPEED := 28.0

@export var scroll_speed := SCROLL_SPEED

var _clouds: Array = []
var _cloud_layer: Node2D


func _ready() -> void:
	z_index = -10
	var parallax := Parallax2D.new()
	parallax.repeat_size = Vector2(0, ROWS * TILE)
	parallax.repeat_times = 3
	parallax.autoscroll = Vector2(0, scroll_speed)
	parallax.ignore_camera_scroll = false
	add_child(parallax)

	var layer := TileMapLayer.new()
	layer.tile_set = _make_tileset()
	layer.position = Vector2(-28, 0)
	layer.modulate = Color(0.86, 0.86, 0.9)
	parallax.add_child(layer)
	_fill(layer)

	# camada das nuvens (filho depois do parallax = desenhada por cima)
	_cloud_layer = Node2D.new()
	_cloud_layer.draw.connect(_draw_clouds)
	add_child(_cloud_layer)

	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in 7:
		_clouds.append({
			"pos": Vector2(rng.randf_range(-20, 380), rng.randf_range(-40, 520)),
			"r": rng.randf_range(10, 20),
			"speed": rng.randf_range(60, 90),
		})


func _make_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = preload("res://assets/sprites/tiles.png")
	src.texture_region_size = Vector2i(TILE, TILE)
	for i in T.size():
		src.create_tile(Vector2i(i, 0))
	ts.add_source(src, 0)
	return ts


## Gera o brejo: lago no meio, margens de grama onduladas (senoides que
## fecham o ciclo, para o trecho repetir sem emenda) e detalhes aleatórios.
func _fill(layer: TileMapLayer) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for y in ROWS:
		var a := TAU * y / ROWS
		var left := 5 + int(round(2.0 * sin(a) + sin(a * 3.0)))
		var right := COLS - 6 + int(round(2.0 * cos(a * 2.0)))
		for x in COLS:
			var t := T.WATER
			if x < left or x > right:
				t = T.GRASS
				var r := rng.randf()
				if (x == left - 1 or x == right + 1) and r < 0.6:
					t = T.REEDS
				elif r < 0.12:
					t = T.GRASS_FLOWERS
				elif r < 0.17:
					t = T.SHELLS
			elif x == left or x == right:
				t = T.SAND
			else:
				var r := rng.randf()
				if r < 0.10:
					t = T.WATER_RIPPLE
				elif r < 0.15:
					t = T.LILY
				elif r < 0.165:
					t = T.DECOY
				elif r < 0.18:
					t = T.ROCK
			layer.set_cell(Vector2i(x, y), 0, Vector2i(t, 0))


func _process(delta: float) -> void:
	for c in _clouds:
		c["pos"] += Vector2(0.0, c["speed"] * delta)
		if c["pos"].y > 540.0:
			c["pos"] = Vector2(randf_range(-20, 380), -50.0)
	_cloud_layer.queue_redraw()


func _draw_clouds() -> void:
	# nuvens fofas semitransparentes (passam por cima do brejo)
	for c in _clouds:
		var p: Vector2 = c["pos"]
		var r: float = c["r"]
		var col := Color(1, 1, 1, 0.35)
		# sombra da nuvem no chão
		_cloud_layer.draw_circle(p + Vector2(14, 30), r * 0.9, Color(0, 0, 0.1, 0.08))
		_cloud_layer.draw_circle(p, r, col)
		_cloud_layer.draw_circle(p + Vector2(r * 0.9, r * 0.2), r * 0.75, col)
		_cloud_layer.draw_circle(p + Vector2(-r * 0.9, r * 0.25), r * 0.7, col)
