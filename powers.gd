extends Node2D
@onready var shoki: CharacterBody2D = $".."
@onready var pong_1: StaticBody2D = $"../../PONG1"

signal power_timer_start
signal slowmo_cooldown_start
signal dash_cooldown_start
signal dealing_dmg

var dash_speed = 300
var dash_speed_boss = 1000

var shoki_start_speed

var has_slowmo = false
var has_dash = false
var has_shield = false
var has_sword = false

var attacking = false

func _ready() -> void:
	if get_tree().current_scene.name == "boss":
		has_sword = true
		has_dash = true 
		has_shield = true
		has_slowmo = true

func _process(_delta: float) -> void:
	if Input.is_action_pressed("slowmo") and has_slowmo:
		slowmo()
	
	if Input.is_action_just_pressed("dash") and has_dash:
		dash()
		
	if Input.is_action_just_pressed("ui_accept") and has_sword:
		attack()

func slowmo() -> void:
	has_slowmo = false
	Engine.time_scale = 0.5
	power_timer_start.emit()
	slowmo_cooldown_start.emit()
	
func dash() -> void:
	has_dash = false
	
	shoki_start_speed = shoki.speed
	
	if get_tree().current_scene.name == "boss":
		shoki.velocity = shoki.velocity.normalized() * dash_speed_boss
	else:
		shoki.speed += dash_speed
	
	power_timer_start.emit()
	dash_cooldown_start.emit()

	
func attack() -> void:
	var shpata = get_parent().get_node_or_null("shpata")  
	var trail = shpata.get_node("sword_trail")
	var tween = create_tween()
	
	toggle_attack()
	
	#animacioni
	shpata.rotation = 0
	trail.start()
	tween.tween_property(shpata, "rotation", deg_to_rad(-180), 0.1).from(deg_to_rad(0))
	tween.tween_callback(trail.stop)
	tween.tween_callback(toggle_attack)
	tween.tween_property(shpata, "rotation", deg_to_rad(-90), 0.07)
	
	
	
func toggle_attack() -> void:
	attacking = not attacking
	
func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	if get_tree().current_scene.name != "boss":
		shoki.speed = shoki_start_speed 
	#shoki.velocity = shoki.velocity.normalized() * shoki_start_speed

func _on_dash_cooldown_timeout() -> void:
	has_dash = true

func _on_slowmo_cooldown_timeout() -> void:
	has_slowmo = true
