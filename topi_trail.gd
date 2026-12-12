extends CPUParticles2D

enum Speed { LOW = 470, MEDIUM = 600, HIGH = 1000 }
enum Amount { LOW = 100, MEDIUM = 500, HIGH = 1000 }
enum SpeedBoss { LOW = 600, MEDIUM = 800, HIGH = 1000}
enum AmountBoss { LOW = 300, MEDIUM = 700, HIGH = 1000 }

var active_speed: Dictionary = Speed
var active_amount: Dictionary = Amount

@onready var shoki: CharacterBody2D = $".."

func _ready() -> void:
	emitting = false
	
	if get_tree().current_scene.name == "boss":
		active_speed = SpeedBoss
		active_amount = AmountBoss
	else:
		active_speed = Speed
		active_amount = Amount

func _process(_delta: float) -> void:
	var vx: float = abs(shoki.velocity.x)
	var vy: float = abs(shoki.velocity.y)
	
	var fast : bool = vx >= active_speed.LOW or vy >= active_speed.LOW

	var target: int = active_amount.LOW
	if vx >= active_speed.HIGH or vy >= active_speed.HIGH:
		target = active_amount.HIGH
	elif vx >= active_speed.MEDIUM or vy >= active_speed.MEDIUM:
		target = active_amount.MEDIUM

	if amount != target:
		amount = target
		if fast:
			restart()

	if fast and not emitting:
		restart()
	elif not fast:
		emitting = false
