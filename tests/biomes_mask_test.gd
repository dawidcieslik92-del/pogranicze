extends SceneTree
# Regression test of the imported generator, not an art preview.
const Generator = preload("res://addons/gnd_biomes/Biomes.gd")
const Entry = preload("res://addons/gnd_biomes/BiomeScatterEntry.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	print(("PASS " if ok else "FAIL ") + message)
	if not ok:
		failures += 1

func count_instances(scatter: Node3D) -> int:
	var total := 0
	for n in scatter.find_children("*", "MultiMeshInstance3D", true, false):
		if n.multimesh:
			total += n.multimesh.instance_count
	return total

func run() -> void:
	var scatter := Generator.new()
	scatter.seed = 7
	scatter.area_size = Vector2(32,32)
	scatter.average_spacing = 2.0
	scatter.max_instances = 500
	scatter.generate_chunk_colliders = false
	scatter.density_lod_enabled = false
	var entry := Entry.new()
	entry.mesh = SphereMesh.new()
	scatter.entries.append(entry)
	root.add_child(scatter)
	await physics_frame
	await physics_frame
	scatter.regenerate()
	var baseline := count_instances(scatter)
	check(baseline > 0, "generation produces instances")
	scatter.regenerate()
	check(count_instances(scatter) == baseline, "same seed and parameters reproduce the instance count")
	var mask := Image.create_empty(64,64,false,Image.FORMAT_RGBA8)
	mask.fill(Color.WHITE)
	# A 6m wide road through a 32m test field.
	mask.fill_rect(Rect2i(26,0,12,64),Color.BLACK)
	scatter.mask_texture = ImageTexture.create_from_image(mask)
	scatter.mask_enabled = true
	scatter.regenerate()
	var masked := count_instances(scatter)
	check(scatter.sample_mask_value_at_world_position(Vector3.ZERO) == 0.0, "road excluded by mask")
	check(scatter.sample_mask_value_at_world_position(Vector3(10,0,0)) == 1.0, "forest allowed by mask")
	check(masked > 0 and masked < baseline, "mask reduces instance count without removing whole forest")
	scatter.regenerate()
	check(count_instances(scatter) == masked, "masked count reproducible")
	mask.fill(Color.BLACK)
	scatter.mask_texture = ImageTexture.create_from_image(mask)
	scatter.regenerate()
	check(count_instances(scatter) == 0, "fully protected region remains empty")
	print("BASELINE=",baseline," MASKED=",masked," FAILURES=",failures)
	quit(failures)
