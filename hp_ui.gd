extends CanvasLayer

const ICON := preload("res://Texturat/FinalBall.png")
const SIZE := Vector2(30, 30)
const SPACING := 34.0
const MARGIN := Vector2(32, 32)

var max_hp := 3
var hp := 3:
	set(value):
		hp = value
		if balls:
			balls.queue_redraw()

var balls: Control


func _ready() -> void:
	balls = Control.new()
	balls.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	balls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	balls.draw.connect(_draw_balls)
	add_child(balls)


func _draw_balls() -> void:
	for i in max_hp:
		var pos := Vector2(-MARGIN.x - i * SPACING, MARGIN.y)
		var tint := Color.WHITE if i < hp else Color(1, 1, 1, 0.2)
		balls.draw_texture_rect(ICON, Rect2(pos - SIZE / 2.0, SIZE), false, tint)
