extends Node2D

const GAME_MUSIC := preload("res://game_music.gd")
const TV_INTRO := preload("res://tv_intro.gd")

const SCREEN_CENTER := Vector2(-3, -6)
const SCREEN_SIZE := Vector2(345, 237)
const GIRLS_SLIDE := 340.0

var music: AudioStreamPlayer
var starting := false
@onready var button_manager: Control = $Node2D/Pongatory/ButtonManager


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Node2D.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	move_child($Panel, -1)
	move_child($Options, -1)
	music = AudioStreamPlayer.new()
	music.set_script(GAME_MUSIC)
	music.song = $startsong.stream
	$startsong.queue_free()
	add_child(music)
	for button: Button in [$Panel/VBox/Button, $Panel/VBox/Button2]:
		button.mouse_entered.connect(button.grab_focus)
	$Node2D/Pongatory/ButtonManager/start.grab_focus()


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
	if open:
		$Panel/VBox/Button.grab_focus()
	else:
		$Node2D/Pongatory/ButtonManager/start.grab_focus()


func _on_normal_pressed() -> void:
	_start_game(3)


func _on_hard_pressed() -> void:
	_start_game(1)


func _start_game(hp: int) -> void:
	if starting:
		return
	starting = true
	GlobalScript.max_hp = hp
	preload("res://run_state.gd").reset()
	preload("res://paddle_patterns.gd").current_level = 0
	get_tree().paused = false
	$Panel.visible = false
	await _play_intro()

	var intro := TV_INTRO.new()
	intro.next_scene = "res://node_2d.tscn"
	get_tree().root.add_child(intro)


func _play_intro() -> void:
	var art: Node2D = $Node2D
	var logo: Sprite2D = $Node2D/Pongatory
	var left_girl: Sprite2D = $Node2D/Pongatory/Girls
	var right_girl := _split_girls(left_girl)

	var view := get_viewport_rect().size
	var zoom := maxf(view.x / (SCREEN_SIZE.x * art.scale.x), view.y / (SCREEN_SIZE.y * art.scale.y)) * 1.15
	var end_scale := art.scale * zoom
	var end_position := view / 2.0 - SCREEN_CENTER * end_scale

	var tween := create_tween().set_parallel()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(left_girl, "position:x", left_girl.position.x - GIRLS_SLIDE, 0.8)
	tween.tween_property(right_girl, "position:x", right_girl.position.x + GIRLS_SLIDE, 0.8)
	tween.tween_property(logo, "self_modulate:a", 0.0, 0.5).set_delay(0.2)
	tween.tween_property($ControllerSupport, "modulate:a", 0.0, 0.3)
	tween.tween_property(art, "scale", end_scale, 1.0).set_delay(0.5)
	tween.tween_property(art, "position", end_position, 1.0).set_delay(0.5)
	tween.tween_property(music, "base_volume", -40.0, 1.5)
	await tween.finished


func _split_girls(left: Sprite2D) -> Sprite2D:
	var size := left.texture.get_size()
	var half := Vector2(size.x / 2.0, size.y)
	var right: Sprite2D = left.duplicate()
	for girl: Sprite2D in [left, right]:
		girl.region_enabled = true
	left.region_rect = Rect2(Vector2.ZERO, half)
	left.offset.x = -half.x / 2.0
	right.region_rect = Rect2(Vector2(half.x, 0), half)
	right.offset.x = half.x / 2.0
	left.add_sibling(right)
	return right
