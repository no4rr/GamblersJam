extends Node2D

const BULLET := preload("res://pattern_bullet.gd")
const RUN := preload("res://run_state.gd")
const SHOOT_SOUND := preload("res://Souns/laserShoot.wav")

const MIDDLE := Vector2(576, 350)
const BOSS_LEFT := 130.0
const BOSS_RIGHT := 1022.0

@export var first_pause := 1.0
@export var pause_between_attacks := 0.0
@export var attack_speed := 0.6
@export var ball_color := Color(0.706, 0.706, 0.431)
@export var max_level_color := Color(1, 0.1, 0.1)
@export var small_ball := 8.0
@export var big_ball := 14.0
@export var crowd_y := 220.0
@export var crowd_time := 0.9
@export var counter_warning := 0.8
@export var shoot_volume_db := -10.0
@export var shoot_sound_gap := 0.08

@onready var boss: StaticBody2D = $"../PONG1"
@onready var shoki: CharacterBody2D = $"../Shoki"
@onready var die: Node2D = $"../Shoki/die"

var over := false
var rounds := RUN.boss_rounds
var color_level := 0
var crowding := 0.0
var countering := false
var last_shot_sound := -1.0
var shoot_sound: AudioStreamPlayer


func _ready() -> void:
	shoot_sound = AudioStreamPlayer.new()
	shoot_sound.stream = SHOOT_SOUND
	shoot_sound.volume_db = shoot_volume_db
	shoot_sound.max_polyphony = 4
	add_child(shoot_sound)

	boss.death.connect(_on_boss_death)
	die.died.connect(_on_player_died)
	attack_loop()


func _unhandled_input(event: InputEvent) -> void:
	var restart: bool = (event is InputEventKey and event.physical_keycode == KEY_R) \
		or (event is InputEventJoypadButton and event.button_index == JOY_BUTTON_BACK)
	if OS.is_debug_build() and restart and event.is_pressed() and not event.is_echo():
		RUN.boss_health = -1
		RUN.boss_attack = 0
		RUN.boss_rounds = 0
		if RUN.dead_paddle != "":
			RUN.fighting = RUN.dead_paddle
			RUN.dead_paddle = ""
		get_tree().reload_current_scene()


func _physics_process(delta: float) -> void:
	if over or countering:
		return
	var close := shoki.global_position.y < crowd_y
	crowding = maxf(crowding + (delta if close else -delta), 0.0)
	if crowding >= crowd_time:
		counter()


func counter() -> void:
	const COUNT := 13
	countering = true
	var paint: Control = boss.get_node("NinePatchRect")
	var home := paint.position
	var balls: Array[Area2D] = []
	for i in COUNT:
		var along := lerpf(-1.0, 1.0, i / (COUNT - 1.0))
		var ball := make_ball(counter_spot(i, COUNT), small_ball, 6.0 / attack_speed + counter_warning)
		ball.dir = Vector2.DOWN.rotated(-along * deg_to_rad(85.0))
		ball.speed = 0.0
		ball.color = level_color(3)
		ball.monitoring = false
		ball.scale = Vector2.ONE * 0.1
		add_child(ball)
		balls.append(ball)

	var charging := create_tween()
	charging.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	charging.tween_method(func(charge: float) -> void:
		var strength := charge * 4.0
		paint.position = home + Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
		for i in COUNT:
			if is_instance_valid(balls[i]) and not balls[i].fading:
				balls[i].position = counter_spot(i, COUNT)
				balls[i].scale = Vector2.ONE * charge,
		0.1, 1.0, counter_warning)
	var fighting := await wait(counter_warning)
	charging.kill()
	paint.position = home
	for ball in balls:
		if not is_instance_valid(ball):
			continue
		if not fighting:
			ball.vanish()
			continue
		ball.scale = Vector2.ONE
		ball.monitoring = true
		ball.speed = 60.0
		ball.accel = 200.0
		ball.max_speed = 300.0 * attack_speed
	if not fighting: return
	play_shoot_sound()
	crowding = 0.0
	countering = false


func counter_spot(i: int, count: int) -> Vector2:
	return boss.global_position + Vector2(lerpf(-117.0, 117.0, i / (count - 1.0)), 18.0)


func attack_loop() -> void:
	while shoki.velocity == Vector2.ZERO:
		if not await wait(0.05): return
	if not await wait(first_pause): return
	var attacks: Array[Callable] = [helix, clouds, spiral, rings]
	while true:
		await attacks[RUN.boss_attack].call()
		if over: return
		RUN.boss_attack += 1
		if RUN.boss_attack >= attacks.size():
			RUN.boss_attack = 0
			rounds += 1
			RUN.boss_rounds = rounds
		if pause_between_attacks > 0.0:
			boss.release()
			if not await wait(pause_between_attacks): return


func wait(seconds: float) -> bool:
	var tween := create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(seconds)
	await tween.finished
	return not over


func send_boss(x: float, speed: float) -> bool:
	move_boss(x, speed)
	return await beat(absf(x - boss.global_position.x) / speed)


func move_boss(x: float, speed: float) -> void:
	boss.send_to(x, speed * attack_speed)


