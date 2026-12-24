extends "res://scripts/village_lab.gd"

# Nominal rest bounds in metres, altitude, clips for keys 1–4.
const CAST := {
	"Knight": [1.82, 0.0, ["Idle", "Walking", "Run", "Run_swordAttack"]],
	"Wolf": [0.95, 0.0, ["Idle", "Walk", "Gallop", "Attack"]],
	"Horse": [2.12, 0.0, ["Idle", "Walk", "Gallop", "Attack_Kick"]],
	"Bat": [0.48, 1.65, ["Bat_Flying", "Bat_Flying", "Bat_Flying", "Bat_Attack"]],
}
var actors := {}
var players := {}
var clips := {}

func _ready() -> void:
	if "--village" in OS.get_cmdline_user_args():
		super._ready()
		if not available:
			return
	else:
		camera = Camera3D.new()
		add_child(camera)
		camera.position = Vector3(31,45,39)
		camera.look_at(Vector3.ZERO)
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.current = true
		var ground := MeshInstance3D.new()
		ground.mesh = PlaneMesh.new()
		ground.scale = Vector3.ONE * 60
		var material := StandardMaterial3D.new()
		material.albedo_color = Color("#797d61")
		ground.material_override = material
		add_child(ground)
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-48,-35,0)
		sun.shadow_enabled = true
		add_child(sun)
	camera.size = 9.0
	for id in CAST:
		if not spawn_actor(id):
			push_error("Missing or incompatible model: " + id)
			return
	show_action(0)

func spawn_actor(id: String) -> bool:
	var path := "res://assets/probe/" + id + ".glb"
	if not ResourceLoader.exists(path):
		return false
	var model: Node3D = load(path).instantiate()
	add_child(model)
	# The CC0 knight conversion exported solid surfaces with MASK and alpha zero.
	if id == "Knight":
		for part in model.find_children("*","MeshInstance3D"):
			for surface in part.mesh.get_surface_count():
				var mat = part.get_active_material(surface)
				if mat is BaseMaterial3D and mat.albedo_color.a == 0:
					var solid := mat.duplicate() as BaseMaterial3D
					solid.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
					solid.albedo_color.a = 1.0
					part.set_surface_override_material(surface,solid)
	var box := bounds(model)
	var found := model.find_children("*","AnimationPlayer")
	if box.size.y <= 0 or found.is_empty():
		return false
	var player: AnimationPlayer = found[0]
	var factor: float = CAST[id][0] / box.size.y
	model.scale *= factor
	model.position = camera.global_basis.x * (actors.size() - 1.5) * 2.45
	model.position.y = CAST[id][1]
	model.position -= Vector3(box.get_center().x,box.position.y,box.get_center().z) * factor
	var names := player.get_animation_list()
	var actions := []
	for suffix in CAST[id][2]:
		var match_name := ""
		for clip in names:
			if clip.get_slice("|",clip.count("|")) == suffix:
				match_name = clip
				if clip == suffix:
					break
		if match_name.is_empty():
			return false
		actions.append(match_name)
	actors[id] = model
	players[id] = player
	clips[id] = actions
	return true

func show_action(index: int) -> void:
	for id in players:
		var player: AnimationPlayer = players[id]
		var clip: String = clips[id][index]
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
		player.play(clip, 0.15)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_4:
			show_action(event.keycode - KEY_1)
		if event.keycode == KEY_V:
			camera.size = 46.0 if camera.size < 30 else 9.0
