extends Node2D

signal player_hit

const BULLET := preload("res://pattern_bullet.gd")

static var play_time := 0.0
static var last_counted_frame := -1

@export var require_unlock := true
@export var windup := 0.25
@export var pause_between_patterns := 0.4
@export var final_level_pause := 0.55
@export var finish_pattern_when_faced := true
@export var start_speed := 80.0
@export var full_speed := 110.0
@export var levels_to_full := 4
@export var minutes_to_full_speed := 8.6
@export var start_density := 0.22
@export var max_density := 0.8
@export var bullet_color := Color(0.706, 0.706, 0.431)
@export var max_level_color := Color(1, 0.1, 0.1)
@export var kill_on_hit := false
@export var bullet_size := 6.0
@export var bomb_color := Color(1, 0.78, 0.35)
@export var bomb_every := 6
@export var wall_gap_extra := 36.0
@export var wall_count := 4
@export var max_walls := 2
@export var wall_interval_min := 1.4
@export var wall_interval_max := 1.8
@export var spawn_offset := 30.0
@export var clear_radius := 110.0
@export var clear_when_shoki_within := 300.0
@export var shoot_sound_node: AudioStreamPlayer2D
@export var shoot_sound: AudioStream = preload("res://Souns/laserShoot.wav")
@export var shoot_volume_db := -10.0
@export var shoot_sound_gap := 0.08

@onready var paddle = get_parent()
@onready var shoki: CharacterBody2D = paddle.get_node("../Shoki")

var patterns := ["ring", "spiral", "aimed_fan", "flower", "random_burst"]
var new_attacks := ["split_bombs", "stop_and_aim", "accel_lines", "wave_wall", "twin_spirals", "sniper", "rotating_cross"]
static var current_level := 0
var pattern_index := 0
var attack_count := 0
var attacking := false
var run_id := 0
var last_shot_sound := -1.0


func level_up() -> void:
	current_level += 1


func _physics_process(delta: float) -> void:
	
	if Engine.get_physics_frames() != last_counted_frame:
		last_counted_frame = Engine.get_physics_frames()
		play_time += delta
	clear_near_paddle()
	var away := is_facing_away()
	if away and not attacking:
		attacking = true
		run_id += 1
		attack_loop(run_id)
	elif not away and attacking and not finish_pattern_when_faced:
		attacking = false
		run_id += 1


func clear_near_paddle() -> void:
	if shoki == null or not paddle.is_facing_paddle():
		return
	if shoki.global_position.distance_to(paddle.global_position) > clear_when_shoki_within:
		return
	for b in get_tree().current_scene.get_children():
		if b.get_script() == BULLET and b.global_position.distance_to(paddle.global_position) < clear_radius:
			b.vanish()


func is_facing_away() -> bool:
	if shoki == null:
		return false
	if require_unlock and not paddle.unlocked:
		return false
	return not paddle.is_facing_paddle()


func still_running(id: int) -> bool:
	return id == run_id and is_inside_tree()


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


func stream_wait(seconds: float) -> void:
	await wait(seconds * full_speed / spd())


func level() -> float:
	return clampf(float(current_level) / max(levels_to_full, 1), 0.0, 1.0)


func spd() -> float:
	return lerpf(start_speed, full_speed, clampf(play_time / maxf(minutes_to_full_speed * 60.0, 1.0), 0.0, 1.0))


func density() -> float:
	return minf(lerpf(start_density, 1.0, level()), max_density)


func amount(n: int, minimum := 1) -> int:
	return max(minimum, roundi(n * density()))


func unlocked_attacks() -> Array:
	return patterns + new_attacks.slice(0, ceili(level() * new_attacks.size()))


func walls_on_screen() -> bool:
	for b in get_tree().current_scene.get_children():
		if b.get_script() == BULLET and b.has_meta("wall_from"):
			return true
	return false


func next_pattern() -> String:
	var list := unlocked_attacks()
	if walls_on_screen():
		list.erase("wave_wall")
	attack_count += 1
	if bomb_every > 0 and list.has("split_bombs") and attack_count % bomb_every == 0:
		return "split_bombs"
	list.erase("split_bombs")
	var p: String = list[pattern_index % list.size()]
	pattern_index += 1
	return p


