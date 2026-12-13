extends Area2D

signal hit_player

var dir := Vector2.RIGHT
var speed := 200.0
var curve := 0.0
var life := 6.0
var radius := 5.0
var color := Color(1, 0.3, 0.5)
var accel := 0.0
var max_speed := 900.0
var stop_after := -1.0
var stop_hold := 0.5
var aim_at: Node2D = null
var aim_speed := 350.0
var split_after := -1.0
var warn_time := 0.0
var warn_color := Color.WHITE
var on_split: Callable
var path: Callable
var fade_time := 0.35
var fading := false

var age := 0.0
var aimed := false
var glow: Sprite2D
static var glow_texture: GradientTexture2D
static var glow_material: CanvasItemMaterial


func _ready() -> void:
	print()	
	monitorable = false
	var shape := CircleShape2D.new()
	shape.radius = radius
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)
	body_entered.connect(_on_body_entered)

	glow = make_glow(radius)
	add_child(glow)


static func make_glow(glow_radius: float) -> Sprite2D:
	if glow_texture == null:
		var gradient := Gradient.new()
		gradient.colors = [Color(1, 1, 1, 0.2), Color(1, 1, 1, 0)]
		glow_texture = GradientTexture2D.new()
		glow_texture.gradient = gradient
		glow_texture.fill = GradientTexture2D.FILL_RADIAL
		glow_texture.fill_from = Vector2(0.5, 0.5)
		glow_texture.fill_to = Vector2(0.5, 0.0)
		glow_material = CanvasItemMaterial.new()
		glow_material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var sprite := Sprite2D.new()
	sprite.texture = glow_texture
	sprite.material = glow_material
	sprite.scale = Vector2.ONE * glow_radius * 8.0 / glow_texture.width
	sprite.show_behind_parent = true
	return sprite


func _physics_process(delta: float) -> void:
	age += delta

	if split_after >= 0.0:
		if age >= split_after:
			if on_split.is_valid():
				on_split.call(global_position)
			queue_free()
			return
		if warn_time > 0.0 and age >= split_after - warn_time:
			queue_redraw()

	if stop_after >= 0.0 and not aimed and age >= stop_after:
		if age < stop_after + stop_hold:
			return
		aimed = true
		if is_instance_valid(aim_at):
			dir = (aim_at.global_position - global_position).normalized()
		speed = aim_speed

	if curve != 0.0:
		dir = dir.rotated(deg_to_rad(curve) * delta)
	if accel != 0.0:
		speed = clampf(speed + accel * delta, 0.0, max_speed)

	if path.is_valid():
		global_position = path.call(age)
	else:
		global_position += dir * speed * delta

	life -= delta
	if life <= fade_time:
		vanish()
		var left := clampf(life / fade_time, 0.0, 1.0)
		scale = Vector2.ONE * left
		modulate.a = left
	if life <= 0.0:
		queue_free()


func vanish() -> void:
	if fading:
		return
	fading = true
	life = minf(life, fade_time)
	set_deferred("monitoring", false)


func _draw() -> void:
	var c := color
	if split_after >= 0.0 and warn_time > 0.0:
		c = color.lerp(warn_color, clampf((age - split_after + warn_time) / warn_time, 0.0, 1.0))
	glow.modulate = c
	draw_circle(Vector2.ZERO, radius, c)
	
	

func _on_body_entered(body: Node2D) -> void:
	if fading or body.name != "Shoki":
		return
	var powers = body.get_node_or_null("powers")
	if powers and powers.shielding:
		queue_free()
		return
	if powers and powers.dashing:
		return
	var die = body.get_node_or_null("die")
	if die:
		die.bullet_hit()
	hit_player.emit()
	queue_free()
