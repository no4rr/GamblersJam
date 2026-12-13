extends CanvasLayer

const FRAMES: Array[Texture2D] = [
	preload("res://win_anim/final1.png"),
	preload("res://win_anim/final2.png"),
	preload("res://win_anim/final3.png"),
	preload("res://win_anim/final4.png"),
	preload("res://win_anim/final5.png"),
	preload("res://win_anim/final6.png"),
	preload("res://win_anim/final7.png"),
	preload("res://win_anim/final8.png"),
	preload("res://win_anim/final9.png"),
	preload("res://win_anim/final10.png"),
	preload("res://win_anim/final11.png"),
	preload("res://win_anim/final12.png"),
	preload("res://win_anim/final13.png"),
	preload("res://win_anim/final14.png"),
	preload("res://win_anim/final15.png"),
]
const CRT := preload("res://shader_globals_override.tscn")
const THEME := preload("res://ui_theme.tres")
const CREDITS_FONT := preload("res://credits_font.ttf")
const RUN := preload("res://run_state.gd")
const SFX := preload("res://sfx.gd")
const STATIC_SOUND := preload("res://Souns/tv_static.ogg")
const BOUNCE_SOUND := preload("res://Souns/tv_bounce.wav")
const SMASH_SOUND := preload("res://Souns/glass_smash.wav")

const FRAME_TIME := 0.1
const SMASH_FRAME := 8 # final9.png, just before the shards burst
const CUT := 0.2
const TEXT_DELAY := 0.5
const CREDITS_DELAY := 2.0
const CREDITS := {
	"ART TEAM": ["Edned", "@ghostplums", "@dexcantleaf", "@mollpembe"],
	"DEV TEAM": ["bob", "bandy", "no4r"],
}

var art: Sprite2D
var static_back: ColorRect


func _ready() -> void:
	add_to_group("cutaway")
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	var view := get_viewport().get_visible_rect().size

	var back := ColorRect.new()
	back.color = Color(0.129, 0.118, 0.125)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(back)

	var frame_size := FRAMES[0].get_size()
	art = Sprite2D.new()
	art.texture = FRAMES[0]
	art.position = view / 2.0
	art.scale = Vector2.ONE * maxf(view.x / frame_size.x, view.y / frame_size.y)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(art)

	static_back = ColorRect.new()
	static_back.material = _shader_material("""shader_type canvas_item;
void fragment() {
	vec2 cell = floor(UV * vec2(640.0, 360.0)) + floor(mod(TIME * 24.0, 60.0)) * 7.0;
	float noise = fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
	float band = smoothstep(0.8, 1.0, fract(UV.y * 1.5 - TIME * 0.35));
	COLOR = vec4(vec3(0.06 + noise * 0.3 + band * 0.1), 1.0);
}""")
	static_back.set_anchors_preset(Control.PRESET_FULL_RECT)
	static_back.visible = false
	add_child(static_back)

	var copy := BackBufferCopy.new()
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	add_child(copy)

	var crt: ColorRect = CRT.instantiate()
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crt.position = Vector2.ZERO
	crt.size = view
	crt.scale = Vector2.ONE
	add_child(crt)

	_fade_music()
	_play_animation()


func _play_animation() -> void:
	# Let the screen draw once so a load hitch doesn't eat the first frames.
	await get_tree().process_frame
	await get_tree().process_frame
	# One running clock, since a timer per frame overshoots and slows it down.
	var time := 0.0
	var smashed := false
	while time < FRAMES.size() * FRAME_TIME:
		var frame := int(time / FRAME_TIME)
		art.texture = FRAMES[frame]
		if frame >= SMASH_FRAME and not smashed:
			smashed = true
			SFX.play(get_tree(), SMASH_SOUND, 0.0, true)
		await get_tree().process_frame
		time += get_process_delta_time()
	SFX.play(get_tree(), BOUNCE_SOUND, 0.0, true)
	static_back.visible = true
	_cut_in()
	_show_text()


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

	var credits := _make_credits()
	label.add_child(credits)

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

	await get_tree().create_timer(CREDITS_DELAY).timeout
	var swap := create_tween()
	swap.tween_property(label, "self_modulate:a", 0.0, 0.5)
	swap.tween_property(credits, "modulate:a", 1.0, 0.6)


func _make_credits() -> HBoxContainer:
	var columns := HBoxContainer.new()
	columns.set_anchors_preset(Control.PRESET_CENTER)
	columns.grow_horizontal = Control.GROW_DIRECTION_BOTH
	columns.grow_vertical = Control.GROW_DIRECTION_BOTH
	columns.add_theme_constant_override("separation", 70)
	columns.modulate.a = 0.0
	for team: String in CREDITS:
		var column := VBoxContainer.new()
		column.add_theme_constant_override("separation", -8)
		columns.add_child(column)
		column.add_child(_credit_line(team, 64))
		for person: String in CREDITS[team]:
			column.add_child(_credit_line(person, 46))
	return columns


func _credit_line(text: String, font_size: int) -> Label:
	var line := Label.new()
	line.text = text
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.add_theme_font_override("font", CREDITS_FONT)
	line.add_theme_font_size_override("font_size", font_size)
	return line


func _to_menu() -> void:
	RUN.reset()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
