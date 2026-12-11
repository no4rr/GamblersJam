extends Area2D
const SHPATA = preload("uid://by1c3uomu4jwt")

var type

func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	pass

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
			body.add_child(instance)
		
		queue_free()
