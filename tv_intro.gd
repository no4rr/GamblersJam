extends CanvasLayer

const FADE_IN := 0.3
const OPEN := 0.55

var next_scene := ""
var top: ColorRect
var bottom: ColorRect
var line: ColorRect


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	top = _rect(Color.BLACK, 0.0, 0.5)
	bottom = _rect(Color.BLACK, 0.5, 1.0)
	line = _rect(Color(0.914, 0.937, 0.925), 0.5, 0.5)
	line.offset_top = -2.0
	line.offset_bottom = 2.0
	top.modulate.a = 0.0
	bottom.modulate.a = 0.0
	line.modulate.a = 0.0
	_run()


func _rect(color: Color, from_y: float, to_y: float) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = color
	rect.anchor_right = 1.0
	rect.anchor_top = from_y
	rect.anchor_bottom = to_y
	add_child(rect)
	return rect


func _run() -> void:
	var fade := create_tween().set_parallel()
	fade.tween_property(top, "modulate:a", 1.0, FADE_IN)
	fade.tween_property(bottom, "modulate:a", 1.0, FADE_IN)
	await fade.finished

	get_tree().change_scene_to_file(next_scene)
	await get_tree().scene_changed
	await get_tree().process_frame

	line.anchor_left = 0.5
	line.anchor_right = 0.5
	line.modulate.a = 1.0
	var beam := create_tween().set_parallel()
	beam.tween_property(line, "anchor_left", 0.0, 0.18)
	beam.tween_property(line, "anchor_right", 1.0, 0.18)
	await beam.finished

	var open := create_tween().set_parallel()
	open.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	open.tween_property(top, "anchor_bottom", 0.0, OPEN)
	open.tween_property(bottom, "anchor_top", 1.0, OPEN)
	open.tween_property(line, "modulate:a", 0.0, OPEN * 0.6)
	await open.finished
	queue_free()
