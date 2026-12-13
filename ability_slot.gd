@tool
extends Control

@export_enum("slowmo", "shield", "dash", "sword") var ability := "slowmo"
@export var icon: Texture2D:
	set(value):
		icon = value
		if is_node_ready():
			_update_looks()
@export var key := "E":
	set(value):
		key = value
		if is_node_ready():
			_update_looks()

var was_ready := true


func _ready() -> void:
	_update_looks()


func _update_looks() -> void:
	$KeyBadge/Key.text = key
	if icon == null:
		return
	var cropped := AtlasTexture.new()
	cropped.atlas = icon
	cropped.region = icon.get_image().get_used_rect()
	$Icon.texture = cropped


func _show_key(text: String) -> void:
	if $KeyBadge/Key.text == text:
		return
	$KeyBadge/Key.text = text
	$KeyBadge.offset_left = 0.0
	$KeyBadge.offset_right = 0.0


func update(powers: Node, has_sword_equipped: bool) -> void:
	var is_ready: bool = powers.get("has_" + ability)
	var timer: Timer = powers.get_node(ability + ("_duration" if ability == "sword" else "_cooldown"))
	var cooling := not is_ready and not timer.is_stopped()
	var owned := is_ready or cooling or (ability == "sword" and has_sword_equipped)

	_show_key(GlobalScript.pad_label(ability) if GlobalScript.using_pad else key)
	visible = owned
	$Sweep.visible = cooling
	$Time.visible = cooling
	if cooling:
		$Sweep.value = timer.time_left / timer.wait_time
		$Time.text = str(ceili(timer.time_left)) if timer.time_left >= 1.0 else "%.1f" % timer.time_left

	var border := Color(0.85, 0.85, 0.9) if is_ready else Color(0.35, 0.35, 0.4)
	$Border.self_modulate = border
	$KeyBadge.self_modulate = border

	if is_ready and not was_ready:
		$Flash.color.a = 0.5
		create_tween().tween_property($Flash, "color:a", 0.0, 0.3)
	was_ready = is_ready
