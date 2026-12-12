extends Camera2D
const FLASH_STRENGTH := 0.1
const FLASH_FADE := 0.2

var shake = 0

func _process(delta: float) -> void:
	offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	shake = move_toward(shake, 0.0, 30.0 * delta)
	
func _on_shpata_dealing_dmg() -> void:
	flash()
	shake = 5
	
func flash() -> void:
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
	
	await tween.finished
