extends Node

const RUN := preload("res://run_state.gd")
const WIN_SCREEN := preload("res://win_screen.gd")

const PAST := 45.0

@onready var shoki: CharacterBody2D = $"../Shoki"

var side := 0.0
var edge := 0.0


func _ready() -> void:
	if RUN.dead_paddle == "":
		set_physics_process(false)
		return
	var paddle: Node2D = get_parent().get_node(RUN.dead_paddle)
	side = signf(paddle.position.x)
	edge = paddle.position.x + side * PAST
	paddle.visible = false
	paddle.process_mode = Node.PROCESS_MODE_DISABLED
	paddle.queue_free()
	if side < 0.0:
		shoki.direction.x = 1
		shoki.rotation = PI


func _physics_process(_delta: float) -> void:
	if GlobalScript.dead or (shoki.global_position.x - edge) * side <= 0.0:
		return
	set_physics_process(false)
	Engine.time_scale = 1.0
	get_tree().paused = true
	var screen := WIN_SCREEN.new()
	screen.side = side
	get_parent().add_child(screen)
