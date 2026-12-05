class_name SpriteLib
extends RefCounted
## Monta SpriteFrames (animações) a partir das sprite sheets geradas em
## tools/generate_assets.py. Cada sheet é uma única linha de quadros.

const DEFS := {
	"player": {"tex": "res://assets/sprites/player.png", "size": Vector2i(32, 32), "anims": {
		"fly": [[0, 1, 2, 3], 14.0, true],
		"bank_left": [[4, 5], 12.0, true],
		"bank_right": [[6, 7], 12.0, true],
	}},
	"balloonist": {"tex": "res://assets/sprites/balloonist.png", "size": Vector2i(28, 40), "anims": {
		"fly": [[0, 1, 2, 3], 6.0, true],
	}},
	"jetpack": {"tex": "res://assets/sprites/jetpack.png", "size": Vector2i(24, 30), "anims": {
		"fly": [[0, 1], 16.0, true],
	}},
	"blimp": {"tex": "res://assets/sprites/blimp.png", "size": Vector2i(48, 36), "anims": {
		"fly": [[0, 1], 10.0, true],
		"charge": [[2, 0], 12.0, true],
	}},
	"poof": {"tex": "res://assets/sprites/poof.png", "size": Vector2i(40, 40), "anims": {
		"boom": [[0, 1, 2, 3, 4, 5, 6, 7], 18.0, false],
	}},
	"player_bullet": {"tex": "res://assets/sprites/player_bullet.png", "size": Vector2i(4, 10), "anims": {
		"default": [[0, 1], 16.0, true],
	}},
	"enemy_bullet": {"tex": "res://assets/sprites/enemy_bullet.png", "size": Vector2i(8, 8), "anims": {
		"default": [[0, 1], 10.0, true],
	}},
	"bread": {"tex": "res://assets/sprites/bread.png", "size": Vector2i(12, 12), "anims": {
		"default": [[0, 1, 2, 3], 8.0, true],
	}},
	"pickup_weapon": {"tex": "res://assets/sprites/pickup_weapon.png", "size": Vector2i(14, 14), "anims": {
		"default": [[0, 1], 5.0, true],
	}},
	"pickup_shield": {"tex": "res://assets/sprites/pickup_shield.png", "size": Vector2i(14, 14), "anims": {
		"default": [[0, 1], 5.0, true],
	}},
	"shield": {"tex": "res://assets/sprites/shield.png", "size": Vector2i(40, 40), "anims": {
		"default": [[0, 1], 6.0, true],
	}},
}

static var _cache: Dictionary = {}


static func frames(key: String) -> SpriteFrames:
	if _cache.has(key):
		return _cache[key]
	var def: Dictionary = DEFS[key]
	var tex: Texture2D = load(def["tex"])
	var size: Vector2i = def["size"]
	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")
	var anims: Dictionary = def["anims"]
	for anim_name in anims:
		var a: Array = anims[anim_name]
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, a[1])
		sf.set_animation_loop(anim_name, a[2])
		for idx in a[0]:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(idx * size.x, 0, size.x, size.y)
			sf.add_frame(anim_name, at)
	_cache[key] = sf
	return sf
