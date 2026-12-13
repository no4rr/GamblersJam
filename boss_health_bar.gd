extends CanvasLayer

@onready var boss: Node = $"../PONG1"
@onready var max_health: float = boss.max_health
@onready var trail: ProgressBar = $Bar/Trail 
@onready var health_bar: ProgressBar = $Bar/Health

var wait := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	health_bar.value = boss.health / max_health
	trail.value = health_bar.value


func _process(delta: float) -> void:
	visible = not get_tree().paused

	var health := clampf(boss.health / max_health, 0.0, 1.0)
	if health < health_bar.value:
		wait = 0.4
	health_bar.value = health

	wait -= delta
	if wait <= 0.0:
		trail.value = move_toward(trail.value, health, delta * 0.5)
