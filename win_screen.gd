extends CanvasLayer

const TV := preload("res://background/tv_cutout.png")
const SCREEN := preload("res://background/tv_screen.png")
const BALL := preload("res://Texturat/FinalBall.png")
const CRT := preload("res://shader_globals_override.tscn")
const THEME := preload("res://ui_theme.tres")
const RUN := preload("res://run_state.gd")
const SFX := preload("res://sfx.gd")
const STATIC_SOUND := preload("res://Souns/tv_static.ogg")
const BOUNCE_SOUND := preload("res://Souns/tv_bounce.wav")

const ART_SCALE := 1.8
const SET_BOX := Rect2(131, 28, 369, 270)
const BALL_SIZE := 26.0
const TABLE_Y := 100.0
const BALL_FROM := 150.0
const BALL_STOP := 245.0
const SLIDE_TIME := 3.2
const HOPS: Array[float] = [14.0, 4.0]
const HOP_WAIT := 0.7
const GRAVITY := 320.0
const CUT := 0.2
const TEXT_DELAY := SLIDE_TIME + 0.8

var side := 1.0

var ball: Sprite2D


func _ready() -> void:
	add_to_group("cutaway")
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	var view := get_viewport().get_visible_rect().size

	var back := ColorRect.new()
	back.color = Color(0.129, 0.118, 0.125)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)

	var art := Node2D.new()
	art.position = view / 2.0
	art.scale = Vector2.ONE * ART_SCALE
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(art)

	var tv := Sprite2D.new()
	tv.texture = TV
	art.add_child(tv)

	ball = Sprite2D.new()
	ball.texture = BALL
	ball.scale = Vector2.ONE * BALL_SIZE / BALL.get_width()
	ball.position = Vector2(side * BALL_FROM, TABLE_Y - BALL_SIZE / 2.0)
	art.add_child(ball)

	var box := Sprite2D.new()
	box.texture = TV
	box.region_enabled = true
	box.region_rect = SET_BOX
	box.position = SET_BOX.get_center() - TV.get_size() / 2.0
	art.add_child(box)

	var glass := Sprite2D.new()
	glass.texture = SCREEN
	glass.material = _shader_material("""shader_type canvas_item;
void fragment() {
	vec2 cell = floor(UV * vec2(640.0, 360.0)) + floor(mod(TIME * 24.0, 60.0)) * 7.0;
	float noise = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	float band = smoothstep(0.8, 1.0, fract(UV.y * 1.5 - TIME * 0.35));
	COLOR = vec4(vec3(0.06 + noise * 0.3 + band * 0.1), texture(TEXTURE, UV).a);
}""")
	art.add_child(glass)

	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)

	var crt: ColorRect = CRT.instantiate()
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crt.position = Vector2.ZERO
	crt.size = view
	crt.scale = Vector2.ONE
	add_child(crt)

	_cut_in()
	_move_ball()
	_fade_music()
	_show_text()


func _move_ball() -> void:
	var floor_y := ball.position.y
	var slide := create_tween()
	slide.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	slide.tween_property(ball, "position:x", side * BALL_STOP, SLIDE_TIME)

	var hop := create_tween()
	hop.set_trans(Tween.TRANS_QUAD)
	hop.tween_interval(HOP_WAIT)
	var volume := -8.0
	for height in HOPS:
		var half_time := sqrt(2.0 * height / GRAVITY)
		hop.tween_property(ball, "position:y", floor_y - height, half_time).set_ease(Tween.EASE_OUT)
		hop.tween_property(ball, "position:y", floor_y, half_time).set_ease(Tween.EASE_IN)
		hop.tween_callback(SFX.play.bind(get_tree(), BOUNCE_SOUND, volume, true))
		volume -= 8.0


func _fade_music() -> void:
	var music := get_tree().current_scene.get_node_or_null("AudioStreamPlayer")
	if music:
		create_tween().tween_property(music, "base_volume", -60.0, 2.0)


func _shader_material(code: String) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = code
	var material := ShaderMaterial.new()
	material.shader = shader
	return material


func _cut_in() -> void:
	var noise := ColorRect.new()
	noise.material = _shader_material("""shader_type canvas_item;
void fragment() {
	vec2 cell = floor(FRAGCOORD.xy / 3.0) + floor(mod(TIME * 30.0, 60.0)) * 17.0;
	float grain = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	COLOR = vec4(vec3(grain * 0.8), 1.0);
}""")
	noise.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(noise)

	var stream: AudioStreamOggVorbis = STATIC_SOUND
	stream.loop = true
	var player := AudioStreamPlayer.new()
	player.name = "Static"
	player.stream = stream
	player.volume_db = -4.0
	add_child(player)
	player.play()
	await get_tree().create_timer(CUT).timeout
	noise.queue_free()


func _show_text() -> void:
	var box := VBoxContainer.new()
	box.theme = THEME
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 40)
	box.modulate.a = 0.0
	add_child(box)

	var label := Label.new()
	label.text = "YOU WON"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 280)
	box.add_child(label)

	var button := Button.new()
	button.text = "MAIN MENU"
	button.custom_minimum_size = Vector2(300, 64)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 36)
	button.disabled = true
	button.pressed.connect(_to_menu)
	button.mouse_entered.connect(button.grab_focus)
	box.add_child(button)

	await get_tree().create_timer(TEXT_DELAY).timeout
	var tween := create_tween()
	tween.tween_property(box, "modulate:a", 1.0, 0.6)
	await tween.finished
	button.disabled = false
	button.grab_focus()


func _to_menu() -> void:
	RUN.reset()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
