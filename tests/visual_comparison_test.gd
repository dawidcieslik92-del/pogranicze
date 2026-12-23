extends SceneTree
func _initialize() -> void:
	call_deferred("run")

func capture(name: String) -> bool:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	return not image.is_empty() and image.save_png("res://visual-output/" + name + ".png") == OK

func run() -> void:
	root.size = Vector2i(1280,800)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://visual-output"))
	FileAccess.open("res://visual-output/.gdignore",FileAccess.WRITE).close()
	var lab = load("res://scenes/visual_comparison.tscn").instantiate()
	root.add_child(lab)
	for i in 200:
		if lab.ready_for_input: break
		await process_frame
	if not lab.ready_for_input:
		print("FAIL initialization")
		quit(1)
		return
	var checks := 0
	if await capture("comparison-3d"): checks += 1
	var baked: PackedByteArray = lab.baked_image.texture.get_image().get_data()
	lab.set_mode(true)
	if await capture("comparison-25d"): checks += 1
	if lab.live.render_target_update_mode == SubViewport.UPDATE_DISABLED: checks += 1
	# Verify the independent layer really contains a small, visible actor,
	# not an opaque fullscreen image or an empty texture.
	var actor_pixels: Image = lab.actor_layer.get_texture().get_image()
	var box := actor_pixels.get_used_rect()
	print("Actor visible rectangle: ", box)
	if box.size.x > 5 and box.size.x < 100 and box.size.y > 10 and box.size.y < 100: checks += 1
	if actor_pixels.get_pixel(0,0).a < 0.01: checks += 1
	lab.move_actor(Vector3(2,0,1))
	await RenderingServer.frame_post_draw
	if lab.live_actor.position.is_equal_approx(lab.hybrid_actor.position): checks += 1
	if lab.baked_image.texture.get_image().get_data() == baked: checks += 1
	if await capture("comparison-25d-moved"): checks += 1
	lab.set_mode(false)
	if lab.actor_layer.render_target_update_mode == SubViewport.UPDATE_DISABLED: checks += 1
	print("Comparison checks: ",checks,"/9")
	quit(0 if checks==9 else 1)