func attack_loop(id: int) -> void:
	await wait(windup)
	while still_running(id) and is_facing_away():
		if walls_on_screen():
			await wait(0.2)
			continue
		match next_pattern():
			"ring": await ring(id)
			"spiral": await spiral(id)
			"aimed_fan": await aimed_fan(id)
			"flower": await flower(id)
			"random_burst": await random_burst(id)
			"stop_and_aim": await stop_and_aim(id)
			"accel_lines": await accel_lines(id)
			"wave_wall": await wave_wall(id)
			"split_bombs": await split_bombs(id)
			"twin_spirals": await twin_spirals(id)
			"sniper": await sniper(id)
			"rotating_cross": await rotating_cross(id)
		if not still_running(id) or not is_facing_away():
			break
		await wait(final_level_pause if level() >= 1.0 else pause_between_patterns)
	if id == run_id:
		attacking = false


func aim_angle() -> float:
	var inward := rad_to_deg(inward_axis().angle())
	var a := rad_to_deg((shoki.global_position - paddle.global_position).angle())
	return inward + clampf(wrapf(a - inward, -180.0, 180.0), -60.0, 60.0)


func muzzle() -> Vector2:
	return paddle.global_position + inward_axis() * spawn_offset


func view_rect() -> Rect2:
	return get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()


func inward_axis() -> Vector2:
	var d: Vector2 = view_rect().get_center() - paddle.global_position
	if absf(d.x) >= absf(d.y):
		return Vector2(1.0 if d.x >= 0.0 else -1.0, 0.0)
	return Vector2(0.0, 1.0 if d.y >= 0.0 else -1.0)


func side_bounds(side: Vector2) -> Vector2:
	if side.y != 0.0 and "tavani" in paddle and "toka" in paddle and paddle.tavani and paddle.toka:
		return Vector2(paddle.tavani.global_position.y, paddle.toka.global_position.y)
	var view := view_rect()
	if side.y != 0.0:
		return Vector2(view.position.y, view.end.y)
	return Vector2(view.position.x, view.end.x)


func shoki_radius() -> float:
	var col := shoki.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if col:
		var circle := col.shape as CircleShape2D
		if circle:
			return circle.radius * absf(col.global_scale.y)
	return 10.0


func shoki_speed() -> float:
	var s = shoki.get("speed")
	return float(s) if s != null else 400.0


func ring(id: int) -> void:
	var count := amount(20, 8)
	for wave in amount(3, 1):
		if not still_running(id): return
		var offset := wave * (180.0 / count)
		for i in count:
			fire(offset + i * 360.0 / count, spd())
		await wait(0.45)


func spiral(id: int) -> void:
	var angle := 0.0
	for i in amount(80, 25):
		if not still_running(id): return
		fire(angle, spd() * 0.9)
		fire(angle + 180.0, spd() * 0.9)
		angle += 13.0
		await stream_wait(0.04)


func aimed_fan(id: int) -> void:
	var count := amount(7, 3)
	var spread := 50.0
	for wave in amount(4, 2):
		if not still_running(id): return
		var aim := aim_angle()
		for i in count:
			var t := float(i) / (count - 1)
			fire(aim - spread / 2.0 + spread * t, spd() * 1.3)
		await wait(0.35)


func flower(id: int) -> void:
	var petals := amount(8, 4)
	for wave in amount(6, 2):
		if not still_running(id): return
		var offset := wave * 7.0
		for i in petals:
			var a := offset + i * 360.0 / petals
			fire(a, spd() * 0.8, 40.0)
			fire(a, spd() * 0.8, -40.0)
		await wait(0.25)


func random_burst(id: int) -> void:
	for i in amount(60, 15):
		if not still_running(id): return
		fire(randf_range(0.0, 360.0), spd() * randf_range(0.6, 1.4))
		await stream_wait(0.03)


func stop_and_aim(id: int) -> void:
	var speed := spd() * 1.2
	for wave in amount(2, 1):
		if not still_running(id): return
		var count := amount(16, 6)
		for i in count:
			fire(i * 360.0 / count + wave * 11.0, speed, 0.0, {
				"stop_after": 200.0 / speed, "stop_hold": 0.4 + i * 0.02,
				"aim_at": shoki, "aim_speed": spd() * 1.4,
			})
		await wait(0.9)


func accel_lines(id: int) -> void:
	var lines := amount(6, 3)
	for wave in amount(4, 2):
		if not still_running(id): return
		var offset := aim_angle() + (15.0 if wave % 2 else -15.0)
		for i in lines:
			var a := offset + (i - lines / 2.0) * 22.0
			for j in 4:
				fire(a, spd() * (0.5 + j * 0.15), 0.0, {"accel": 120.0, "max_speed": spd() * 1.5})
		await wait(0.6)


