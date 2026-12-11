extends CPUParticles2D

enum Speed { LOW = 470, MEDIUM = 600, HIGH = 1000 }
enum Amount { LOW = 100, MEDIUM = 500, HIGH = 1000 }

@onready var shoki: CharacterBody2D = $".."

func _ready() -> void:
	emitting = false

func _process(_delta: float) -> void:
	var vx: float = abs(shoki.velocity.x)
	var vy: float = abs(shoki.velocity.y)
	var fast := vx >= Speed.LOW or vy >= Speed.LOW

	var target: int = Amount.LOW
	if vx >= Speed.HIGH or vy >= Speed.HIGH:
		target = Amount.HIGH
	elif vx >= Speed.MEDIUM or vy >= Speed.MEDIUM:
		target = Amount.MEDIUM

	if amount != target:
		amount = target
		if fast:
			restart()

	if fast and not emitting:
		restart()
	elif not fast:
		emitting = false
