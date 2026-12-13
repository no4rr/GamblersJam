extends RefCounted

static var dead_paddle := ""
static var fighting := ""
static var time_left := -1.0
static var items: Array[String] = []
static var boss_health := -1
static var boss_attack := 0
static var boss_rounds := 0
static var just_died := false


static func reset() -> void:
	dead_paddle = ""
	fighting = ""
	time_left = -1.0
	items.clear()
	boss_health = -1
	boss_attack = 0
	boss_rounds = 0
	just_died = false


static func save(scene: Node, paddle: Node) -> void:
	fighting = paddle.name
	time_left = scene.get_node("Shpata timer").time_left
	items.clear()
	var shoki := scene.get_node("Shoki")
	var powers := shoki.get_node("powers")
	for item: String in ["dash", "slowmo", "shield", "sword"]:
		var cooldown: Timer = powers.get_node(item + ("_duration" if item == "sword" else "_cooldown"))
		if powers.get("has_" + item) or not cooldown.is_stopped() or (item == "sword" and shoki.has_node("shpata")):
			items.append(item)


static func boss_lost(health: int) -> void:
	boss_health = health
	time_left = 0.0
	items.assign(["dash", "slowmo", "shield", "sword"])


static func boss_killed() -> void:
	dead_paddle = fighting
	fighting = ""
