extends Timer
@onready var gjujefortobondi: Node2D = $"../PONG1/gjujefortobondi"

var item = load("res://item.tscn")

var dash_emitted = false
var slowmo_emitted = false
var shield_emitted = false
var shpata_emitted = false

enum SpawnTimes {FIRST=360, SECOND=300, THIRD=240, LAST = 1}
enum LevelTimes {LEVEL1 = 330, LEVEL2 = 240, LEVEL3 = 150, LEVEL4 = 60}

func _ready() -> void:
	gjujefortobondi.current_level = 0

func _process(_delta: float) -> void:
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
		
		
	if time_left <= LevelTimes.LEVEL1 and gjujefortobondi.current_level <1 :
		gjujefortobondi.current_level = 1
	if time_left <= LevelTimes.LEVEL2 and gjujefortobondi.current_level <2 :
		gjujefortobondi.current_level = 2
	if time_left <= LevelTimes.LEVEL3 and gjujefortobondi.current_level <3 :
		gjujefortobondi.current_level = 3
	if time_left <= LevelTimes.LEVEL4 and gjujefortobondi.current_level <4 :
		gjujefortobondi.current_level = 4
	
	
		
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
