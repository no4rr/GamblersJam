extends CanvasLayer

@onready var shoki: Node = $"../Shoki"
@onready var powers: Node = $"../Shoki/powers"
@onready var slots: HBoxContainer = $Slots


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	visible = not get_tree().paused

	for slot in slots.get_children():
		slot.update(powers, shoki.has_node("shpata"))

	var ball: Vector2 = shoki.get_global_transform_with_canvas().origin
	var behind := slots.get_global_rect().grow(20.0).has_point(ball)
	slots.modulate.a = move_toward(slots.modulate.a, 0.3 if behind else 1.0, delta * 5.0)
