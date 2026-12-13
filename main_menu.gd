extends Node2D

const GAME_MUSIC := preload("res://game_music.gd")
@onready var button_manager: Control = $Node2D/Pongatory/ButtonManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Node2D.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	move_child($Panel, -1)
	move_child($Options, -1)
	var music = AudioStreamPlayer.new()
	music.set_script(GAME_MUSIC)
	music.song = $startsong.stream
	$startsong.queue_free()
	add_child(music)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_start_pressed() -> void:
	_show_difficulty(true)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and $Panel.visible:
		_show_difficulty(false)


func _show_difficulty(open: bool) -> void:
	$Panel.visible = open
	button_manager.visible = not open


func _on_normal_pressed() -> void:
	_start_game(3)


func _on_hard_pressed() -> void:
	_start_game(1)


func _start_game(hp: int) -> void:
	GlobalScript.max_hp = hp
	preload("res://paddle_patterns.gd").current_level = 0
	get_tree().paused = false
	get_tree().change_scene_to_file("res://node_2d.tscn")
	
