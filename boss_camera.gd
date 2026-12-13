extends Camera2D
const FLASH_FADE := 0.2
const RUN := preload("res://run_state.gd")
const SFX := preload("res://sfx.gd")
const DEATH_SOUND := preload("res://Souns/boss_death.wav")
const DEATH_TIME := 2.1
const DEATH_SHAKE := 14.0

var shake = 0

func _process(delta: float) -> void:
	offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	shake = move_toward(shake, 0.0, 30.0 * delta)
	
func _on_shpata_dealing_dmg() -> void:
	flash(0.1)
	shake = 5
	
func flash(strength: float) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	var rect := ColorRect.new()
	rect.color = Color(1, 1, 1, strength)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	add_child(layer)

	var tween := create_tween()
	tween.set_ignore_time_scale()
	tween.tween_property(rect, "color:a", 0.0, FLASH_FADE)
	
	await tween.finished


func _on_pong_1_death() -> void:
	#flash(1)
	RUN.boss_killed()
	SFX.play(get_tree(), DEATH_SOUND)

	var boss: Node2D = $"../PONG1"
	boss.set_physics_process(false)
	boss.paddle_velocity = 0.0
	var home := boss.position
	var rattle := func(strength: float) -> void:
		boss.position = home + Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		shake = strength
	var tween := create_tween()
	tween.set_ignore_time_scale()
	tween.tween_method(rattle, DEATH_SHAKE, 4.0, DEATH_TIME)
	await tween.finished
	get_tree().change_scene_to_file("res://node_2d.tscn")
