extends Control
@onready var button_click: AudioStreamPlayer2D = get_node_or_null("button click")

@onready var mute_button: Button = $VBoxContainer/mute
@onready var volume_slider: HSlider = $VBoxContainer/volume
@onready var vhs_slider: HSlider = $VBoxContainer/vhs

var previous_focus: Control

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 100
	_keep_focus_inside()
	visibility_changed.connect(_sync)
	visibility_changed.connect(_move_focus)
	_sync()

func _input(event: InputEvent) -> void:
	var toggle := event.is_action_pressed("menu")
	if visible and (toggle or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_on_close_pressed()
	elif not visible and toggle and _can_pause():
		get_viewport().set_input_as_handled()
		_on_button_pressed()

func _can_pause() -> bool:
	if get_tree().has_group("cutaway"):
		return false
	if get_tree().current_scene.name == "MainMenu":
		return false
	var camera := get_viewport().get_camera_2d()
	return camera == null or camera.get("transitioning") != true

func _keep_focus_inside() -> void:
	var items: Array[Control] = [$CLOSE]
	for child in $VBoxContainer.get_children():
		if child is Control and child.focus_mode == Control.FOCUS_ALL:
			items.append(child)
	for i in items.size():
		var item := items[i]
		item.mouse_entered.connect(item.grab_focus)
		item.focus_neighbor_top = item.get_path_to(items[i - 1])
		item.focus_neighbor_bottom = item.get_path_to(items[(i + 1) % items.size()])
		item.focus_neighbor_left = NodePath(".")
		item.focus_neighbor_right = NodePath(".")

func _move_focus() -> void:
	if is_visible_in_tree():
		previous_focus = get_viewport().gui_get_focus_owner()
		volume_slider.grab_focus()
	elif is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()

func _sync() -> void:
	mute_button.set_pressed_no_signal(AudioServer.is_bus_mute(0))
	mute_button.text = "Unmute" if mute_button.button_pressed else "Mute"
	volume_slider.set_value_no_signal(db_to_linear(AudioServer.get_bus_volume_db(0)))
	vhs_slider.set_value_no_signal(GlobalScript.vhs_intensity)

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

func _on_vhs_value_changed(value: float) -> void:
	GlobalScript.vhs_intensity = value
	if button_click:
		button_click.play()

func _on_mute_toggled(toggled_on: bool) -> void:
	AudioServer.set_bus_mute(0, toggled_on)
	mute_button.text = "Unmute" if toggled_on else "Mute"
	if button_click:
		button_click.play()
#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)



func _on_fullscreen_item_selected(index: int) -> void:
	if index==0:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
