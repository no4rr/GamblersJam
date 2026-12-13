extends Area2D

signal start_boss(paddle: Area2D)

var shoki
var paddle
var powers
signal dealing_dmg

const SFX := preload("res://sfx.gd")
const HIT_SOUND := preload("res://Souns/sword_hit.wav")

const SWEEP_ANGLE := deg_to_rad(6)
const SWEEP_DISTANCE := 4.0

var swinging := false
var has_hit := false
var last_position: Vector2
var last_rotation: float

@onready var hitbox: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	scale = Vector2(1,1)
	
	if get_tree().current_scene.name != "boss":
		start_boss.connect(get_viewport().get_camera_2d()._on_start_boss, CONNECT_DEFERRED)
		scale = Vector2(1.3,1.3)
		
	shoki = get_parent()
	paddle = get_tree().current_scene.find_child("PONG1", true, false)
	powers = get_parent().get_node("powers")

func start_swing() -> void:
	swinging = true
	has_hit = false
	last_position = global_position
	last_rotation = rotation
	sweep()

func stop_swing() -> void:
	sweep()
	swinging = false

func _process(_delta: float) -> void:
	if swinging:
		sweep()
		
func sweep() -> void:
	var turn := rotation - last_rotation
	var distance := last_position.distance_to(global_position)
	var steps := maxi(1, maxi(ceili(absf(turn) / SWEEP_ANGLE), ceili(distance / SWEEP_DISTANCE)))

	for step in steps + 1:
		if has_hit:
			break
		var weight := float(step) / steps
		var rot: float = shoki.global_rotation + last_rotation + turn * weight
		check_hit(Transform2D(rot, global_scale, 0.0, last_position.lerp(global_position, weight)))

	last_position = global_position
	last_rotation = rotation

func check_hit(pose: Transform2D) -> void:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = hitbox.shape
	query.transform = pose * hitbox.transform
	query.collision_mask = collision_mask
	query.collide_with_areas = true

	for result in get_world_2d().direct_space_state.intersect_shape(query):
		if result.collider.is_in_group("paddles"):
			hit(result.collider)
			return

func hit(target: Node2D) -> void:
	has_hit = true
	SFX.play(get_tree(), HIT_SOUND, -10.0, true)
	if target is Area2D:
		start_boss.emit(target)
	else:
		paddle.health = paddle.health - 10
		shoki.velocity.y = 350
		dealing_dmg.emit()
