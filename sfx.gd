extends RefCounted


static func play(tree: SceneTree, stream: AudioStream, volume_db := 0.0, through_pause := false) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.autoplay = true
	if through_pause:
		player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.finished.connect(player.queue_free)
	tree.current_scene.add_child.call_deferred(player)
