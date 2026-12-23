extends Control
## A controlled rendering comparison, intentionally isolated from gameplay.
const VILLAGE = preload("res://scenes/village_lab.tscn")
const GUARD = preload("res://assets/realistic/guard.glb")
const Motion = preload("res://scripts/guard_locomotion.gd")
const RESOLUTION := Vector2i(1280,800)
var live: SubViewport
var actor_layer: SubViewport
var live_image: TextureRect
var baked_image: TextureRect
var actor_image: TextureRect
var village: Node3D
var live_actor: Node3D
var hybrid_actor: Node3D
var label: Label
var ready_for_input := false
var hybrid := false
var position_on_map := Vector3.ZERO
var motions: Array[Node] = []

func _ready() -> void:
	live = make_viewport(false)
	village = VILLAGE.instantiate()
	live.add_child(village)
	if not village.available:
		push_error("Comparison needs installed village assets and Terrain3D.")
		return
	live_image = make_image(live.get_texture())
	# Take a single static environment render, before adding any character.
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var snapshot := live.get_texture().get_image()
	if snapshot.is_empty():
		push_error("Cannot bake without a graphics renderer.")
		return
	baked_image = make_image(ImageTexture.create_from_image(snapshot))
	live_actor = make_actor(village)
	actor_layer = make_viewport(true)
	var camera := Camera3D.new()
	actor_layer.add_child(camera)
	camera.transform = village.camera.global_transform
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = village.camera.size
	camera.current = true
	# Match lighting but omit the static environment in the dynamic layer.
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b8c2bd")
	env.ambient_light_energy = 0.85
	env_node.environment = env
	actor_layer.add_child(env_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.light_color = Color("#f8dfbd")
	sun.light_energy = 1.25
	actor_layer.add_child(sun)
	hybrid_actor = make_actor(actor_layer)
	actor_image = make_image(actor_layer.get_texture())
	label = Label.new()
	label.position = Vector2(20,16)
	label.add_theme_font_size_override("font_size",18)
	label.add_theme_color_override("font_shadow_color",Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x",1)
	label.add_theme_constant_override("shadow_offset_y",2)
	add_child(label)
	set_mode(false)
	ready_for_input = true

func make_viewport(transparent: bool) -> SubViewport:
	var vp := SubViewport.new()
	vp.size = RESOLUTION
	vp.own_world_3d = true
	vp.transparent_bg = transparent
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = Viewport.MSAA_2X
	add_child(vp)
	return vp

func make_image(tex: Texture2D) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return rect

func make_actor(parent: Node) -> Node3D:
	var holder := Node3D.new()
	parent.add_child(holder)
	var actor := GUARD.instantiate() as Node3D
	holder.add_child(actor)
	var motion := Motion.new()
	holder.add_child(motion)
	if motion.setup(actor):
		motions.append(motion)
	# Contact shadow also works on the transparent hybrid layer.
	var shadow := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(1.7,1.7)
	shadow.mesh = mesh
	shadow.position.y = -0.04
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never; void fragment(){ ALBEDO=vec3(0.025); ALPHA=0.52*(1.0-smoothstep(0.05,0.5,length(UV-vec2(0.5)))); }"
	var material := ShaderMaterial.new()
	material.shader = shader
	shadow.material_override = material
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(shadow)
	return holder

func set_mode(use_hybrid: bool) -> void:
	hybrid = use_hybrid
	live_image.visible = not hybrid
	baked_image.visible = hybrid
	actor_image.visible = hybrid
	live.render_target_update_mode = SubViewport.UPDATE_DISABLED if hybrid else SubViewport.UPDATE_ALWAYS
	actor_layer.render_target_update_mode = SubViewport.UPDATE_ALWAYS if hybrid else SubViewport.UPDATE_DISABLED
	label.text = ("%s   |   TAB: porównaj   WASD: ruch   SHIFT: bieg" % ("2.5D — tło statyczne" if hybrid else "3D — scena na żywo"))

func _unhandled_key_input(event: InputEvent) -> void:
	if ready_for_input and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_TAB:
		set_mode(not hybrid)

func move_actor(offset: Vector3) -> void:
	position_on_map += offset
	position_on_map.x = clampf(position_on_map.x,-5.0,5.0)
	position_on_map.z = clampf(position_on_map.z,-5.0,5.0)
	for a in [live_actor,hybrid_actor]:
		a.position = position_on_map
		if offset.length_squared()>0.0001:
			a.rotation.y = atan2(offset.x,offset.z)

func _process(delta: float) -> void:
	if not ready_for_input:
		return
	var direction := Vector3(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),0.0,float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	var speed := 4.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 2.4
	for motion in motions:
		motion.set_moving(speed if direction != Vector3.ZERO else 0.0)
	if direction != Vector3.ZERO:
		move_actor(direction.normalized()*speed*delta)
