extends SceneTree

func _initialize() -> void:
	call_deferred("_capture")

func _capture() -> void:
	var scene = load("res://scenes/world.tscn").instantiate()
	root.add_child(scene)
	root.size = Vector2i(1280, 800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://visual-output"))
	var views = {"strażnica": Vector3(-9,0,0), "las": Vector3(9,0,6), "szczelina": Vector3(15,0,-10)}
	for name in views:
		scene.player.position = views[name]
		scene.target = views[name]
		scene.camera.size = 23.0
		scene.update_camera()
		await create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		var img = root.get_texture().get_image()
		if img == null or img.is_empty():
			push_error("No rendered image")
			quit(1)
			return
		var err = img.save_png("res://visual-output/" + name + ".png")
		if err != OK:
			quit(1)
			return
	quit(0)
