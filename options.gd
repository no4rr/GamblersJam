extends Control
@onready var button_click: AudioStreamPlayer2D = get_node_or_null("button click")

func _on_button_pressed() -> void:
	visible = true
	if button_click:
		button_click.play()
	get_tree().paused = true
	
func _on_options_pressed() -> void:
	visible = true
	if button_click:
		button_click.play()

func _on_close_pressed() -> void:
	visible = false
	get_tree().paused = false
	if button_click:
		button_click.play()

func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
	if button_click:
		button_click.play()

func _on_volume_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(value))
	if button_click:
		button_click.play()
func _on_mute_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(0, toggled_on)
	if button_click:
		button_click.play()
#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)



func _on_fullscreen_item_selected(index: int) -> void:
	if index==0:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
