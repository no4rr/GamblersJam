extends Timer
@onready var powers: Node2D = $".."

func _on_powers_dash_cooldown_start() -> void:
	start(3)
	
