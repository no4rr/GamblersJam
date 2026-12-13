extends CanvasLayer

const RUN := preload("res://run_state.gd")

@onready var options: Control = $"../Options"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$"../pause".process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	if RUN.just_died:
		RUN.just_died = false
		for part in $Row.get_children():
			part.visible = part == $Row/Press
		$Row/Press.text = "TRY AGAIN?"


func _process(_delta: float) -> void:
	$Row/W/Key.text = "UP" if GlobalScript.using_pad else "W"
	$Row/A/Key.text = "DOWN" if GlobalScript.using_pad else "S"
	visible = not options.visible
	if options.visible:
		return

	# Closing the options unpauses the tree, so hold it until the player moves.
	get_tree().paused = true

	if Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_down"):
		get_tree().paused = false
		queue_free()
