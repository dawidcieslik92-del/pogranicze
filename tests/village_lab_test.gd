extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var lab = load("res://scenes/village_lab.tscn").instantiate()
	root.add_child(lab)
	await process_frame
	if not lab.available:
		quit(2)
		return
	var failures := 0
	var boxes: Array[AABB] = []
	for building in lab.buildings:
		var b: AABB = lab.bounds(building)
		print(building.name, " ", b)
		if b.size.y < 3.0 or b.size.y > 16.0 or absf(b.position.y+0.1) > 0.05:
			failures += 1
		for other in boxes:
			if b.intersects(other): failures += 1
		boxes.append(b)
	if lab.buildings.size()!=4 or lab.trees.size()!=10: failures+=1
	if lab.camera.projection!=Camera3D.PROJECTION_ORTHOGONAL: failures+=1
	for tree in lab.trees:
		var b: AABB = lab.bounds(tree)
		if b.size.y<10.0 or b.size.y>30.0: failures+=1
	print("Village lab failures: ",failures)
	quit(0 if failures==0 else 1)
