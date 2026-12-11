extends Area2D

signal start_boss(paddle: Area2D)

func _ready() -> void:
	start_boss.connect(get_viewport().get_camera_2d()._on_start_boss, CONNECT_DEFERRED)


func _on_area_entered(area: Area2D) -> void:
	var powers = get_parent().get_node("powers")
	
	if powers.attacking and area.is_in_group("paddles"):
		start_boss.emit(area)
