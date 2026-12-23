extends Node3D
const State = preload("res://scripts/progression.gd")
const SAVE_PATH = "user://pogranicze_pre_alpha.json"
var state = State.new()
var explored: Dictionary = {}
var waypoint := Vector3.INF
var world_map: PanelContainer
var map_readout: Label
var enemy_bar: ProgressBar
var enemy_title: Label
var enemy_panel: Control
var combo_step:=0
var combo_window:=0.0
var pending_attack: Dictionary = {}
var dodge_left := 0.0
var dodge_cd := 0.0
var dodge_dir := Vector3.ZERO
var gather_node: Node3D
var gather_left := 0.0
var gather_origin := Vector3.ZERO
var gather_bar: ProgressBar
var gather_label: Label
var stamina := 100.0
var stamina_bar: ProgressBar
var target_ring: MeshInstance3D
var tool_attachment: Node3D
var weapon_attachment: Node3D
var resource_mastery := {"Drewno":0,"Ruda":0}
var gear_style := 0
var active_armor := -1

var rng = RandomNumberGenerator.new()
var player: Node3D
var camera: Camera3D
var target: Vector3
var focus_enemy: Node3D
var enemies: Array[Node3D] = []
var resources: Array[Node3D] = []
var blocks: Array[Vector3] = []
var materials: Dictionary = {}
var character_livery: Dictionary = {}
var grade_layer: CanvasLayer
var grade_material: ShaderMaterial
var grade_on: bool = false
var model_cache: Dictionary = {}
var model_bounds: Dictionary = {}
var player_anim_lock: float = 0.0
var scene_models: int = 0
var skill_status: Label
var hp_text: Label
var map_dot: Control
var map_boss_dot: Control
var attack_button: Button
var skill_button: Button
var inventory_grid: GridContainer
var item_labels: Dictionary = {}
var minimap_canvas: Control
var hp_bar: ProgressBar
var mana_bar: ProgressBar
var xp_bar: ProgressBar
var stats: Label
var quest: Label
var log_label: Label
var hint: Label
var inv_label: Label
var panel: PanelContainer
var minimap: Control
var cooldown: float = 0.0
var skill_cd: float = 0.0
var regen: float = 0.0
var notice_time: float = 0.0
var elapsed: float = 0.0
var merchant_pos := Vector3(-6,0,-5)
var smith_pos := Vector3(-12,0,-4)
var portal_pos := Vector3(15,0,-14)
var spawn_pos := Vector3(-7,0,1)
var boss_defeated := false
var log_lines: Array[String] = []

func _ready() -> void:
	rng.seed = 7026
	build_environment()
	build_world()
	player = make_humanoid("Wędrowiec", Color("#426b82"), Color("#c7b38c"), false)
	player.position = spawn_pos
	target = player.position
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 16.0
	camera.near = 0.1
	camera.far = 150
	add_child(camera)
	camera.current = true
	update_camera()
	build_grade()
	build_ui()
	load_game()
	reveal_map()
	message("Witaj na Pograniczu. Pokonaj przeklętych, zbierz materiały i odwiedź kowala.")
	update_ui()

func mat(color: Color, tex: String = "") -> StandardMaterial3D:
	var key = str(color) + tex
	if materials.has(key):
		return materials[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.94
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if tex != "" and ResourceLoader.exists(tex):
		m.albedo_texture = load(tex)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3(0.38,0.38,0.38)
		var nt = tex.get_basename()+"_normal.jpg"
		if ResourceLoader.exists(nt):
			m.normal_enabled = true
			m.normal_texture = load(nt)
			m.normal_scale = 0.32
	materials[key] = m
	return m

func geo(parent: Node3D, mesh: Mesh, p: Vector3, m: Material, rotation_y: float = 0.0) -> MeshInstance3D:
	var node = MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = m
	node.position = p
	node.rotation.y = rotation_y
	parent.add_child(node)
	return node

func box(parent: Node3D, p: Vector3, size: Vector3, color: Color, texture: String = "", angle: float = 0.0) -> MeshInstance3D:
	var mesh = BoxMesh.new()
	mesh.size = size
	return geo(parent, mesh, p, mat(color,texture), angle)

func sphere(parent: Node3D, p: Vector3, scale_v: Vector3, color: Color) -> MeshInstance3D:
	var mesh = SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 10
	mesh.rings = 5
	var node = geo(parent,mesh,p,mat(color))
	node.scale = scale_v
	return node

func cylinder(parent: Node3D, p: Vector3, height: float, top: float, bottom: float, color: Color, segments: int = 8) -> MeshInstance3D:
	var mesh = CylinderMesh.new()
	mesh.height = height
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.radial_segments = segments
	return geo(parent,mesh,p,mat(color))

func label3(parent: Node3D, title: String, p: Vector3, color: Color = Color("#e8d9ad")) -> Label3D:
	var l = Label3D.new()
	l.text = title
	l.position = p
	l.font_size = 34
	l.pixel_size = 0.008
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.modulate = color
	l.outline_size = 8
	l.no_depth_test = false
	parent.add_child(l)
	return l

func build_environment() -> void:
	var world = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#243031")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#d0d5c7")
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		env.ssao_enabled=true
		env.ssao_radius=1.5
		env.ssao_intensity=1.4
		env.glow_enabled=true
		env.glow_intensity=0.25
		env.glow_bloom=0.12
		env.fog_enabled=true
		env.fog_light_color=Color("#778681")
		env.fog_density=0.008
	world.environment = env
	add_child(world)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-38,0)
	sun.light_color = Color("#ffe5bd")
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.shadow_blur = 2.4
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)

