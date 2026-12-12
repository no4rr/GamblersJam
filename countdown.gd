extends CanvasLayer

@onready var timer: Timer = $"../Shpata timer"
@onready var label: Label = $Time


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	visible = not get_tree().paused

	var seconds := ceili(timer.time_left)
	label.text = "%d:%02d" % [seconds / 60, seconds % 60]
