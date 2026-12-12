extends Control
@onready var dash_cooldown_ui: Label = $dash_cooldown
@onready var dash_cooldown: Timer = $"../Shoki/powers/dash_cooldown"
@onready var slowmo_cooldown: Timer = $"../Shoki/powers/slowmo_cooldown"
@onready var slowmo_cooldown_ui: Label = $slowmo_cooldown
@onready var pong_1: Node2D = $"../PONG1"
@onready var shield_cooldown_ui: Label = $"shield cooldown"
@onready var shield_cooldown: Timer = $"../Shoki/powers/shield_cooldown"

@onready var hp: Label = $hp


func _ready() -> void:
	pass 

func _process(_delta: float) -> void:
	if not dash_cooldown.is_stopped():
		dash_cooldown_ui.text = "%.2f" % dash_cooldown.time_left
	else:
		dash_cooldown_ui.text = ""
	if not slowmo_cooldown.is_stopped():
		slowmo_cooldown_ui.text = "%.2f" % slowmo_cooldown.time_left
	else:
		slowmo_cooldown_ui.text = ""
	if not shield_cooldown.is_stopped():
		shield_cooldown_ui.text = "%.2f" % shield_cooldown.time_left
		
	if get_tree().current_scene.name == "boss":
		hp.text = str(pong_1.health)
	
	
