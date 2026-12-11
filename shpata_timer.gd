extends Timer

var item = load("uid://deovf77qd11gu")

var dash_emitted = false
var slowmo_emitted = false
var shield_emitted = false
var shpata_emitted = false

enum SpawnTimes {FIRST=450, SECOND=300, THIRD=150, LAST = 599}

func _process(delta: float) -> void:
	if not dash_emitted and time_left <= SpawnTimes.FIRST:
		spawn_item("dash")
		dash_emitted = true

	if not slowmo_emitted and time_left <= SpawnTimes.SECOND:
		spawn_item("slowmo")
		slowmo_emitted = true

	if not shield_emitted and time_left <= SpawnTimes.THIRD:
		spawn_item("shield")
		shpata_emitted = true
	
	if not shpata_emitted and time_left <= SpawnTimes.LAST:
		spawn_item("sword")
		shpata_emitted = true
		
func spawn_item(type: String)-> void:
	var instance = item.instantiate()
	instance.position = Vector2(0.0,0.0)
	instance.type = type
	add_child(instance)
	
