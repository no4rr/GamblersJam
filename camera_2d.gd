extends Camera2D

const BOSS_SCENE := "res://boss.tscn"
const BOSS_PADDLE_POS := Vector2(576, 49)
const BOSS_PADDLE_SCALE := 1.8
const DURATION := 0.8

const FREEZE := 0.5
const FLASH_STRENGTH := 0.7
const FLASH_FADE := 0.2

const RUN := preload("res://run_state.gd")

var transitioning := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _on_start_boss(paddle: Area2D) -> void:
	if transitioning or RUN.dead_paddle != "":
		return
	transitioning = true
	RUN.save(get_tree().current_scene, paddle)

	get_tree().paused = true
	process_mode = Node.PROCESS_MODE_ALWAYS
	ignore_rotation = false

	await _flash()

	var side := signf(paddle.global_position.x - global_position.x)
	var angle := side * PI / 2.0
	var end_zoom := BOSS_PADDLE_SCALE / paddle.global_scale.x
	var screen_offset := BOSS_PADDLE_POS - get_viewport().get_visible_rect().size / 2.0
	var target := paddle.global_position - (screen_offset / end_zoom).rotated(angle)

	var tween := create_tween()
	tween.set_parallel()
	tween.set_ignore_time_scale()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "global_position", target, DURATION)
	tween.tween_property(self, "rotation", angle, DURATION)
	tween.tween_property(self, "zoom", Vector2(end_zoom, end_zoom), DURATION)

	for node in get_parent().get_children():
		if node is CanvasItem and node != self and node != paddle:
			tween.tween_property(node, "modulate:a", 0.0, DURATION * 0.6)

	var trail := get_parent().find_child("sword_trail", true, false)
	if trail:
		trail.hide()

	tween.finished.connect(_switch)

func _flash() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	var rect := ColorRect.new()
	rect.color = Color(1, 1, 1, FLASH_STRENGTH)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	add_child(layer)

	var tween := create_tween()
	tween.set_ignore_time_scale()
	tween.tween_property(rect, "color:a", 0.0, FLASH_FADE)
	tween.tween_interval(FREEZE - FLASH_FADE)
	await tween.finished
	layer.queue_free()


func _switch() -> void:

	get_tree().paused = false
	Engine.time_scale = 1.0
	GlobalScript.playerCanMove = true
	get_tree().change_scene_to_file(BOSS_SCENE)