func build_world() -> void:
	var terrain_tex = "res://assets/textures/dark_grass.jpg"
	var paving = "res://assets/textures/dark_paving.jpg"
	var path_tex = "res://assets/textures/dark_path.jpg"
	box(self, Vector3(0,-0.4,0), Vector3(66,0.7,66), Color("#82917b"), terrain_tex)
	# plazas with layered paving, woodland and rocky ruin areas
	box(self, Vector3(-9,-0.03,-1), Vector3(17,0.11,18), Color("#92938a"), paving)
	box(self, Vector3(1,-0.02,0), Vector3(29,0.07,3.8), Color("#95968a"), path_tex)
	box(self, Vector3(15,-0.02,-8), Vector3(4,0.07,17), Color("#929184"), paving)
	for i in range(55):
		var x = rng.randf_range(-17,-1)
		var z = rng.randf_range(-10,8)
		box(self, Vector3(x,0.04,z),Vector3(rng.randf_range(0.45,0.95),0.08,rng.randf_range(0.45,0.95)),Color("#8d9189").lightened(rng.randf_range(-0.08,0.06)),paving,rng.randf_range(-0.2,0.2))
	# stream and stone bridge
	var stream = box(self,Vector3(1,-0.045,-6),Vector3(3.1,0.1,54),Color("#386d78"))
	var water = ShaderMaterial.new()
	water.shader = preload("res://scripts/water.gdshader")
	stream.material_override = water
	for i in range(24):
		for edge in [-1,1]:
			var bank = Vector3(1+edge*1.76,0,-29+i*2.35)
			if absf(bank.z)>2.7:
				place_model("rock_moss_set_01", bank, rng.randf_range(0.32,0.62),rng.randf_range(0,TAU))
	for i in range(10):
		box(self,Vector3(-1.3+i*0.49,0.18,0),Vector3(0.47,0.33,3.6),Color("#8e938f"),paving)
		for edge in [-1,1]:
			box(self,Vector3(-1.3+i*0.49,0.55,edge*1.72),Vector3(0.46,0.42,0.32),Color("#878c86"),paving)
	# original modular buildings; roofs made from rotated slabs
	house(Vector3(-13,0,-7),Vector3(4.5,2.4,3.6),Color("#66574b"),"KUŹNIA")
	house(Vector3(-6,0,-8),Vector3(4,2.6,3.4),Color("#535d5f"),"TARG")
	house(Vector3(-16,0,4),Vector3(4,2.4,4),Color("#66524f"),"GOSPODA")
	house(Vector3(-6,0,7),Vector3(4,2.8,3.2),Color("#56514d"),"DOM STRAŻY")
	for p in [Vector3(-10,0,-4),Vector3(-5,0,-3),Vector3(-15,0,0),Vector3(-3,0,4)]:
		lantern(p)
	var smith = make_humanoid("Kowal • E",Color("#925a34"),Color("#c1a47f"),false)
	smith.position = smith_pos
	label3(smith,"Kowal",Vector3(0,2.3,0))
	var merchant = make_humanoid("Kupiec • E",Color("#52634e"),Color("#d4b992"),false)
	merchant.position = merchant_pos
	label3(merchant,"Kupiec",Vector3(0,2.3,0))
	# forest density outside the central walking lanes
	for i in range(75):
		var px = rng.randf_range(-29,29)
		var pz = rng.randf_range(-29,29)
		if (px < -1 and px > -19 and absf(pz)<12) or absf(pz)<3 or (px>10 and px<20 and pz<0) or (px>4 and px<15 and pz>2 and pz<12):
			continue
		if absf(px-1)<2.5:
			continue
		tree(Vector3(px,0,pz),rng.randf_range(0.8,1.35))
	for i in range(68):
		var p = Vector3(rng.randf_range(-30,30),0,rng.randf_range(-30,30))
		if p.x < -1 and p.x > -19 and absf(p.z)<12: continue
		if absf(p.z)<2.4 or absf(p.x-1)<2: continue
		place_model("rock_moss_set_01",p,rng.randf_range(0.28,0.85),rng.randf_range(0,TAU))
	# layered ground cover and village props
	for i in range(95):
		var p = Vector3(rng.randf_range(-30,30),0,rng.randf_range(-29,29))
		if (p.x < -1 and p.x > -19 and absf(p.z)<12) or absf(p.z)<2.7 or absf(p.x-1)<2.2:
			continue
		if p.x>12 and p.x<18 and p.z<0: continue
		place_model("fern_02" if i%3==0 else ("grass_medium_01" if i%3==1 else "shrub_02"),p,rng.randf_range(0.24,0.56),rng.randf_range(0,TAU))
	for i in range(22):
		var side = -1 if i%2==0 else 1
		var point = Vector3(4.0+float(i)*0.85,0,side*(3.2+rng.randf_range(0.0,0.9)))
		place_model("grass_medium_01",point,rng.randf_range(0.25,0.4),rng.randf_range(0,TAU))
	for p in [Vector3(-11,0,-6),Vector3(-7.9,0,-5.7),Vector3(-14.6,0,1.9),Vector3(-4.2,0,5.0)]:
		place_model("wooden_barrels_01",p,0.85,0.6)
	for p in [Vector3(-7.8,0,-4),Vector3(-4.2,0,-6),Vector3(-13.8,0,-4),Vector3(-14,0,6)]:
		place_model("wooden_crate_01",p,0.72,0.3)
	market_stall(Vector3(-3.8,0,-4.1),Color("#534b43"))
	market_stall(Vector3(-10,0,4.7),Color("#475452"))
	for p in [Vector3(6,0,5),Vector3(11,0,8),Vector3(9,0,-5),Vector3(18,0,4),Vector3(20,0,-3),Vector3(23,0,6)]:
		spawn_enemy(p,false)
	for p in [Vector3(4,0,8),Vector3(8,0,12),Vector3(12,0,4)]:
		make_resource(p,"Drewno")
	for p in [Vector3(8,0,-5),Vector3(15,0,5),Vector3(22,0,-7)]:
		make_resource(p,"Ruda")
	# Dungeon entrance area: a unique fractured rune arch
	box(self,portal_pos+Vector3(0,0.1,0),Vector3(8,0.2,7),Color("#777973"),paving)
	for side in [-1,1]:
		for i in range(4):
			box(self,portal_pos+Vector3(side*2.2,0.6+i*0.85,0),Vector3(1.05,0.8,1.1),Color("#727075"),"",side*0.11*i)
	place_model("large_castle_door",portal_pos+Vector3(0,0.18,-0.45),3.7,0)
	var amber = Color("#e2a04b")
	var magic_mat = StandardMaterial3D.new()
	magic_mat.albedo_color=amber
	magic_mat.emission_enabled=true
	magic_mat.emission=Color("#e79b38")
	magic_mat.emission_energy_multiplier=1.6
	for i in range(8):
		var theta = PI * float(i)/7.0
		var point = portal_pos+Vector3(cos(theta)*2.1,3.3+sin(theta)*1.8,0)
		var shard = cylinder(self,point,0.75,0,0.34,amber,5)
		shard.rotation.z = theta - PI/2
		shard.material_override=magic_mat
	var portal_light=OmniLight3D.new()
	portal_light.position=portal_pos+Vector3(0,2.4,0.8)
	portal_light.light_color=Color("#ffc473")
	portal_light.light_energy=2.2
	portal_light.omni_range=7
	add_child(portal_light)
	label3(self,"SZCZELINA OTCHŁANI",portal_pos+Vector3(0,5.6,0),Color("#ffc779"))
	spawn_enemy(portal_pos+Vector3(0,0,4),true)

func house(p: Vector3, size: Vector3, roof: Color, title: String) -> void:
	var w = size.x
	var d = size.z
	var h = size.y + 0.65
	var timber = Color("#544236")
	var plaster = Color("#b2a38a")
	var wood = "res://assets/textures/wood.jpg"
	var stone = "res://assets/textures/dark_paving.jpg"
	var tiles = "res://assets/textures/roof.jpg"
	box(self,p+Vector3(0,0.28,0),Vector3(w+0.18,0.56,d+0.18),Color("#77756b"),stone)
	box(self,p+Vector3(0,h/2+0.25,0),Vector3(w,h-0.5,d),plaster,"res://assets/textures/wall.jpg")
	for side in [-1,1]:
		for i in range(5):
			var x = (float(i)/4.0-0.5)*w
			box(self,p+Vector3(x,h/2,side*(d/2+0.045)),Vector3(0.14,h,0.14),timber,wood)
		for y in [0.58,h*0.55,h-0.08]:
			box(self,p+Vector3(0,y,side*(d/2+0.07)),Vector3(w+0.14,0.15,0.15),timber,wood)
		for i in [-1,1]:
			var brace = box(self,p+Vector3(i*w*0.37,h*0.76,side*(d/2+0.08)),Vector3(0.13,h*0.55,0.13),timber,wood)
			brace.rotation.z = i*0.52
		for i in range(4):
			box(self,p+Vector3(side*(w/2+0.04),h/2,(float(i)/3.0-0.5)*d),Vector3(0.14,h,0.14),timber,wood)
		var slope = 0.58
		var length = (w/2+0.35)/cos(slope)
		var slab = box(self,p+Vector3(side*(w/4+0.12),h+w*0.16,0),Vector3(length,0.22,d+0.85),roof,tiles)
		slab.rotation.z = -side*slope
		for j in range(6):
			var t = float(j)/5.0
			var batten = box(self,p+Vector3(side*(w/2+0.30)*t,h+w*0.33-(w/2+0.30)*t*tan(slope)+0.13,0),Vector3(0.09,0.10,d+0.87),roof.darkened(0.22),tiles)
			batten.rotation.z = -side*slope
	# Timber gables fill the triangular ends beneath the roof.
	for side in [-1,1]:
		for i in range(15):
			var x = (float(i)/14.0-0.5)*w
			var rise = maxf(0.06,(w/2-absf(x))*tan(0.58))
			box(self,p+Vector3(x,h+rise/2,side*d/2),Vector3(w/14+0.02,rise,0.16),timber.lightened(0.12),wood)
	box(self,p+Vector3(0,h+w*0.33+0.08,0),Vector3(0.20,0.18,d+0.9),roof.darkened(0.3),tiles)
	box(self,p+Vector3(w*0.28,h+0.95,-d*0.23),Vector3(0.56,2.1,0.62),Color("#77716a"),stone)
	box(self,p+Vector3(w*0.28,h+2.03,-d*0.23),Vector3(0.72,0.15,0.78),Color("#514b44"),stone)
	box(self,p+Vector3(0,1.08,d/2+0.10),Vector3(1.05,2.0,0.18),timber,wood)
	for x in [-0.55,0.55]:
		box(self,p+Vector3(x,1.08,d/2+0.20),Vector3(0.14,2.1,0.18),timber.darkened(0.3),wood)
	box(self,p+Vector3(0,2.12,d/2+0.20),Vector3(1.25,0.18,0.2),timber,wood)
	for wx in [-1,1]:
		var wp = p+Vector3(wx*w*0.32,1.72,d/2+0.11)
		box(self,wp,Vector3(0.78,0.82,0.15),timber.darkened(0.3),wood)
		box(self,wp+Vector3(0,0,0.09),Vector3(0.56,0.60,0.04),Color("#b28a52"))
		box(self,wp+Vector3(0,0,0.13),Vector3(0.07,0.65,0.06),timber)
		box(self,wp+Vector3(0,0,0.13),Vector3(0.60,0.07,0.06),timber)
		box(self,wp+Vector3(0,-0.43,0.12),Vector3(0.92,0.12,0.32),Color("#77756b"),stone)
	for i in range(3):
		box(self,p+Vector3(0,0.07+i*0.10,d/2+0.72-i*0.20),Vector3(1.5,0.14+i*0.20,0.32),Color("#8c877a"),stone)
	label3(self,title,p+Vector3(0,2.55,d/2+0.3),Color("#e9d4a0"))
	blocks.append(Vector3(p.x,maxf(w,d)*0.43,p.z))

