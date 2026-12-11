extends Control
@onready var shpata_timer_ui: Label = $shpata_timer
@onready var shpata_timer: Timer = $"../Shpata timer"
@onready var dash_cooldown_ui: Label = $dash_cooldown
@onready var dash_cooldown: Timer = $"../Shoki/powers/dash_cooldown"
@onready var slowmo_cooldown: Timer = $"../Shoki/powers/slowmo_cooldown"
@onready var slowmo_cooldown_ui: Label = $slowmo_cooldown

func _ready() -> void:
	pass 

func _process(_delta: float) -> void:
	if not shpata_timer.is_stopped():
		shpata_timer_ui.text = "%.2f" % shpata_timer.time_left
	if not dash_cooldown.is_stopped():
		dash_cooldown_ui.text = "%.2f" % dash_cooldown.time_left
	if not slowmo_cooldown.is_stopped():
		slowmo_cooldown_ui.text = "%.2f" % slowmo_cooldown.time_left
