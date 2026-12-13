extends Timer
const RUN := preload("res://run_state.gd")
const PATTERNS := preload("res://paddle_patterns.gd")

var item = load("res://item.tscn")
const SFX := preload("res://sfx.gd")
const SHPATA := preload("res://shpata.tscn")
const SPAWN_SOUND := preload("res://Souns/item_spawn.wav")

var dash_emitted = false
var slowmo_emitted = false
var shield_emitted = false
var shpata_emitted = false

enum SpawnTimes {FIRST=310, SECOND=260, THIRD=210, LAST = 1}
enum LevelTimes {LEVEL1 = 285, LEVEL2 = 210, LEVEL3 = 135, LEVEL4 = 60}

var restoring := false

func _ready() -> void:
	PATTERNS.current_level = 0
	if RUN.time_left >= 0.0:
		restoring = true
		_restore.call_deferred()

func _restore() -> void:
	if RUN.time_left > 0.0:
		start(RUN.time_left)
	else:
		stop()
	var shoki := get_node("../Shoki")
	var powers := shoki.get_node("powers")
	for type in RUN.items:
		powers.set("has_" + type, true)
		set(("shpata" if type == "sword" else type) + "_emitted", true)
		if type == "sword":
			shoki.add_child(SHPATA.instantiate())
	restoring = false

func _process(_delta: float) -> void:
	if restoring:
		return

	if not dash_emitted and time_left <= SpawnTimes.FIRST:
		spawn_item("dash")
		dash_emitted = true

	if not slowmo_emitted and time_left <= SpawnTimes.SECOND:
		spawn_item("slowmo")
		slowmo_emitted = true

	if not shield_emitted and time_left <= SpawnTimes.THIRD:
		spawn_item("shield")
		shield_emitted = true
	
	if not shpata_emitted and time_left <= SpawnTimes.LAST:
		spawn_item("sword")
		shpata_emitted = true
		
		
	if time_left <= LevelTimes.LEVEL1 and PATTERNS.current_level <1 :
		PATTERNS.current_level = 1
	if time_left <= LevelTimes.LEVEL2 and PATTERNS.current_level <2 :
		PATTERNS.current_level = 2
	if time_left <= LevelTimes.LEVEL3 and PATTERNS.current_level <3 :
		PATTERNS.current_level = 3
	if time_left <= LevelTimes.LEVEL4 and PATTERNS.current_level <4 :
		PATTERNS.current_level = 4
	
	
		
func spawn_item(type: String) -> void:
	var instance = item.instantiate()
	instance.position = Vector2.ZERO

	var sprite: Sprite2D = instance.get_node("Sprite2D")
	var target_width: float = 32.0

	var new_tex: Texture2D = load("res://Texturat/" + type + ".png")
	var img: Image = new_tex.get_image()
	if img.is_compressed():
		img.decompress()
	var used: Rect2i = img.get_used_rect()

	sprite.texture = new_tex
	sprite.region_enabled = true
	sprite.region_rect = Rect2(used)

	var s: float = target_width / used.size.x
	sprite.scale = Vector2(s, s)

	instance.type = type
	add_child(instance)
	SFX.play(get_tree(), SPAWN_SOUND, -10.0)
