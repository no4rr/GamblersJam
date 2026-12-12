extends Area2D
const SHPATA = preload("uid://by1c3uomu4jwt")

var type

const FRAME := 0.05

func _ready() -> void:
	var sprite: Sprite2D = $Sprite2D
	var full := sprite.scale
	sprite.scale = full * 1.2

	var tween := create_tween()
	tween.tween_interval(FRAME)
	tween.tween_callback(sprite.set_scale.bind(full * 1.1))
	tween.tween_interval(FRAME)
	tween.tween_callback(sprite.set_scale.bind(full))
	tween.tween_interval(FRAME)
	tween.tween_callback(sprite.hide)
	tween.tween_interval(FRAME)
	tween.tween_callback(sprite.show)

func _on_body_entered(body: Node2D) -> void:
	var powers_node = body.get_node_or_null("powers")
	if powers_node:
		
		if type == "dash":
			powers_node.has_dash = true
		elif type == "slowmo":
			powers_node.has_slowmo = true
		elif type == "shield":
			powers_node.has_shield = true
		else: 
			powers_node.has_sword = true
			var instance = SHPATA.instantiate()
			body.add_child.call_deferred(instance)
		
		queue_free()
