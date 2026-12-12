extends CanvasLayer

@onready var options: Control = $"../Options"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$"../pause".process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true


func _process(_delta: float) -> void:
	visible = not options.visible
	if options.visible:
		return

	# Closing the options unpauses the tree, so hold it until the player moves.
	get_tree().paused = true

	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_A):
		get_tree().paused = false
		queue_free()