func wave_wall(id: int) -> void:
	var axis := inward_axis()
	var side := Vector2(0.0, 1.0) if axis.x != 0.0 else Vector2(1.0, 0.0)
	var bounds := side_bounds(side)
	var origin: Vector2 = muzzle() * axis.abs()
	var angle := rad_to_deg(axis.angle())
	var rs := shoki_radius()
	var spacing := bullet_size * 2.0 + rs
	var half_gap := rs + wall_gap_extra / 2.0 + bullet_size
	var low := bounds.x + half_gap + 30.0
	var high := bounds.y - half_gap - 30.0
	var wall_speed := spd()
	var gap := clampf(shoki.global_position.dot(side), low, high)
	for w in mini(amount(wall_count, 1), max_walls):
		if not still_running(id): return
		var y := gap - half_gap
		while y >= bounds.x:
			fire(angle, wall_speed, 0.0, {"global_position": origin + side * y, "wall_from": get_instance_id()})
			y -= spacing
		y = gap + half_gap
		while y <= bounds.y:
			fire(angle, wall_speed, 0.0, {"global_position": origin + side * y, "wall_from": get_instance_id()})
			y += spacing
		var interval := randf_range(wall_interval_min, wall_interval_max)
		var s := shoki_speed()
		var reach := s * wall_speed * interval / (s + wall_speed) * 0.55
		var step := randf_range(0.4, 1.0) * reach * (1.0 if randf() < 0.5 else -1.0)
		if gap + step < low or gap + step > high:
			step = -step
		gap = clampf(gap + step, low, high)
		await wait(interval)


func split_bombs(id: int) -> void:
	var speed := spd() * 0.8
	for i in amount(5, 2):
		if not still_running(id): return
		var a := aim_angle() + randf_range(-35.0, 35.0)
		fire(a, speed, 0.0, {
			"color": bomb_color, "split_after": randf_range(250.0, 400.0) / speed, "warn_time": 0.3,
			"on_split": burst_at.bind(amount(12, 6), spd() * 0.9),
		})
		await wait(0.35)


func burst_at(pos: Vector2, count: int, speed: float) -> void:
	var offset := randf_range(0.0, 360.0)
	for i in count:
		fire(offset + i * 360.0 / count, speed, 0.0, {"global_position": pos})


func twin_spirals(id: int) -> void:
	var a := 0.0
	var arms := amount(3, 1)
	for i in amount(54, 15):
		if not still_running(id): return
		for k in arms:
			fire(a + k * 360.0 / arms, spd() * 0.85)
			fire(-a + k * 360.0 / arms, spd() * 0.85)
		a += 9.0
		await stream_wait(0.06)


func sniper(id: int) -> void:
	var center := rad_to_deg(inward_axis().angle())
	var streams := amount(3, 1)
	for sweep in amount(2, 1):
		var from := -32.0 if sweep == 0 else 32.0
		for i in 16:
			if not still_running(id): return
			var a := center + lerpf(from, -from, i / 15.0)
			for k in streams:
				fire(a + (k - (streams - 1) / 2.0) * 15.0, spd() * 1.5)
			await stream_wait(0.045)
		await wait(0.25)


func rotating_cross(id: int) -> void:
	var a := 0.0
	var turn := 7.0
	var arms := amount(4, 2)
	var steps := amount(64, 20)
	for i in steps:
		if not still_running(id): return
		if i == steps / 2:
			turn = -turn
		for k in arms:
			fire(a + k * 360.0 / arms, spd())
		a += turn
		await stream_wait(0.05)


func fire(angle_deg: float, speed: float, curve := 0.0, extra := {}) -> void:
	var dir := Vector2.RIGHT.rotated(deg_to_rad(angle_deg))
	if not extra.has("global_position") and dir.dot(inward_axis()) < -0.09:
		return
	var b := BULLET.new()
	b.dir = dir
	b.speed = speed
	b.curve = curve
	b.color = bullet_color
	b.radius = bullet_size
	b.global_position = muzzle()
	for key in extra:
		if key == "wall_from":
			b.set_meta("wall_from", extra[key])
		else:
			b.set(key, extra[key])
	b.color = b.color.lerp(max_level_color, level())
	b.hit_player.connect(_on_bullet_hit)
	get_tree().current_scene.add_child(b)
	play_shoot_sound()


func play_shoot_sound() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_shot_sound < shoot_sound_gap:
		return
	last_shot_sound = now
	if shoot_sound_node == null:
		shoot_sound_node = AudioStreamPlayer2D.new()
		shoot_sound_node.stream = shoot_sound
		shoot_sound_node.volume_db = shoot_volume_db
		shoot_sound_node.max_polyphony = 4
		add_child(shoot_sound_node)
	shoot_sound_node.global_position = muzzle()
	shoot_sound_node.play()


func _on_bullet_hit() -> void:
	player_hit.emit()
	if kill_on_hit:
		GlobalScript.dead = true