func beat(seconds: float) -> bool:
	return await wait(seconds / attack_speed)


func anger() -> float:
	return 1.0 - clampf(float(boss.health) / boss.max_health, 0.0, 1.0)


func muzzle() -> Vector2:
	return boss.global_position + Vector2(0, 30)


func helix() -> void:
	color_level = 0
	var columns := [[192.0, 576.0, 960.0], [0.0, 384.0, 768.0, 1152.0]]
	for wave in 4:
		if not await send_boss(MIDDLE.x + (-190.0 if wave % 2 == 0 else 190.0), 900.0): return
		for i in 14:
			for column: float in columns[wave % 2]:
				for strand: float in [-85.0, 85.0]:
					course_ball(column, strand, 0.65, 260.0, 1.0)
			if not await beat(0.07): return
		if not await beat(0.5): return


func clouds() -> void:
	color_level = 1
	var side := -1.0 if shoki.global_position.x > MIDDLE.x else 1.0
	var repeated := false
	for cloud in 5:
		if not await send_boss(MIDDLE.x + side * 290.0, 900.0): return
		for row in 4:
			for i in 11:
				var x := MIDDLE.x + side * (60.0 + i * 50.0 + randf_range(-8.0, 8.0))
				course_ball(x, 0.0, 0.0, 330.0 + randf_range(-10.0, 10.0), 0.5)
			if not await beat(0.12): return
		for i in 5:
			course_ball(MIDDLE.x, 30.0, 1.0, 330.0, 0.5)
			if not await beat(0.1): return
		if not repeated and randf() < 0.3:
			repeated = true
		else:
			repeated = false
			side = -side


func spiral() -> void:
	color_level = 2
	move_boss(MIDDLE.x, 600.0)
	var speed := lerpf(200.0, 290.0, anger())
	var turn := 0.5 if randf() < 0.5 else -0.5
	var gap := MIDDLE.angle_to_point(shoki.global_position) + randf_range(-0.8, 0.8) - turn * 400.0 / speed
	for circle in 6:
		for i in 28:
			circle_ball(gap + deg_to_rad(45.0 + i * 10.0), turn, speed)
		play_shoot_sound()
		gap += deg_to_rad(randf_range(40.0, 80.0)) * (1.0 if randf() < 0.5 else -1.0)
		turn = -turn
		if not await beat(260.0 / speed): return


func rings() -> void:
	color_level = 4
	const COUNT := 7
	const STEP := 0.65
	var to_right := shoki.global_position.x > MIDDLE.x
	var start := BOSS_LEFT if to_right else BOSS_RIGHT
	var end := BOSS_RIGHT if to_right else BOSS_LEFT
	if not await send_boss(start, 900.0): return
	move_boss(end, absf(end - start) / ((COUNT - 1) * STEP))
	var balls := mini(16 + rounds * 4, 28)
	for ring in COUNT:
		for i in balls:
			var dir := Vector2.RIGHT.rotated((i + 0.5 * (ring % 2)) * TAU / balls)
			if dir.y < -0.05:
				continue
			var ball := make_ball(muzzle(), big_ball, 6.0 / attack_speed)
			ball.dir = dir
			ball.speed = 240.0 * attack_speed
			add_child(ball)
		play_shoot_sound()
		if not await beat(STEP): return


func course_ball(column: float, sway: float, sways_per_second: float, speed: float, spread: float) -> void:
	var from := muzzle()
	var ball := make_ball(from, small_ball, (700.0 / speed + 0.4) / attack_speed)
	ball.path = func(seconds: float) -> Vector2:
		var age := seconds * attack_speed
		var out := smoothstep(0.0, spread, age)
		var x := lerpf(from.x, column, out) + sin(age * sways_per_second * TAU) * sway * out
		return Vector2(x, from.y + speed * age)
	add_child(ball)
	play_shoot_sound()


func circle_ball(angle: float, turn: float, speed: float) -> void:
	const FROM := 700.0
	var ball := make_ball(MIDDLE + Vector2.from_angle(angle) * FROM, small_ball, FROM / speed / attack_speed)
	ball.path = func(seconds: float) -> Vector2:
		var age := seconds * attack_speed
		return MIDDLE + Vector2.from_angle(angle + turn * age) * maxf(FROM - speed * age, 0.0)
	add_child(ball)


func make_ball(pos: Vector2, radius: float, life: float) -> Area2D:
	var ball := BULLET.new()
	ball.position = pos
	ball.radius = radius
	ball.life = life
	ball.color = level_color(color_level)
	return ball


func level_color(level: int) -> Color:
	return ball_color.lerp(max_level_color, level / 4.0)


func play_shoot_sound() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_shot_sound < shoot_sound_gap:
		return
	last_shot_sound = now
	shoot_sound.play()


func _on_boss_death() -> void:
	over = true
	die.enabled = false
	for child in get_children():
		if child is Area2D:
			child.vanish()


func _on_player_died() -> void:
	over = true
	boss.release()
	shoki.get_node("powers").set_process(false)
	RUN.boss_lost(boss.health)
