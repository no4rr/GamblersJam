extends Area2D

signal start_boss(paddle: Area2D)

var shoki
var paddle
var powers
signal dealing_dmg

var touching

func _ready() -> void:
	scale = Vector2(1,1)
	
	if get_tree().current_scene.name != "boss":
		start_boss.connect(get_viewport().get_camera_2d()._on_start_boss, CONNECT_DEFERRED)
		scale = Vector2(1.5,1.5)
		
	shoki = get_parent()
	paddle = get_tree().current_scene.find_child("PONG1", true, false)
	powers = get_parent().get_node("powers")
	
	
func _process(delta: float) -> void:
	if powers.attacking and touching:
		print("deal dmg")
		paddle.health = paddle.health - 10
		shoki.velocity.y = shoki.velocity.y + 750
		dealing_dmg.emit()
		touching = false

	
func _on_area_entered(area: Area2D) -> void:
	if powers.attacking and area.is_in_group("paddles"):
		print("hi")
		start_boss.emit(area)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("paddles"):
		touching = true
	
func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("paddles"):
		touching = false
