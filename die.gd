extends Node2D

signal died

const BULLET := preload("res://pattern_bullet.gd")
const PATTERNS := preload("res://paddle_patterns.gd")
const RUN := preload("res://run_state.gd")
@onready var powers: Node2D = $"../powers"
const HP_UI := preload("res://hp_ui.gd")
const HIT_HURT = preload("uid://cxw44byxs1j4m")
@onready var gettinghit: AudioStreamPlayer2D = $"../../gettinghit"


@export var enabled := true
@export var hit_radius := 0.0
@export var restart_delay := 0.8
@export var reset_run_on_death := true
@export_file("*.tscn") var scene_after_death := ""
@export var death_shake := 15.0
@export var shake_fade := 30.0
@export var invincible_time := 1.0

@onready var player: Node2D = get_parent()

var is_dead := false
var shake := 0.0
var cam: Camera2D
var hp := 1
var invincible := 0.0
var hp_ui: CanvasLayer


func _ready() -> void:
	
	GlobalScript.dead = false
	if hit_radius <= 0.0:
		hit_radius = player_radius()
	hp = GlobalScript.max_hp
	if hp > 1:
		hp_ui = HP_UI.new()
		hp_ui.max_hp = hp
		hp_ui.hp = hp
		add_child(hp_ui)


func _process(delta: float) -> void:
	if shake <= 0.0 or not is_instance_valid(cam):
		return
	cam.offset = Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	shake = move_toward(shake, 0.0, shake_fade * delta)
	if shake <= 0.0:
		cam.offset = Vector2.ZERO


func start_shake() -> void:
	cam = get_viewport().get_camera_2d()
	if cam == null:
		return
	if "shake" in cam:
		cam.shake = death_shake
	else:
		shake = death_shake


func _physics_process(delta: float) -> void:
	if invincible > 0.0:
		invincible -= delta
		player.modulate.a = 0.3 if invincible > 0.0 and fmod(invincible, 0.2) > 0.1 else 1.0
		return
	if not enabled or is_dead:
		return
	var powers = player.get_node_or_null("powers")
	if powers and powers.shielding:
		return
	if powers and powers.dashing:
		return



func bullet_hit() -> void:
	if not enabled or is_dead or invincible > 0.0:
		return
	gettinghit.play()
	hp -= 1
	if hp_ui:
		hp_ui.hp = hp
	if hp <= 0:
		die()
	else:
		invincible = invincible_time
		start_shake()


func die() -> void:
	is_dead = true
	GlobalScript.dead = true
	died.emit()
	
	start_shake()
	player.set_physics_process(false)
	player.visible = false
	if reset_run_on_death:
		PATTERNS.play_time = 0.0
		RUN.reset()
	RUN.just_died = true
	await get_tree().create_timer(restart_delay).timeout
	if not is_inside_tree():
		return
	if scene_after_death == "":
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(scene_after_death)


func player_radius() -> float:
	var col := player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col:
		var circle := col.shape as CircleShape2D
		if circle:
			return circle.radius * absf(col.global_scale.y)
	return 10.0
