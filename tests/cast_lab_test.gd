extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var lab = preload("res://scenes/cast_lab.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	if lab.players.size() != 4:
		quit(1)
		return
	var errors := 0
	for id in lab.actors:
		var model: Node3D = lab.actors[id]
		var box: AABB = lab.bounds(model)
		if absf(box.size.y - lab.CAST[id][0]) > 0.001 or absf(box.position.y - lab.CAST[id][1]) > 0.001:
			errors += 1
		var player: AnimationPlayer = lab.players[id]
		var rigs := model.find_children("*","Skeleton3D")
		if rigs.is_empty():
			quit(1)
			return
		var skeleton: Skeleton3D = rigs[0]
		var triangles := 0
		for part in model.find_children("*","MeshInstance3D"):
			if id == "Knight":
				for surface in part.mesh.get_surface_count():
					var mat = part.get_active_material(surface)
					if mat is BaseMaterial3D and mat.albedo_color.a == 0:
						push_error("Invisible knight material")
						errors += 1
			triangles += part.mesh.get_faces().size() / 3
		print(id, " bounds=", box, " tris=", triangles, " bones=",skeleton.get_bone_count())
		for clip in lab.clips[id]:
			if not player.has_animation(clip) or player.get_animation(clip).length <= 0:
				errors += 1
				continue
			player.stop()
			player.play(clip, 0)
			player.advance(0)
			var start := []
			for i in skeleton.get_bone_count():
				start.append(skeleton.get_bone_pose(i))
			player.advance(player.current_animation_length * 0.37)
			var moved := 0
			for i in skeleton.get_bone_count():
				var pose := skeleton.get_bone_pose(i)
				if not pose.is_finite():
					errors += 1
				if not pose.is_equal_approx(start[i]):
					moved += 1
			print(clip, " moved=", moved)
			if moved == 0:
				errors += 1
	print("errors=", errors)
	quit(int(errors > 0))
