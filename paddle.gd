extends Area2D
@onready var shoki: CharacterBody2D = $"../Shoki"
@onready var tavani: Area2D = $"../Tavani"
@onready var toka: Area2D = $"../Toka"
@onready var home_y: float = global_position.y
@onready var main = get_tree().get_root().get_node("main")   
const PROJECTILES = preload("uid://dm8qyq7v5jxuo")
@onready var shoot_time: Timer = $shootTime 
@export var shoot_dir: float = 0.0   #per me shoot left and right :3

var speed: float = 400.0
var reach: float = 35.0
var half_height: float = 65.0
var arrival_budget: float = 0.2
var lock_time: float = 0.3
var responsiveness: float = 8.0
var paddle_velocity: float = 0.0

var can_shoot := false
var unlocked := false

signal facing
signal shot


func _ready():
	GlobalScript.paddleHit.connect(_on_paddle_hit)
	shoot_time.one_shot = true
	start_random_timer()


func start_random_timer():
	shoot_time.start(randf_range(2.0, 5.0))


func _on_paddle_hit(count: int):
	if count >= 3:
		unlocked = true


func _on_shoot_time_timeout():
	if unlocked and is_facing_paddle():
		shoot()
	start_random_timer()


func is_facing_paddle() -> bool:
	return signf(shoki.direction.x) == signf(global_position.x - shoki.global_position.x)


func shoot():
	var instance = PROJECTILES.instantiate()
	instance.dir = shoot_dir
	instance.spawnPos = global_position
	instance.spawnRot = shoot_dir
	main.add_child.call_deferred(instance)
	shot.emit()

func _physics_process(delta: float) -> void:
	var approaching := is_facing_paddle()
	var target_velocity: float = chase_velocity() if approaching else return_velocity()
	paddle_velocity = lerpf(paddle_velocity, target_velocity, 1.0 - exp(-responsiveness * delta))
	var next_y: float = global_position.y + paddle_velocity * delta

	if approaching:
		facing.emit()

	if approaching and arrival_time() < lock_time:
		next_y = clampf(next_y, shoki.global_position.y - reach, shoki.global_position.y + reach)

	global_position.y = clampf(
		next_y,
		tavani.global_position.y + half_height,
		toka.global_position.y - half_height
	)
	


func arrival_time() -> float:
	return absf(shoki.global_position.x - global_position.x) / absf(shoki.velocity.x)


func return_velocity() -> float:
	return clampf((home_y - global_position.y) * 2.0, -speed * 0.4, speed * 0.4)


func chase_velocity() -> float:
	var landing_y: float = clampf(shoki.global_position.y, tavani.global_position.y, toka.global_position.y)
	var offset: float = landing_y - global_position.y
	var shortfall: float = absf(offset) - reach
	if shortfall <= 0.0:
		return 0.0
	var required_speed: float = shortfall / maxf(arrival_time() * arrival_budget, 0.1)
	return signf(offset) * maxf(minf(shortfall * 6.0, speed), required_speed) + shoki.velocity.y
