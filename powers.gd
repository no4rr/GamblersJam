extends Node2D
@onready var shoki: CharacterBody2D = $".."

signal power_timer_start
signal slowmo_cooldown_start
signal dash_cooldown_start

var shoki_start_speed = 400

var has_slowmo = false
var has_dash = false
var has_shield = false
var has_sword = false

func _process(delta: float) -> void:
	if Input.is_action_pressed("slowmo") and has_slowmo:
		slowmo()
	
	if Input.is_action_just_pressed("ui_accept") and has_dash:
		dash()

func slowmo() -> void:
	has_slowmo = false
	Engine.time_scale = 0.5
	power_timer_start.emit()
	slowmo_cooldown_start.emit()
	
func dash() -> void:
	has_dash = false
	shoki_start_speed = shoki.SPEED
	shoki.SPEED = shoki.SPEED + 300 
	power_timer_start.emit()
	dash_cooldown_start.emit()
	
func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	shoki.SPEED = shoki_start_speed

func _on_dash_cooldown_timeout() -> void:
	has_dash = true

func _on_slowmo_cooldown_timeout() -> void:
	has_slowmo = true
