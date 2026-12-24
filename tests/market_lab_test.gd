extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var lab = preload("res://scenes/market_lab.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	if not lab.available or lab.actors.size() != 4 or lab.pieces.size() < 150:
		quit(1)
		return
	var roofs: Array[AABB] = []
	for child in lab.get_children():
		if child.scene_file_path.ends_with("/Roof_RoundTiles_6x6.gltf"):
			var roof: AABB = lab.bounds(child)
			for other in roofs:
				if roof.intersects(other):
					push_error("Intersecting roofs")
					quit(1)
					return
			roofs.append(roof)
	if roofs.size() != 3:
		quit(1)
		return
	print("Three separate roofs")
	var names := {}
	for item in lab.pieces:
		names[item[0]] = true
	print("market: ",lab.pieces.size()," parts, ",names.size()," modules")
	for id in lab.actors:
		var box: AABB = lab.bounds(lab.actors[id])
		if not lab.camera.is_position_in_frustum(box.get_center()):
			quit(1)
			return
	if "--layout" in OS.get_cmdline_user_args():
		var f := FileAccess.open("user://market.json", FileAccess.WRITE)
		var c: Vector3 = lab.CENTER
		var p: Vector3 = lab.camera.position
		f.store_string(JSON.stringify({"pieces":lab.pieces,"stands":lab.STANDS,"target":[c.x,c.y,c.z],"camera":[p.x,p.y,p.z],"view":lab.VIEW}))
		print(f.get_path_absolute())
	quit(int(names.size()!=15))
