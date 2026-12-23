extends RefCounted
## Landscape prototype. Optional dependency: Terrain3D 1.1.0-stable.
## A flat 66 m game footprint remains compatible with existing flat-floor logic;
## the surrounding hills are visual only until movement uses terrain height.
const REGION_SIZE := 256
const GRASS := "res://assets/textures/dark_grass.jpg"
const DIRT := "res://assets/textures/dark_path.jpg"

static func height_at(x: float, z: float) -> float:
	var distance := Vector2(maxf(absf(x)-33.0, 0.0), maxf(absf(z)-33.0, 0.0)).length()
	var rise := smoothstep(0.0, 55.0, distance)
	return -0.10 + rise * (5.0 + 1.5 * sin(x * 0.09) * cos(z * 0.06))

static func make_map() -> Image:
	var image := Image.create_empty(REGION_SIZE, REGION_SIZE, false, Image.FORMAT_RF)
	for z in REGION_SIZE:
		for x in REGION_SIZE:
			image.set_pixel(x, z, Color(height_at(x-128, z-128), 0.0, 0.0, 1.0))
	return image

static func texture_asset(title: String, path: String, uv: float) -> Resource:
	var asset: Resource = ClassDB.instantiate("Terrain3DTextureAsset")
	asset.name = title
	var albedo: Image = (load(path) as Texture2D).get_image()
	var normal: Image = (load(path.get_basename()+"_normal.jpg") as Texture2D).get_image()
	for img in [albedo, normal]:
		if img.is_compressed(): img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(512, 512)
	for y in 512:
		for x in 512:
			var pixel := albedo.get_pixel(x,y)
			pixel.a = pixel.v
			albedo.set_pixel(x,y,pixel)
			pixel = normal.get_pixel(x,y)
			pixel.a = 0.85
			normal.set_pixel(x,y,pixel)
	albedo.generate_mipmaps()
	normal.generate_mipmaps()
	asset.albedo_texture = ImageTexture.create_from_image(albedo)
	asset.normal_texture = ImageTexture.create_from_image(normal)
	asset.uv_scale = uv
	return asset

static func build(parent: Node3D, camera: Camera3D) -> Node3D:
	if not ClassDB.class_exists("Terrain3D"):
		return null
	var terrain: Node3D = ClassDB.instantiate("Terrain3D")
	terrain.name = "FrontierTerrain"
	terrain.region_size = REGION_SIZE
	terrain.free_editor_textures = false
	parent.add_child(terrain)
	terrain.set_camera(camera)
	terrain.material.auto_shader_enabled = true
	terrain.material.set_shader_param("auto_slope", 10.0)
	terrain.assets.set_texture_asset(0, texture_asset("Grass", GRASS, 0.22))
	terrain.assets.set_texture_asset(1, texture_asset("Dirt", DIRT, 0.20))
	terrain.data.import_images([make_map(), null, null], Vector3(-128,0,-128), 0.0, 1.0)
	return terrain