func lantern(p: Vector3) -> void:
	cylinder(self,p+Vector3(0,0.8,0),1.6,0.08,0.12,Color("#574638"))
	box(self,p+Vector3(0,1.7,0),Vector3(0.35,0.45,0.35),Color("#b08c60"))
	var light = OmniLight3D.new()
	light.position = p+Vector3(0,1.7,0)
	light.light_color = Color("#f3bf80")
	light.light_energy = 0.9
	light.omni_range = 4
	add_child(light)

func tree(p: Vector3, s: float) -> void:
	place_model("pine_sapling_small",p,5.6*s,rng.randf_range(0,TAU))
	if rng.randf()<0.42:
		place_model("fern_02",p+Vector3(0.5,0,0.3),0.38,0.7)
	blocks.append(Vector3(p.x,0.36*s,p.z))

func make_humanoid(title: String, _cloth: Color, _skin: Color, big: bool) -> Node3D:
	var root = Node3D.new()
	root.name = title.replace(" ","_")
	add_child(root)
	var file = "Knight"
	if "Kupiec" in title: file = "Rogue_Hooded"
	elif "Kowal" in title: file = "Barbarian"
	if big: file = "Skeleton_Warrior"
	add_character(root,file,2.1 if not big else 3.1)
	return root

func spawn_enemy(p: Vector3, boss: bool) -> void:
	var e = Node3D.new()
	e.name = "Straznik" if boss else "Przeklety"
	add_child(e)
	add_character(e,"Skeleton_Warrior" if boss else "Skeleton_Minion",3.0 if boss else 1.8)
	e.position = p
	e.set_meta("spawn",p)
	e.set_meta("boss",boss)
	e.set_meta("max_hp",180 if boss else 45)
	e.set_meta("hp",180 if boss else 45)
	e.set_meta("attack_cd",0.0)
	e.set_meta("windup",0.0)
	e.set_meta("telegraph",null)
	e.set_meta("respawn",0.0)
	var label = label3(e, "Strażnik szczeliny" if boss else "Przeklęty",Vector3(0,3.4 if boss else 2.12,0),Color("#f1a08b"))
	e.set_meta("label",label)
	enemies.append(e)

func make_resource(p: Vector3, kind: String) -> void:
	var n = Node3D.new()
	add_child(n)
	n.position = p
	n.set_meta("kind",kind)
	n.set_meta("timer",0.0)
	if kind == "Drewno":
		place_model("dead_tree_trunk_02",Vector3.ZERO,0.6,0.3,n)
	else:
		place_model("rock_moss_set_01",Vector3.ZERO,0.65,0.4,n)
		for j in range(5):
			var ore=cylinder(n,Vector3(cos(j*1.6)*0.23,0.35+0.07*(j%3),sin(j*1.6)*0.23),0.23,0.065,0.11,Color("#a89169"),5)
			ore.rotation.z=0.25*j
			var metallic=ore.material_override.duplicate() as StandardMaterial3D
			metallic.metallic=0.72
			metallic.roughness=0.36
			ore.material_override=metallic
	label3(n,kind+" • E",Vector3(0,1.03,0),Color("#ded5a9"))
	resources.append(n)

