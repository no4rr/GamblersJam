extends Node

var canShoot = false
var playerCanMove = true
var dead = false
var max_hp := 3

var vhs_intensity := 1.0:
	set(value):
		vhs_intensity = value
		RenderingServer.global_shader_parameter_set("vhs_intensity", value)

signal paddleHit(count)

var using_pad := false
var pad_device := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.5):
		using_pad = true
		pad_device = event.device
	elif event is InputEventKey or event is InputEventMouseButton:
		using_pad = false


func pad_label(ability: String) -> String:
	var pad := Input.get_joy_name(pad_device).to_lower()
	var names := {"sword": "LT", "slowmo": "B", "shield": "Y", "dash": "RT"}
	if pad.contains("nintendo") or pad.contains("switch") or pad.contains("pro controller") or pad.contains("joy-con"):
		names = {"sword": "ZL", "slowmo": "A", "shield": "X", "dash": "ZR"}
	elif pad.contains("playstation") or pad.contains("dualsense") or pad.contains("dualshock") or pad.contains("ps3") or pad.contains("ps4") or pad.contains("ps5"):
		names = {"sword": "L2", "slowmo": "CIRCLE", "shield": "TRIANGLE", "dash": "R2"}
	return names[ability]

var timesPaddleHit: int = 3:
	set(value):
		timesPaddleHit = value
		paddleHit.emit(value)
