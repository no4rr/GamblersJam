extends CanvasLayer

@onready var timer: Timer = $"../Shpata timer"
@onready var label: Label = $Time


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(_delta: float) -> void:
	visible = not get_tree().paused

	var seconds := timer.time_left
	var fake_seconds = ceili(seconds * 1.833)
	label.text = "%d:%02d" % [fake_seconds / 60, fake_seconds % 60]
