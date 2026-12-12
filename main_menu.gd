extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_pressed() -> void:
	preload("res://paddle_patterns.gd").current_level = 0
	get_tree().paused = false
	get_tree().change_scene_to_file("res://node_2d.tscn")
	
