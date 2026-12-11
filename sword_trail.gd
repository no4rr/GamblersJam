extends Line2D

@export var lifetime := 0.1
@export var tip := Vector2(0, -58)

# Biggest angle between two points of the arc
const MAX_ANGLE_STEP := deg_to_rad(6)

var emitting := false
var samples: Array[Dictionary] = []

@onready var sword: Node2D = get_parent()

func start() -> void:
	samples.clear()
	clear_points()
	emitting = true

func stop() -> void:
	add_sample()
	emitting = false

func add_sample() -> void:
	samples.append({"age": 0.0, "rot": sword.global_rotation})

func _process(delta: float) -> void:
	for sample in samples:
		sample.age += delta

	if emitting:
		add_sample()

	while not samples.is_empty() and samples[0].age > lifetime:
		samples.pop_front()

	clear_points()
	for i in range(samples.size() - 1):
		var from: float = samples[i].rot
		var turn := angle_difference(from, samples[i + 1].rot)
		var steps := ceili(absf(turn) / MAX_ANGLE_STEP)
		for step in steps:
			add_tip_point(from + turn * step / steps)

	if not samples.is_empty():
		add_tip_point(samples[-1].rot)

func add_tip_point(rot: float) -> void:
	add_point(Transform2D(rot, sword.global_scale, 0.0, sword.global_position) * tip)
