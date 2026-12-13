extends AudioStreamPlayer

@export var song: AudioStream = preload("res://Souns/LOOPSONG.ogg")
@export var options_path: NodePath = "../Options"
@export var dulled_volume_db := -8.0
@export var dulled_cutoff_hz := 700.0
@export var fade_speed := 5.0
@export var slowmo_pitch := 0.65
@export var pitch_speed := 3.0

const MUSIC_BUS := "Music"

var options: CanvasItem
var base_volume := 0.0
var dull := 0.0
var filter: AudioEffectLowPassFilter


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if stream == null:
		stream = song
	base_volume = volume_db
	options = get_node_or_null(options_path) as CanvasItem
	setup_bus()
	finished.connect(play)
	play()


func setup_bus() -> void:
	var index := AudioServer.get_bus_index(MUSIC_BUS)
	if index == -1:
		index = AudioServer.bus_count
		AudioServer.add_bus(index)
		AudioServer.set_bus_name(index, MUSIC_BUS)
		AudioServer.set_bus_send(index, "Master")
		var effect := AudioEffectLowPassFilter.new()
		effect.cutoff_hz = 20000.0
		AudioServer.add_bus_effect(index, effect)
	filter = AudioServer.get_bus_effect(index, 0) as AudioEffectLowPassFilter
	bus = MUSIC_BUS


func _process(delta: float) -> void:
	var slowed := Engine.time_scale < 1.0
	var real_delta := delta / maxf(Engine.time_scale, 0.01)
	pitch_scale = move_toward(pitch_scale, slowmo_pitch if slowed else 1.0, pitch_speed * real_delta)
	var target := 1.0 if options and options.visible else 0.0
	dull = move_toward(dull, target, fade_speed * delta)
	volume_db = base_volume + dulled_volume_db * dull
	if filter:
		filter.cutoff_hz = 20000.0 * pow(dulled_cutoff_hz / 20000.0, dull)
