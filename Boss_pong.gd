extends StaticBody2D
const RUN := preload("res://run_state.gd")

@onready var shoki: CharacterBody2D = $"../Shoki"
@onready var muri1: CollisionShape2D = $"../Toka/CollisionShape2D3"
@onready var muri2: CollisionShape2D = $"../Toka/CollisionShape2D4"

@onready var home_x: float = global_position.x

var speed: float = 400.0
var reach: float = 35.0
var half_height: float = 65.0
var arrival_budget: float = 0.2
var lock_time: float = 0.3
var responsiveness: float = 8.0
var paddle_velocity: float = 0.0

var sent := false
var sent_x: float = 0.0
var sent_speed: float = 0.0

var max_health := 200
var health := max_health
var dead := false

signal death

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if RUN.boss_health > 0:
		health = RUN.boss_health


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _physics_process(delta: float) -> void:
	if sent:
		follow_orders(delta)
	else:
		chase(delta)

	if health <= 0 and not dead:
		dead = true
		death.emit()


func send_to(x: float, at_speed: float) -> void:
	sent = true
	sent_x = x
	sent_speed = at_speed


func release() -> void:
	sent = false


func follow_orders(delta: float) -> void:
	var next_x := move_toward(global_position.x, sent_x, sent_speed * delta)
	paddle_velocity = (next_x - global_position.x) / delta
	global_position.x = next_x


func chase(delta: float) -> void:
	var target_velocity: float = chase_velocity()
	paddle_velocity = lerpf(paddle_velocity, target_velocity, 1.0 - exp(-responsiveness * delta))
	var next_x: float = global_position.x + paddle_velocity * delta


	if arrival_time() < lock_time:
		next_x = clampf(next_x, shoki.global_position.x - reach, shoki.global_position.x + reach)

	global_position.x = clampf(
		next_x,
		muri1.global_position.x + half_height,
		muri2.global_position.x - half_height
	)

func arrival_time() -> float:
	return absf(shoki.global_position.x - global_position.x) / absf(shoki.velocity.x)


func return_velocity() -> float:
	return clampf((home_x - global_position.x) * 2.0, -speed * 0.4, speed * 0.4)


func chase_velocity() -> float:
	var landing_x: float = clampf(shoki.global_position.x, muri1.global_position.x, muri2.global_position.x)
	var offset: float = landing_x - global_position.x
	var shortfall: float = absf(offset) - reach
	if shortfall <= 0.0:
		return 0.0
	var required_speed: float = shortfall / maxf(arrival_time() * arrival_budget, 0.1)
	return signf(offset) * maxf(minf(shortfall * 6.0, speed), required_speed) + shoki.velocity.x