func update_camera() -> void:
	camera.position = player.position + Vector3(14,19,14)
	camera.look_at(player.position+Vector3(0,0.4,0),Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode==KEY_M:
			world_map.visible=not world_map.visible
			return
		if event.physical_keycode==KEY_ESCAPE:
			world_map.hide()
			panel.hide()
			focus_enemy=null
			target=player.position
			cancel_gather()
			return
	if world_map.visible: return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			cancel_gather()
			var ray = camera.project_ray_origin(event.position)
			var direction = camera.project_ray_normal(event.position)
			var hit = Plane(Vector3.UP,0).intersects_ray(ray,direction)
			if hit is Vector3:
				focus_enemy = null
				var closest = 1.85
				for e in enemies:
					if e.visible and e.position.distance_to(hit) < closest:
						focus_enemy = e
						closest = e.position.distance_to(hit)
				target = focus_enemy.position if is_instance_valid(focus_enemy) else hit
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.size = maxf(13,camera.size-1.5)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.size = minf(31,camera.size+1.5)
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_SPACE: dodge()
			KEY_TAB: select_target()
			KEY_4: block_action()
			KEY_1: attack(false)
			KEY_2: attack(true)
			KEY_3: potion()
			KEY_E: interact()
			KEY_I: panel.visible = not panel.visible
			KEY_F5: save_game()
			KEY_F6: toggle_grade()
			KEY_ESCAPE: panel.hide()

func _physics_process(delta: float) -> void:
	elapsed += delta
	dodge_left=maxf(0,dodge_left-delta)
	dodge_cd=maxf(0,dodge_cd-delta)
	stamina=minf(100,stamina+delta*14)
	combo_window=maxf(0,combo_window-delta)
	update_cast(delta)
	update_gather(delta)
	reveal_map()
	player_anim_lock = maxf(0,player_anim_lock-delta)
	var old_player_pos = player.position
	cooldown = maxf(0,cooldown-delta)
	skill_cd = maxf(0,skill_cd-delta)
	var direction = Vector3.ZERO
	var input_vector = Vector2(
		float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	if world_map.visible:
		input_vector=Vector2.ZERO
		target=player.position
	if input_vector.length()>0:
		cancel_gather()
		focus_enemy = null
		direction = (Vector3(1,0,-1).normalized()*input_vector.x+Vector3(1,0,1).normalized()*input_vector.y).normalized()
		target = player.position
	elif dodge_left<=0 and is_instance_valid(focus_enemy) and focus_enemy.visible and not world_map.visible and not is_instance_valid(gather_node):
		target = focus_enemy.position
		if player.position.distance_to(target)<1.9:
			attack(false)
			target = player.position
	if direction == Vector3.ZERO and player.position.distance_to(target)>0.18:
		direction = (target-player.position).normalized()
	if dodge_left>0: direction=dodge_dir
	elif not pending_attack.is_empty() or is_instance_valid(gather_node): direction=Vector3.ZERO
	if direction.length()>0:
		var step = player.position + direction * delta * (11.0 if dodge_left>0 else 5.2)
		step.x = clampf(step.x,-30,30)
		step.z = clampf(step.z,-30,30)
		step.y = 0
		var collision = false
		for b in blocks:
			if Vector2(step.x-b.x,step.z-b.z).length() < b.y+0.25:
				collision = true
				break
		if absf(step.x-1)<1.7 and absf(step.z)>2.0 and absf(step.z)<32:
			collision = true
		if not collision:
			player.position = step
			player.rotation.y = atan2(direction.x,direction.z)
			if dodge_left>0: target=player.position
		else:
			target = player.position
	if player_anim_lock <= 0.0 and not is_instance_valid(gather_node):
		play_anim(player,"Running_A" if player.position.distance_to(old_player_pos)>0.01 else "Idle")
	for e in enemies:
		update_enemy(e,delta)
	for n in resources:
		if not n.visible:
			var timer = float(n.get_meta("timer"))-delta
			n.set_meta("timer",timer)
			if timer <= 0: n.show()
	regen += delta
	if regen >= 2.0:
		regen = 0
		state.mana = mini(state.max_mana,state.mana+3)
		if player.position.x < -2:
			state.hp = mini(state.max_hp,state.hp+5)
	update_camera()
	update_ui()

func update_enemy(e: Node3D, delta: float) -> void:
	if not e.visible:
		var remaining = float(e.get_meta("respawn"))-delta
		e.set_meta("respawn",remaining)
		if remaining <= 0:
			e.position = e.get_meta("spawn")
			e.set_meta("hp",e.get_meta("max_hp"))
			e.show()
			play_anim(e,"Idle")
		return
	var distance = e.position.distance_to(player.position)
	var boss = bool(e.get_meta("boss"))
	var wind=float(e.get_meta("windup"))
	if e.has_meta("stagger") and float(e.get_meta("stagger"))>0:
		e.set_meta("stagger",maxf(0,float(e.get_meta("stagger"))-delta))
		if wind<=0: return
	if wind>0:
		wind-=delta
		e.set_meta("windup",maxf(0,wind))
		if wind<=0:
			var impact: Vector3=e.get_meta("impact")
			var radius: float=e.get_meta("radius")
			clear_telegraph(e)
			if player.position.distance_to(impact)<=radius and dodge_left<=0:
				var harm=21 if boss and int(e.get_meta("hp"))<=90 else (15 if boss else 6)
				if gear_style==1: harm=maxi(1,int(harm*0.8))
				if guard_left>0: harm=maxi(1,int(harm*0.25))
				state.hp-=harm
				floating_damage(player.position,harm)
				cancel_gather()
				play_anim(player,"Hit_A",true)
				player_anim_lock=0.25
				if state.hp<=0:
					state.hp=state.max_hp
					state.mana=state.max_mana
					state.gold=maxi(0,state.gold-10)
					player.position=spawn_pos
					target=spawn_pos
					focus_enemy=null
					pending_attack.clear()
					message("Porażka. Wracasz do osady i tracisz do 10 monet.")
			combat_ring(impact,radius,Color("#dd6048"))
		return
	var cd=maxf(0,float(e.get_meta("attack_cd"))-delta)
	e.set_meta("attack_cd",cd)
	if player.position.x>3 and distance<(8.5 if boss else 5.5) and e.position.distance_to(e.get_meta("spawn"))<12:
		if distance>(2.6 if boss else 1.7):
			var d=(player.position-e.position).normalized()
			e.position+=d*delta*(1.9 if boss else 2.5)
			e.rotation.y=atan2(d.x,d.z)
			play_anim(e,"Running_A")
		elif cd<=0:
			start_enemy_attack(e)
		else: play_anim(e,"Idle")
	else:
		var origin: Vector3=e.get_meta("spawn")
		if e.position.distance_to(origin)>0.15:
			e.position=e.position.move_toward(origin,delta*1.8)
			play_anim(e,"Running_A")
		else: play_anim(e,"Idle")
	var l: Label3D = e.get_meta("label")
	l.text = ("%s  %d/%d" % ["Strażnik" if boss else "Przeklęty",e.get_meta("hp"),e.get_meta("max_hp")])

func attack(skill: bool) -> void:
	if not pending_attack.is_empty() or dodge_left>0 or is_instance_valid(gather_node): return
	if skill and (skill_cd>0 or state.mana<12): return
	if not skill and cooldown>0: return
	var chosen: Node3D=focus_enemy if is_instance_valid(focus_enemy) and focus_enemy.visible else null
	var radius=3.2 if skill else 2.25
	if not is_instance_valid(chosen) or chosen.position.distance_to(player.position)>radius:
		chosen=null
		for e in enemies:
			if e.visible and e.position.distance_to(player.position)<=radius:
				if chosen==null or e.position.distance_to(player.position)<chosen.position.distance_to(player.position): chosen=e
	if chosen==null: return
	var look=chosen.position-player.position
	player.rotation.y=atan2(look.x,look.z)
	if not skill:
		combo_step=1 if combo_window<=0 else combo_step%3+1
		combo_window=2.2
	pending_attack={"time":0.55 if skill else 0.30,"skill":skill,"enemy":chosen,"combo":combo_step}
	player_anim_lock=0.93 if skill else 0.66
	play_anim(player,"2H_Melee_Attack_Spin" if skill else ["1H_Melee_Attack_Slice_Horizontal","1H_Melee_Attack_Reverse","1H_Melee_Attack_Chop"][combo_step-1],true)
	if skill:
		skill_cd=4.5
		state.mana-=12
	else: cooldown=0.8
	target=player.position

func update_cast(delta: float) -> void:
	guard_left=maxf(0,guard_left-delta)
	if pending_attack.is_empty(): return
	pending_attack.time-=delta
	if pending_attack.time>0: return
	var skill: bool=pending_attack.skill
	var chosen: Node3D=pending_attack.enemy
	var chain: int=pending_attack.combo
	pending_attack.clear()
	var hit: Array[Node3D]=[]
	for e in enemies:
		if e.visible and e.position.distance_to(player.position)<=(3.2 if skill else 2.25) and (skill or e==chosen): hit.append(e)
	if skill: combat_ring(player.position,3.2,Color("#ffc276"))
	else: slash_fx(player.position,player.rotation.y,chain)
	if hit.is_empty():
		message("Chybienie — cel poza zasięgiem.")
		return
	for e in hit:
		state.mastery += 1
		impact_fx(e.position)
		play_sfx("steel_impact",e.position)
		var amount = state.damage() + (12 if skill else (4 if chain==3 else 0))
		floating_damage(e.position,amount)
		if float(e.get_meta("windup"))<=0:
			play_anim(e,"Hit_A",true)
			e.set_meta("stagger",0.18)
		e.set_meta("hp",int(e.get_meta("hp"))-amount)
		if int(e.get_meta("hp"))<=0:
			var boss = bool(e.get_meta("boss"))
			state.kills += 1
			state.grant_xp(115 if boss else 22)
			state.gold += 60 if boss else 9
			state.add_item("Rdzeń" if boss else "Skóra",1)
			if boss:
				state.boss_kills += 1
				boss_defeated = true
			clear_telegraph(e)
			e.set_meta("windup",0.0)
			e.hide()
			e.set_meta("respawn",35.0 if boss else 12.0)
			message("Pokonano %s! +%d XP, +%d monet" % ["strażnika" if boss else "przeklętego",115 if boss else 22,60 if boss else 9])
		else:
			message("Trafienie: %d" % amount)

func potion() -> void:
	if state.use_potion(): message("Wypito miksturę: +45 PŻ (maks. do pełna).")
	else: message("Mikstura niedostępna lub pełne zdrowie.")

func interact() -> void:
	if player.position.distance_to(smith_pos)<3.0:
		upgrade_weapon()
	elif player.position.distance_to(merchant_pos)<3:
		panel.show()
		message("Kupiec: sprzedaj fragment łupu lub kup miksturę w ekwipunku.")
	else:
		for n in resources:
			if n.visible and n.position.distance_to(player.position)<2.6:
				start_gather(n)
				return
		message("Podejdź do surowca, kupca lub kowala.")

func upgrade_weapon() -> void:
	if player.position.distance_to(smith_pos)>=3.0:
		message("Podejdź do kowala w osadzie.")
	elif state.upgrade():
		message("Miecz ulepszony do +%d!" % state.weapon_rank)
		refresh_equipment()
	else:
		message("Potrzebujesz 2 rudy, 1 drewna i %d monet (maks. +5)." % state.upgrade_cost())

func trade(buy: bool) -> void:
	if player.position.distance_to(merchant_pos)>=3.0:
		message("Handel jest dostępny przy kupcu.")
		return
	var success = state.buy_potion() if buy else state.sell_skin()
	message("Transakcja zakończona." if success else "Brak monet lub łupu.")

func message(s: String) -> void:
	if not log_lines.is_empty() and log_lines[-1]==s: return
	if log_lines.size() == 4: log_lines.pop_front()
	log_lines.append(s)
	if is_instance_valid(log_label): log_label.text = "\n".join(log_lines)

func save_game() -> void:
	var file = FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		var data=state.snapshot()
		data["explored"]=explored.keys()
		data["gear_style"]=gear_style
		data["resource_mastery"]=resource_mastery
		file.store_string(JSON.stringify(data))
		message("Zapisano lokalny postęp.")
	else: message("Nie udało się zapisać gry.")

func load_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if data is Dictionary:
			state.restore(data)
			for k in data.get("explored",[]): explored[int(k)]=true
			gear_style=clampi(int(data.get("gear_style",0)),0,1)
			for kind in resource_mastery: resource_mastery[kind]=int(data.get("resource_mastery",{}).get(kind,0))
			refresh_equipment()

func frame(bg: Color = Color("#171a19e8"), border: Color = Color("#928271")) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 10
	s.content_margin_bottom = 10
	return s

func section(parent: Node, pos: Vector2, width: float, height: float) -> VBoxContainer:
	var p = PanelContainer.new()
	p.position = pos
	p.size = Vector2(width,height)
	p.add_theme_stylebox_override("panel",frame())
	parent.add_child(p)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation",6)
	p.add_child(v)
	return v

func text_label(parent: Node, value: String, size: int = 16, color: Color = Color("#eee3c5")) -> Label:
	var l = Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	parent.add_child(l)
	return l

func meter(parent: Node, color: Color, h: float) -> ProgressBar:
	var bar = ProgressBar.new()
	bar.custom_minimum_size = Vector2(220,h)
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background",frame(Color("#111918"),Color("#40493f")))
	var fill = StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("fill",fill)
	parent.add_child(bar)
	return bar

func action_btn(parent: Node, label: String, callback: Callable) -> Button:
	var b = Button.new()
	b.text = label
	b.custom_minimum_size = Vector2(105,34)
	b.add_theme_stylebox_override("normal",frame(Color("#303b32"),Color("#928271")))
	b.add_theme_stylebox_override("hover",frame(Color("#455241"),Color("#dac294")))
	b.add_theme_stylebox_override("pressed",frame(Color("#56614b"),Color("#eeeeaa")))
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func icon_tex(name: String) -> Texture2D:
	var path="res://assets/icons/"+name+".svg"
	return load(path) if ResourceLoader.exists(path) else null

func skill_tile(parent: Node, key: String, title: String, icon_name: String, call: Callable) -> Button:
	var v=VBoxContainer.new()
	v.add_theme_constant_override("separation",1)
	parent.add_child(v)
	var b=action_btn(v,key,call)
	b.custom_minimum_size=Vector2(64,58)
	b.icon=icon_tex(icon_name)
	b.expand_icon=true
	b.tooltip_text=title
	b.add_theme_constant_override("icon_max_width",32)
	var l=text_label(v,title,11,Color("#c8b99a"))
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	return b

func build_ui() -> void:
	var canvas = CanvasLayer.new()
	add_child(canvas)
	var root = Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var left = section(root,Vector2(18,18),282,137)
	text_label(left,"WĘDROWIEC   /   POGRANICZE",15,Color("#dec28d"))
	stats = text_label(left,"",16)
	hp_bar = meter(left,Color("#a6473f"),17)
	mana_bar = meter(left,Color("#456d9e"),13)
	xp_bar = meter(left,Color("#bba15b"),8)
	stamina_bar=meter(left,Color("#8c9f69"),7)
	var right = section(root,Vector2(1038,18),224,180)
	text_label(right,"POGRANICZE  •  N ↑",14,Color("#e4c792"))
	var map=preload("res://scripts/minimap.gd").new()
	map.world=self
	map.custom_minimum_size=Vector2(190,150)
	map.mouse_filter=Control.MOUSE_FILTER_IGNORE
	minimap_canvas=map
	var mini_clip=Control.new()
	mini_clip.custom_minimum_size=Vector2(190,150)
	mini_clip.clip_contents=true
	right.add_child(mini_clip)
	mini_clip.add_child(map)
	map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var diary=section(root,Vector2(1002,227),260,110)
	text_label(diary,"DZIENNIK WYPRAWY",14,Color("#e4c792"))
	quest = text_label(diary,"",13)
	quest.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest.custom_minimum_size.x = 225
	var controls = section(root,Vector2(18,596),320,50)
	hint = text_label(controls,"WASD / klik – ruch   ·   E – akcja\nM – mapa   ·   I – plecak   ·   Tab – cel",13)
	var messages = section(root,Vector2(18,660),350,120)
	text_label(messages,"DZIENNIK ZDARZEŃ",12,Color("#b6a27c"))
	log_label = text_label(messages,"",12)
	log_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	log_label.custom_minimum_size.x=316
	var actions = section(root,Vector2(444,685),410,88)
	var row = HBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",8)
	actions.add_child(row)
	attack_button=skill_tile(row,"1","Cios","broadsword",func(): attack(false))
	skill_button=skill_tile(row,"2","Wir ostrzy","spinning-sword",func(): attack(true))
	skill_tile(row,"3","Mikstura","potion-ball",potion)
	skill_tile(row,"4","Blok","crossed-swords",block_action)
	skill_tile(row,"I","Plecak","knapsack",func(): panel.visible = not panel.visible)
	skill_status=text_label(actions,"",12,Color("#c6ae7c"))
	skill_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	panel = PanelContainer.new()
	panel.position = Vector2(922,235)
	panel.custom_minimum_size = Vector2(340,390)
	panel.add_theme_stylebox_override("panel",frame(Color("#121b18f7"),Color("#b19762")))
	root.add_child(panel)
	var inv = VBoxContainer.new()
	inv.add_theme_constant_override("separation",3)
	panel.add_child(inv)
	text_label(inv,"WYPOSAŻENIE",19,Color("#e4c792"))
	inv_label = text_label(inv,"",14)
	inventory_grid=GridContainer.new()
	inventory_grid.columns=3
	inventory_grid.add_theme_constant_override("h_separation",5)
	inventory_grid.add_theme_constant_override("v_separation",5)
	inv.add_child(inventory_grid)
	var icons={"Mikstura":"potion-ball","Drewno":"wood-pile","Ruda":"stone-block","Skóra":"wolf-head","Rdzeń":"crystal-cluster"}
	for item in icons:
		var tile=PanelContainer.new()
		tile.custom_minimum_size=Vector2(91,60)
		tile.add_theme_stylebox_override("panel",frame(Color("#303a30"),Color("#6b6654")))
		inventory_grid.add_child(tile)
		var v=VBoxContainer.new()
		v.add_theme_constant_override("separation",1)
		tile.add_child(v)
		var image=TextureRect.new()
		image.texture=icon_tex(icons[item])
		image.custom_minimum_size=Vector2(27,27)
		image.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(image)
		var l=text_label(v,item,11)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		item_labels[item]=l
	action_btn(inv,"Załóż / zdejmij pancerz",cycle_gear)
	action_btn(inv,"Ulepsz miecz u kowala",upgrade_weapon)
	action_btn(inv,"Kup miksturę • 12 monet",func(): trade(true))
	action_btn(inv,"Sprzedaj łup • 7 monet",func(): trade(false))
	action_btn(inv,"Sprzedaj 2 surowce",sell_resources)
	var close=HBoxContainer.new()
	inv.add_child(close)
	action_btn(close,"Zapisz",save_game)
	action_btn(close,"Zamknij",func(): panel.hide())
	text_label(inv,"Ikony: Game-icons.net • CC BY 3.0",10,Color("#a8a397"))
	panel.hide()
	var target_content=section(root,Vector2(470,18),340,66)
	enemy_panel=target_content.get_parent()
	enemy_title=text_label(target_content,"",15)
	enemy_bar=meter(target_content,Color("#a6473f"),13)
	enemy_panel.hide()
	var gather_content=section(root,Vector2(455,575),360,64)
	gather_label=text_label(gather_content,"",14)
	gather_bar=meter(gather_content,Color("#bba15b"),12)
	gather_content.get_parent().hide()
	world_map=PanelContainer.new()
	world_map.position=Vector2(290,35)
	world_map.custom_minimum_size=Vector2(700,727)
	world_map.add_theme_stylebox_override("panel",frame(Color("#111916"),Color("#c0a475")))
	root.add_child(world_map)
	var mv=VBoxContainer.new()
	world_map.add_child(mv)
	var mh=HBoxContainer.new()
	mv.add_child(mh)
	text_label(mh,"ATLAS  /  POGRANICZE",20)
	var spacer=Control.new()
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	mh.add_child(spacer)
	action_btn(mh,"Zamknij  M",func(): world_map.hide())
	var big=preload("res://scripts/minimap.gd").new()
	big.world=self
	big.full_map=true
	big.custom_minimum_size=Vector2(640,610)
	var big_clip=Control.new()
	big_clip.custom_minimum_size=Vector2(640,610)
	big_clip.clip_contents=true
	mv.add_child(big_clip)
	big_clip.add_child(big)
	big.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map_readout=text_label(mv,"",14)
	text_label(mv,"Kliknij mapę, aby oznaczyć cel wyprawy.  •  N ↑",13)
	world_map.hide()
	refresh_equipment()

func update_ui() -> void:
	if not is_instance_valid(stats): return
	stats.text = "Poz. %d  ·  %d monet  ·  ostrze +%d\nPŻ %d/%d  |  PM %d/%d" % [state.level,state.gold,state.weapon_rank,state.hp,state.max_hp,state.mana,state.max_mana]
	hp_bar.max_value = state.max_hp
	hp_bar.value = state.hp
	mana_bar.max_value = state.max_mana
	mana_bar.value = state.mana
	xp_bar.max_value = state.needed_xp()
	xp_bar.value = state.xp
	quest.text = "Pokonaj potwory: %d / 3\nUlepsz miecz u kowala.\nStrażnik: %s" % [mini(state.kills,3),"pokonany" if state.boss_kills>0 else "do pokonania"]
	inv_label.text = "Miecz +%d  •  Atak %d  •  Mistrzostwo %d\nZbroja: %s" % [state.weapon_rank,state.damage(),state.mastery,"płytowa (−20% obrażeń)" if gear_style==1 else "przeszywanica"]
	for key in item_labels:
		item_labels[key].text = "%s ×%d" % ["Łup" if key=="Skóra" else key,state.items[key]]
	skill_status.text="Wir gotowy" if skill_cd <= 0 else "Wir ostrzy: %.1f s" % skill_cd
	skill_button.disabled=skill_cd>0 or state.mana<12
	attack_button.disabled=cooldown>0
	stamina_bar.value=stamina
	skill_status.text+="  |  Seria %d/3  |  Unik: " % (combo_step if combo_window>0 else 0)+("gotowy" if dodge_cd<=0 else "%.1f s" % dodge_cd)
	if is_instance_valid(focus_enemy) and focus_enemy.visible:
		enemy_panel.show()
		enemy_title.text=("Strażnik szczeliny" if focus_enemy.get_meta("boss") else "Przeklęty")+"   •   "+("ATAK!" if float(focus_enemy.get_meta("windup"))>0 else "Cel")
		enemy_bar.max_value=focus_enemy.get_meta("max_hp")
		enemy_bar.value=focus_enemy.get_meta("hp")
	else: enemy_panel.hide()
	if is_instance_valid(target_ring): target_ring.visible=is_instance_valid(focus_enemy) and focus_enemy.visible
	if is_instance_valid(focus_enemy) and focus_enemy.visible:
		if not is_instance_valid(target_ring):
			var torus=TorusMesh.new()
			torus.inner_radius=0.62
			torus.outer_radius=0.69
			var tm=StandardMaterial3D.new()
			tm.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			tm.albedo_color=Color("#dfb972")
			target_ring=geo(self,torus,focus_enemy.position,tm)
		target_ring.position=focus_enemy.position+Vector3(0,0.12,0)
	if world_map.visible: map_readout.text="Odkryto %.1f%% regionu  |  Znacznik: %s" % [explored.size()/10.24,"ustawiony" if waypoint != Vector3.INF else "brak"]


func model_scene(path: String) -> PackedScene:
	if not model_cache.has(path):
		model_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return model_cache[path] as PackedScene

func get_scene_bounds(node: Node, xf: Transform3D = Transform3D.IDENTITY) -> AABB:
	var x = xf
	if node is Node3D: x = xf * node.transform
	var bounds = AABB()
	var found = false
	if node is MeshInstance3D and node.mesh:
		bounds = x * node.mesh.get_aabb()
		found = true
	for c in node.get_children():
		var a = get_scene_bounds(c,x)
		if a.size.length_squared() > 0.00001:
			bounds = bounds.merge(a) if found else a
			found = true
	return bounds

func place_model(name: String, p: Vector3, height: float, angle: float = 0.0, parent: Node3D = null) -> Node3D:
	var path = "res://assets/scenery/"+name+".glb"
	var packed = model_scene(path)
	if packed == null: return null
	var root = Node3D.new()
	(parent if parent != null else self).add_child(root)
	var instance = packed.instantiate() as Node3D
	root.add_child(instance)
	if not model_bounds.has(path): model_bounds[path] = get_scene_bounds(instance)
	if name in ["rock_moss_set_01","wooden_crate_01","wooden_barrels_01","large_castle_door"]:
		darken_scenery(instance)
	var b: AABB = model_bounds[path]
	var sz = minf(height / maxf(0.01,b.size.y), height * 3.0 / maxf(0.01,maxf(b.size.x,b.size.z)))
	instance.position -= Vector3(b.get_center().x,b.position.y,b.get_center().z)
	root.scale = Vector3.ONE*sz
	root.position = p
	root.rotation.y = angle
	scene_models += 1
	return root

func find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer: return n
	for c in n.get_children():
		var a = find_anim(c)
		if a != null: return a
	return null

func hide_extras(n: Node, model: String) -> void:
	if n is Node3D:
		var nm = str(n.name).to_lower()
		if nm in ["1h_sword_offhand","2h_sword","rectangle_shield","round_shield","spike_shield"]:
			n.hide()
		if model != "Knight" and (nm.contains("shield") or nm.contains("sword") or nm.contains("axe") or nm.contains("dagger")):
			# leave built-in armed skeleton variants visible; hide alternative accessories on villagers
			if model in ["Barbarian","Rogue_Hooded"]: n.hide()
	for c in n.get_children(): hide_extras(c,model)

func add_character(root: Node3D, model: String, height: float) -> void:
	# Normalize rest-pose geometry without imported animation scale tracks.
	var file = "guard"
	if model=="Knight": file="plate" if gear_style==1 else "under"
	elif model=="Skeleton_Warrior": file="plate"
	elif model=="Skeleton_Minion" or model=="Rogue_Hooded": file="inquisitor"
	var packed = model_scene("res://assets/realistic/"+file+".glb")
	if packed == null: return
	var holder = Node3D.new()
	root.add_child(holder)
	root.set_meta("character_holder",holder)
	if root.has_meta("realistic_rig"): root.remove_meta("realistic_rig")
	if root.has_meta("animation"): root.remove_meta("animation")
	if root.has_meta("equipment"):
		var old_equip: Node3D = root.get_meta("equipment")
		if is_instance_valid(old_equip): old_equip.queue_free()
		root.remove_meta("equipment")
	var inst = packed.instantiate() as Node3D
	holder.add_child(inst)
	var rig = find_skeleton(inst)
	var anim = find_anim(inst)
	if anim: anim.stop()
	if rig:
		rig.reset_bone_poses()
		rig.force_update_all_bone_transforms()
	var b = get_rest_mesh_bounds(inst, inst)
	if b.size.y < 0.01: b = get_scene_bounds(inst)
	var factor = minf(height/maxf(0.01,b.size.y),height*1.5/maxf(0.01,maxf(b.size.x,b.size.z)))
	inst.position -= Vector3(b.get_center().x,b.position.y,b.get_center().z)
	holder.scale = Vector3.ONE*factor
	apply_livery(inst,model)
	var equip = Node3D.new()
	root.add_child(equip)
	equip.position = Vector3(height*0.28,height*0.48,0)
	root.set_meta("equipment",equip)
	if rig:
		var mod = preload("res://scripts/humanoid_motion.gd").new()
		mod.actor = root
		rig.add_child(mod)
		root.set_meta("realistic_rig",rig)
		root.set_meta("animation",true)
	root.set_meta("motion","Idle")
	if model=="Knight": active_armor=gear_style

func get_rest_mesh_bounds(node: Node, origin: Node3D) -> AABB:
	var result = AABB()
	var valid = false
	if node is MeshInstance3D and node.mesh != null:
		var mesh_node = node as MeshInstance3D
		var baked = mesh_node.bake_mesh_from_current_skeleton_pose() if mesh_node.skin != null else null
		var bounds = baked.get_aabb() if baked != null else mesh_node.mesh.get_aabb()
		result = (origin.global_transform.affine_inverse() * mesh_node.global_transform) * bounds
		valid = true
	for child in node.get_children():
		var bounds = get_rest_mesh_bounds(child, origin)
		if bounds.size.length_squared() > 0.000001:
			result = result.merge(bounds) if valid else bounds
			valid = true
	return result

func play_anim(root: Node3D, clip: String, force: bool=false) -> void:
	if not root.has_meta("animation"): return
	root.set_meta("motion",clip)
	if force:
		var rig: Skeleton3D=root.get_meta("realistic_rig",null)
		if rig:
			for child in rig.get_children():
				if child is SkeletonModifier3D and child.has_method("turn_bone"): child.time=0.0

func market_stall(p: Vector3, cloth: Color) -> void:
	for x in [-1,1]:
		for z in [-1,1]:
			box(self,p+Vector3(x*1.12,1.05,z*0.68),Vector3(0.12,2.1,0.12),Color("#8c7258"),"res://assets/textures/wood.jpg")
	box(self,p+Vector3(0,0.93,0),Vector3(2.45,0.14,1.45),Color("#887151"),"res://assets/textures/wood.jpg")
	for i in range(6):
		var awning = box(self,p+Vector3((i-2.5)*0.43,2.23,0),Vector3(0.44,0.08,1.9),cloth.lightened(0.12) if i%2==0 else cloth.darkened(0.15))
		awning.rotation.x = 0.12
	place_model("wooden_crate_01",p+Vector3(-0.67,1.03,0.08),0.38,0.3)
	place_model("wooden_crate_01",p+Vector3(0.5,1.03,0.05),0.28,0.1)
	blocks.append(Vector3(p.x,0.85,p.z))

func combat_ring(p: Vector3, radius: float, color: Color) -> void:
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=color
	m.albedo_color.a=0.65
	var torus = TorusMesh.new()
	torus.inner_radius = radius-0.1
	torus.outer_radius = radius
	torus.rings=32
	torus.ring_segments=8
	var fx=geo(self,torus,p+Vector3(0,0.18,0),m)
	var t=create_tween().set_parallel(true)
	t.tween_property(fx,"scale",Vector3.ONE*1.12,0.28)
	t.tween_property(m,"albedo_color:a",0.0,0.30)
	t.chain().tween_callback(fx.queue_free)

func floating_damage(p: Vector3, amount: int) -> void:
	var l = label3(self,"−%d" % amount,p+Vector3(0,2.35,0),Color("#ffc877"))
	l.font_size=42
	var t=create_tween().set_parallel(true)
	t.tween_property(l,"position:y",l.position.y+0.9,0.65)
	t.tween_property(l,"modulate:a",0.0,0.65)
	t.chain().tween_callback(l.queue_free)

func build_grade() -> void:
	grade_layer=CanvasLayer.new()
	grade_layer.layer=0
	add_child(grade_layer)
	var overlay=ColorRect.new()
	overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
	grade_layer.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grade_material=ShaderMaterial.new()
	grade_material.shader=preload("res://scripts/dark_grade.gdshader")
	grade_material.set_shader_parameter("strength",0.0)
	overlay.material=grade_material

func toggle_grade() -> void:
	grade_on=not grade_on
	grade_material.set_shader_parameter("strength",1.0 if grade_on else 0.0)
	message("Filtr klimatu: "+("włączony" if grade_on else "wyłączony"))

func find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for child in n.get_children():
		var skeleton = find_skeleton(child)
		if skeleton != null: return skeleton
	return null

func apply_livery(node: Node, model: String) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for i in range(node.mesh.get_surface_count()):
			var mat0=node.get_active_material(i)
			if mat0 is StandardMaterial3D:
				var key=str(mat0.get_instance_id())+model
				if not character_livery.has(key):
					var m=mat0.duplicate() as StandardMaterial3D
					# Neutral iron, weathered fabric and bone instead of bright plastic.
					var tint=Color("#665d58") if model=="Skeleton_Warrior" else (Color("#9c7164") if model=="Skeleton_Minion" else Color.WHITE) if model.begins_with("Skeleton") else (Color("#869d92") if model=="Rogue_Hooded" else (Color("#a69b83") if model=="Barbarian" else Color("#aeb6b7")))
					m.albedo_color=m.albedo_color*tint
					m.roughness=1.0 if m.roughness_texture!=null else 0.78
					m.metallic=1.0 if m.metallic_texture!=null else 0.15
					m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					character_livery[key]=m
				node.set_surface_override_material(i,character_livery[key])
	for child in node.get_children(): apply_livery(child,model)

func darken_scenery(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for i in range(node.mesh.get_surface_count()):
			var base=node.get_active_material(i)
			if base is StandardMaterial3D:
				var key="scenery_"+str(base.get_instance_id())
				if not character_livery.has(key):
					var m=base.duplicate() as StandardMaterial3D
					m.albedo_color=m.albedo_color*Color("#b3b8b2")
					m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					character_livery[key]=m
				node.set_surface_override_material(i,character_livery[key])
	for child in node.get_children(): darken_scenery(child)

func is_explored(p: Vector3) -> bool:
	var x=clampi(int(floor((p.x+32)/2)),0,31)
	var z=clampi(int(floor((p.z+32)/2)),0,31)
	return explored.has(z*32+x)

func reveal_map() -> void:
	var p=player.position
	for z in range(maxi(0,int((p.z+32-8)/2)),mini(32,int((p.z+32+8)/2)+1)):
		for x in range(maxi(0,int((p.x+32-8)/2)),mini(32,int((p.x+32+8)/2)+1)):
			if Vector2(-31+x*2,-31+z*2).distance_to(Vector2(p.x,p.z))<=8:
				explored[z*32+x]=true

func select_target() -> void:
	var nearby: Array[Node3D]=[]
	for e in enemies:
		if e.visible and e.position.distance_to(player.position)<12: nearby.append(e)
	nearby.sort_custom(func(a,b): return a.position.distance_to(player.position)<b.position.distance_to(player.position))
	if nearby.is_empty(): return
	focus_enemy=nearby[(nearby.find(focus_enemy)+1)%nearby.size()]

func dodge() -> void:
	if dodge_cd>0 or stamina<25: return
	cancel_gather()
	pending_attack.clear()
	var v=Vector3(sin(player.rotation.y),0,cos(player.rotation.y))
	var x=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
	var z=float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
	if absf(x)+absf(z)>0: v=(Vector3(1,0,-1)*x+Vector3(1,0,1)*z).normalized()
	else: v=-v
	dodge_dir=v
	dodge_left=0.32
	dodge_cd=2.2
	stamina-=25
	focus_enemy=null
	target=player.position
	player_anim_lock=0.32
	play_anim(player,"Dodge",true)

var guard_left := 0.0
func block_action() -> void:
	if stamina<20 or guard_left>0: return
	cancel_gather()
	guard_left=0.75
	stamina-=20
	combat_ring(player.position,0.8,Color("#a5c1d9"))
	message("Garda — ograniczenie obrażeń przez 0,75 s.")

func clear_telegraph(e: Node3D) -> void:
	if not e.has_meta("telegraph"): return
	var fx=e.get_meta("telegraph")
	if is_instance_valid(fx): fx.queue_free()
	e.set_meta("telegraph",null)

func start_enemy_attack(e: Node3D) -> void:
	var boss: bool=e.get_meta("boss")
	var radius=2.7 if boss else 1.35
	var impact=player.position
	var duration=0.95 if boss else 0.65
	e.set_meta("windup",duration)
	e.set_meta("attack_cd",1.3 if boss else 1.0)
	e.set_meta("impact",impact)
	e.set_meta("radius",radius)
	var look=impact-e.position
	e.rotation.y=atan2(look.x,look.z)
	play_anim(e,"1H_Melee_Attack_Chop",true)
	var mesh=CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius
	mesh.height=0.025
	mesh.radial_segments=48
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=Color(0.82,0.14,0.075,0.27)
	var zone=geo(self,mesh,impact+Vector3(0,0.14,0),m)
	e.set_meta("telegraph",zone)
	var rim=TorusMesh.new()
	rim.inner_radius=radius-0.09
	rim.outer_radius=radius
	var rm=m.duplicate() as StandardMaterial3D
	rm.albedo_color=Color(1.0,0.35,0.15,0.9)
	geo(zone,rim,Vector3(0,0.01,0),rm)
	create_tween().tween_property(m,"albedo_color:a",0.57,duration)

func impact_fx(p: Vector3) -> void:
	var fx=GPUParticles3D.new()
	fx.amount=14
	fx.one_shot=true
	fx.lifetime=0.32
	fx.explosiveness=1.0
	var process=ParticleProcessMaterial.new()
	process.direction=Vector3.UP
	process.spread=75
	process.initial_velocity_min=2
	process.initial_velocity_max=5
	process.gravity=Vector3(0,-12,0)
	process.scale_min=0.5
	process.scale_max=1.4
	fx.process_material=process
	var mesh=BoxMesh.new()
	mesh.size=Vector3(0.035,0.035,0.12)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("#e9b46b")
	mesh.material=m
	fx.draw_pass_1=mesh
	add_child(fx)
	fx.position=p+Vector3(0,1.05,0)
	fx.emitting=true
	get_tree().create_timer(0.6).timeout.connect(fx.queue_free)

func start_gather(n: Node3D) -> void:
	if is_instance_valid(gather_node) or not pending_attack.is_empty() or dodge_left>0: return
	gather_node=n
	gather_left=3.0
	gather_origin=player.position
	target=player.position
	focus_enemy=null
	var d=n.position-player.position
	player.rotation.y=atan2(d.x,d.z)
	refresh_equipment(true)
	play_anim(player,"1H_Melee_Attack_Chop",true)
	gather_label.text="Wydobywanie rudy" if n.get_meta("kind")=="Ruda" else "Ścinanie drewna"
	gather_bar.max_value=3.0
	gather_bar.value=0
	gather_bar.get_parent().get_parent().show()

func update_gather(delta: float) -> void:
	if not is_instance_valid(gather_node): return
	if player.position.distance_to(gather_origin)>0.25 or not gather_node.visible:
		cancel_gather()
		return
	var before=int(ceil(gather_left))
	gather_left-=delta
	gather_bar.value=3.0-gather_left
	if int(ceil(gather_left))<before:
		impact_fx(gather_node.position)
		play_sfx("stone_pick" if gather_node.get_meta("kind")=="Ruda" else "wood_chop",gather_node.position)
		play_anim(player,"1H_Melee_Attack_Chop",true)
	if gather_left<=0:
		var n=gather_node
		var kind=str(n.get_meta("kind"))
		resource_mastery[kind]+=1
		var amount=3 if resource_mastery[kind]%5==0 else 2
		state.add_item(kind,amount)
		n.hide()
		n.set_meta("timer",18.0)
		message("Zebrano: %s ×%d  •  fach %d" % [kind,amount,resource_mastery[kind]])
		cancel_gather()

func cancel_gather() -> void:
	if not is_instance_valid(gather_node): return
	gather_node=null
	gather_left=0
	gather_bar.get_parent().get_parent().hide()
	refresh_equipment()

func cycle_gear() -> void:
	if gear_style==0 and state.weapon_rank<1:
		message("Pancerz płytowy odblokujesz po pierwszym ulepszeniu broni.")
		return
	gear_style=1-gear_style
	refresh_equipment()
	message("Założono pancerz płytowy: −20% obrażeń." if gear_style==1 else "Założono przeszywanicę.")

func refresh_equipment(gathering: bool=false) -> void:
	if not is_instance_valid(player): return
	if gear_style!=active_armor:
		if player.has_meta("character_holder"):
			var old: Node3D=player.get_meta("character_holder")
			player.remove_child(old)
			old.queue_free()
		add_character(player,"Knight",2.1)
	if not player.has_meta("equipment"): return
	var holder: Node3D=player.get_meta("equipment")
	for child in holder.get_children():
		holder.remove_child(child)
		child.queue_free()
	var color=Color("#78888a") if state.weapon_rank<3 else Color("#b09a76")
	if gathering:
		box(holder,Vector3(0,0.30,0),Vector3(0.07,0.66,0.07),Color("#6b4c32"),"res://assets/textures/wood.jpg")
		if is_instance_valid(gather_node) and gather_node.get_meta("kind")=="Ruda":
			box(holder,Vector3(0,0.63,0),Vector3(0.42,0.085,0.10),Color("#89908a"))
			var pick=PrismMesh.new()
			pick.size=Vector3(0.14,0.24,0.09)
			var tip=geo(holder,pick,Vector3(0.22,0.60,0),mat(Color("#89908a")))
			tip.rotation.z=-PI/2
		else:
			var axe=BoxMesh.new()
			axe.size=Vector3(0.23,0.28,0.07)
			geo(holder,axe,Vector3(0.15,0.59,0),mat(Color("#89908a")))
	else:
		var blade=0.68+state.weapon_rank*0.055
		box(holder,Vector3(0,0.08,0),Vector3(0.06,0.20,0.06),Color("#4d3e2e"))
		box(holder,Vector3(0,0.20,0),Vector3(0.27,0.055,0.09),Color("#ac9162"))
		var sword=box(holder,Vector3(0,0.23+blade/2,0),Vector3(0.085+state.weapon_rank*0.006,blade,0.028),color)
		var m=sword.material_override.duplicate() as StandardMaterial3D
		m.metallic=0.84
		m.roughness=0.25
		sword.material_override=m
		var tip=PrismMesh.new()
		tip.size=Vector3(0.085,0.12,0.028)
		geo(holder,tip,Vector3(0,0.29+blade,0),m)

func sell_resources() -> void:
	if player.position.distance_to(merchant_pos)>=3:
		message("Podejdź do kupca.")
		return
	for kind in ["Ruda","Drewno"]:
		if state.items[kind]>=2:
			state.items[kind]-=2
			var value=10 if kind=="Ruda" else 6
			state.gold+=value
			message("Sprzedano %s ×2  •  +%d monet" % [kind,value])
			return
	message("Potrzebujesz przynajmniej 2 sztuk surowca.")

func play_sfx(name: String, p: Vector3) -> void:
	var sound=AudioStreamPlayer3D.new()
	sound.stream=load("res://assets/audio/"+name+".wav")
	sound.volume_db=-13.0
	sound.unit_size=8.0
	add_child(sound)
	sound.position=p
	sound.finished.connect(sound.queue_free)
	sound.play()

func slash_fx(p: Vector3, yaw: float, chain: int) -> void:
	var mesh=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(24):
		var a=yaw-1.05+float(i)/24*2.1
		var b=yaw-1.05+float(i+1)/24*2.1
		var u=Vector3(sin(a),0,cos(a))
		var v=Vector3(sin(b),0,cos(b))
		var rise=0.75 if chain==3 else 1.0
		for point in [u*0.65,u*2.05,v*2.05,u*0.65,v*2.05,v*0.65]:
			mesh.surface_add_vertex(point+Vector3(0,rise+0.12*point.x,0))
	mesh.surface_end()
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	m.albedo_color=Color(0.9,0.82,0.64,0.22)
	var fx=geo(self,mesh,p,m)
	var t=create_tween()
	t.tween_property(m,"albedo_color:a",0.0,0.19)
	t.tween_callback(fx.queue_free)
