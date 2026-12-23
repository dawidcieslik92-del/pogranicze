extends SceneTree
const Motion = preload("res://scripts/guard_locomotion.gd")
func _initialize(): call_deferred("run")
func run():
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://visual-output"))
	FileAccess.open("res://visual-output/.gdignore",FileAccess.WRITE).close()
	var world:=Node3D.new()
	root.add_child(world)
	root.size=Vector2i(640,640)
	var camera:=Camera3D.new()
	world.add_child(camera)
	camera.position=Vector3(3,2.4,5)
	camera.look_at(Vector3(0,0.9,0))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=2.7
	camera.current=true
	var light:=DirectionalLight3D.new()
	world.add_child(light)
	light.rotation_degrees=Vector3(-35,-25,0)
	light.light_energy=1.4
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#333d3f")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color.WHITE
	env.environment.ambient_light_energy=0.65
	world.add_child(env)
	var actor:=load("res://assets/realistic/guard.glb").instantiate() as Node3D
	world.add_child(actor)
	var motion:=Motion.new()
	world.add_child(motion)
	if not motion.setup(actor):
		quit(1)
		return
	var checks := 0
	for entry in [["Walking_A","walk"],["Running_A","jog"]]:
		motion.play(entry[0])
		# Let the clip reach its first pose and then capture two separated phases.
		await create_timer(0.25).timeout
		motion.player.pause()
		await RenderingServer.frame_post_draw
		var a:=root.get_texture().get_image()
		if a.save_png("res://visual-output/ual-guard-"+entry[1]+"-a.png")==OK: checks+=1
		motion.player.play()
		await create_timer(0.28).timeout
		motion.player.pause()
		await RenderingServer.frame_post_draw
		var b:=root.get_texture().get_image()
		if b.save_png("res://visual-output/ual-guard-"+entry[1]+"-b.png")==OK: checks+=1
		if a.get_data()!=b.get_data(): checks+=1
	print("Locomotion render checks: ",checks,"/6")
	quit(0 if checks==6 else 1)
