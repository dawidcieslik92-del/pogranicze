extends SceneTree
const Landscape = preload("res://scripts/terrain3d_landscape.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if not ClassDB.class_exists("Terrain3D"):
		printerr("Terrain3D missing: run tools/install_terrain3d.py and Godot editor import")
		quit(2)
		return
	var stage := Node3D.new()
	root.add_child(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.position = Vector3(15, 33, 25)
	camera.look_at(Vector3.ZERO)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 46.0
	camera.current = true
	var terrain := Landscape.build(stage,camera)
	await process_frame
	var expected := 0
	var passed := 0
	for point in [Vector3.ZERO, Vector3(-15,0,-16), Vector3(32,0,32), Vector3(88,0,0), Vector3(-88,0,-60)]:
		expected += 1
		var value: float = terrain.data.get_height(point)
		var target: float = Landscape.height_at(point.x,point.z)
		if absf(value-target) < 0.02: passed += 1
		print("height ",point," actual=",value," expected=",target)
	expected += 1
	if terrain.assets.get_texture_asset(0) != null and terrain.assets.get_texture_asset(1) != null: passed += 1
	print("Terrain3D probe: ",passed,"/",expected)
	quit(0 if passed == expected else 1)
