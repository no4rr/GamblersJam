extends CPUParticles2D
@onready var pong_1: StaticBody2D = $"../.."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
#traqatella


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if abs(pong_1.paddle_velocity) >= 550:
		emitting = true;
	else:
		emitting = false;
		
