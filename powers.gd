extends Node2D
@onready var shoki: CharacterBody2D = $".."
@onready var pong_1: Node2D = $"../../PONG1" 
@onready var slowmo_cooldown: Timer = $slowmo_cooldown
@onready var dash_cooldown: Timer = $dash_cooldown
@onready var shield_cooldown: Timer = $shield_cooldown
@onready var slowmo_duration: Timer = $slowmo_duration
@onready var dash_duration: Timer = $dash_duration
@onready var shield_duration: Timer = $shield_duration
@onready var sword_duration: Timer = $sword_duration

const SFX := preload("res://sfx.gd")
const DASH_SOUND := preload("res://Souns/dash.wav")
const SHIELD_SOUND := preload("res://Souns/shield.wav")
const SWORD_SOUND := preload("res://Souns/sword.wav")

signal dealing_dmg

var dash_speed = 400
var dash_speed_boss = 1000

var has_slowmo = false
var has_dash = false
var has_shield = false
var has_sword = false

var attacking = false
var shielding = false
var dashing = false


func _ready() -> void:
	var gradient := Gradient.new()
	gradient.colors = [Color.WHITE, Color.BLACK]
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.width = 256
	texture.height = 256
	var light := PointLight2D.new()
	light.texture = texture
	light.energy = 0.8
	shoki.add_child.call_deferred(light)
	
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
	
	if Input.is_action_just_pressed("shield") and has_shield:
		shield()
		
	if Input.is_action_just_pressed("attack") and has_sword:
		attack()

func slowmo() -> void:
	has_slowmo = false
	Engine.time_scale = 0.5
	slowmo_duration.start()
	slowmo_cooldown.start()

func shield() -> void:
	has_shield = false
	shielding = true
	SFX.play(get_tree(), SHIELD_SOUND, -12.0)
	shoki.get_node("Shield").visible = true
	shield_duration.start()
	shield_cooldown.start()
	
func dash() -> void:
	has_dash = false
	dashing = true
	SFX.play(get_tree(), DASH_SOUND, 4.0)
	
	if get_tree().current_scene.name == "boss":
		var direction := Vector2.ZERO
		if GlobalScript.playerCanMove:
			direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if direction == Vector2.ZERO:
			direction = shoki.velocity
		shoki.velocity = direction.normalized() * dash_speed_boss
	else:
		shoki.speed += dash_speed
	
	dash_duration.start()
	dash_cooldown.start()

	
func attack() -> void:
	var shpata = get_parent().get_node_or_null("shpata")  
	var trail = shpata.get_node("sword_trail")
	var tween = create_tween()
	
	has_sword = false
	SFX.play(get_tree(), SWORD_SOUND, -8.0)
	sword_duration.start()
	toggle_attack()
	
	#animacioni
	shpata.rotation = 0
	trail.start()
	shpata.start_swing()
	tween.tween_property(shpata, "rotation", deg_to_rad(-180), 0.1).from(deg_to_rad(0))
	tween.tween_callback(trail.stop)
	tween.tween_callback(shpata.stop_swing)
	tween.tween_callback(toggle_attack)
	tween.tween_property(shpata, "rotation", deg_to_rad(-90), 0.07)
	
func toggle_attack() -> void:
	attacking = not attacking
	
func _on_slowmo_duration_timeout() -> void:
	Engine.time_scale = 1

func _on_dash_duration_timeout() -> void:
	dashing = false
	if get_tree().current_scene.name != "boss":
		shoki.speed -= dash_speed

func _on_shield_duration_timeout() -> void:
	shoki.get_node("Shield").visible = false
	shielding = false

func _on_dash_cooldown_timeout() -> void:
	has_dash = true
	

func _on_slowmo_cooldown_timeout() -> void:
	has_slowmo = true

func _on_shield_cooldown_timeout() -> void:
	has_shield = true



func _on_sword_duration_timeout() -> void:
	has_sword = true

func _exit_tree() -> void:
	Engine.time_scale = 1
