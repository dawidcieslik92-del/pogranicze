extends Node3D
## Separate asset-based settlement scene. Existing gameplay remains untouched.
const Landscape = preload("res://scripts/terrain3d_landscape.gd")
const ASSETS := "res://assets/village/"
var terrain: Node3D
var buildings: Array[Node3D] = []
var trees: Array[Node3D] = []
var camera: Camera3D
var available := false

func _ready() -> void:
	camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(31, 45, 37)
	camera.look_at(Vector3(0,0,-2))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 46.0
	camera.current = true
	for file in ["timber-frame-house", "medieval-tavern", "blacksmith-forge", "scots-pine"]:
		if not (load(ASSETS+file+".glb") is PackedScene):
			printerr("Village asset missing: ", file, ". Run tools/install_village_assets.py")
			return
	terrain = Landscape.build(self,camera)
	if terrain == null:
		printerr("Terrain3D missing: run tools/install_terrain3d.py")
		return
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#353c3b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#a9b5b3")
	env.ambient_light_energy = 0.65
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.light_color = Color("#f8dfbd")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	# Setbacks leave a broad public square and pedestrian space between buildings.
	buildings.append(place("medieval-tavern", Vector3(-13,0,-13), 0.0))
	buildings.append(place("blacksmith-forge", Vector3(12,0,-13), 0.0))
	buildings.append(place("timber-frame-house", Vector3(-14,0,10), -PI/2))
	buildings.append(place("timber-frame-house", Vector3(15,0,11), PI/2))
	for p in [Vector3(-29,0,-26), Vector3(-21,0,-29), Vector3(-9,0,-29), Vector3(4,0,-29), Vector3(23,0,-27), Vector3(29,0,-18), Vector3(30,0,5), Vector3(29,0,23), Vector3(-28,0,20), Vector3(-30,0,2)]:
		trees.append(place("scots-pine",p,0.0))
	available = true

func bounds(node: Node3D, parent_xf := Transform3D.IDENTITY) -> AABB:
	var current := parent_xf * node.transform
	var result := AABB()
	var valid := false
	if node is MeshInstance3D and node.mesh:
		result = current * node.mesh.get_aabb()
		valid = true
	for child in node.get_children():
		if child is Node3D:
			var child_bounds := bounds(child,current)
			if child_bounds.has_volume():
				result = result.merge(child_bounds) if valid else child_bounds
				valid = true
	return result

func place(file: String, p: Vector3, yaw: float) -> Node3D:
	var model: Node3D = (load(ASSETS+file+".glb") as PackedScene).instantiate()
	var holder := Node3D.new()
	holder.name = file
	add_child(holder,true)
	holder.add_child(model)
	var box := bounds(model)
	model.position -= Vector3(box.get_center().x,box.position.y,box.get_center().z)
	holder.rotation.y = yaw
	holder.position = Vector3(p.x,Landscape.height_at(p.x,p.z),p.z)
	return holder
