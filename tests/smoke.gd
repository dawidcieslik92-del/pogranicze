extends SceneTree
const Progress = preload("res://scripts/progression.gd")
var failures: int
var checks: int
func check(condition: bool, label: String) -> void:
	checks += 1
	print(("PASS " if condition else "FAIL ")+label)
	if not condition: failures += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var s = Progress.new()
	s.grant_xp(72)
	check(s.level==2 and s.xp==22 and s.max_hp==112,"progression and rollover")
	check(not s.upgrade(),"insufficient material prevents upgrade")
	s.gold=60
	s.add_item("Ruda",2)
	s.add_item("Drewno",1)
	check(s.upgrade() and s.weapon_rank==1 and s.gold==35 and s.items["Ruda"]==0,"upgrade consumes exactly the price and materials")
	s.hp=5
	check(s.use_potion() and s.hp==50 and s.items["Mikstura"]==2,"potion")
	check(s.buy_potion() and s.gold==23,"buy")
	s.add_item("Skóra",1)
	check(s.sell_skin() and s.gold==30,"sell")
	var copy = Progress.new()
	copy.restore(s.snapshot())
	check(copy.snapshot()==s.snapshot(),"save data round trip")
	var world = load("res://scenes/world.tscn").instantiate()
	root.add_child(world)
	await process_frame
	check(world.enemies.size()==7 and world.resources.size()==6,"world initial content")
	check(world.camera.projection==Camera3D.PROJECTION_ORTHOGONAL,"orthographic camera")
	check(world.scene_models>100,"imported scenery instantiated")
	check(world.player.has_meta("animation"),"rigged protagonist loaded")
	var animator: AnimationPlayer = world.player.get_meta("animation")
	check(animator.has_animation("retarget/Idle_02"),"imported movement animations")
	check(world.enemies[0].has_meta("animation"),"rigged enemy loaded")
	check(world.icon_tex("broadsword")!=null and world.icon_tex("potion-ball")!=null,"skill icons imported")
	check(world.item_labels.size()==5,"inventory slots built")
	check(world.player.has_meta("realistic_rig"),"new humanoid rig loaded")
	check(world.player.has_meta("equipment"),"weapon attached to hand")
	check(world.explored.size()>0,"spawn area revealed")
	var initial_explored=world.explored.size()
	world.player.position=Vector3(24,0,24)
	world.reveal_map()
	check(world.explored.size()>initial_explored and world.is_explored(world.player.position),"exploration expands")
	check(world.minimap_canvas.point(world.player.position).is_equal_approx(world.minimap_canvas.size/2),"minimap centered on player")
	world.player.position=world.spawn_pos
	var m=InputEventKey.new()
	m.physical_keycode=KEY_M
	m.pressed=true
	world._unhandled_input(m)
	check(world.world_map.visible,"M opens world atlas")
	world._unhandled_input(m)
	check(not world.world_map.visible,"M closes atlas")
	check(world.grade_material!=null and world.grade_on,"dark grade initial state")
	world.toggle_grade()
	check(not world.grade_on and world.grade_material.get_shader_parameter("strength")==0.0,"grade can be disabled")
	world.toggle_grade()
	check(world.grade_on and world.grade_material.get_shader_parameter("strength")==1.0,"grade can be restored")
	check(ResourceLoader.exists("res://assets/textures/dark_grass.jpg") and ResourceLoader.exists("res://assets/textures/dark_paving.jpg"),"new terrain textures imported")
	check(world.player.position.distance_to(world.spawn_pos)<0.2,"initial spawn")
	var wolf = world.enemies[0]
	world.player.position = wolf.position+Vector3(0,0,1.3)
	world.target = world.player.position
	world.state.weapon_rank = 5
	world.state.level = 5
	world.attack(false)
	check(wolf.visible and not world.pending_attack.is_empty(),"attack has windup before damage")
	world.update_cast(0.35)
	check(not wolf.visible and world.state.kills==1 and world.state.items["Skóra"]==1,"combat defeat grants loot")
	world.update_enemy(wolf,13)
	check(wolf.visible and wolf.get_meta("hp")==45,"monster respawn")
	var res = world.resources[0]
	world.player.position = res.position
	world.target = world.player.position
	world.interact()
	check(res.visible and is_instance_valid(world.gather_node),"gathering has cast time")
	world.update_gather(3.1)
	check(not res.visible and world.state.items["Drewno"]==2,"resource gathering")
	world.player.position = world.smith_pos
	world.state.weapon_rank = 0
	world.state.gold = 100
	world.state.add_item("Ruda",2)
	world.upgrade_weapon()
	check(world.state.weapon_rank==1 and world.state.gold==75,"NPC upgrade integration")
	var old_rig=world.player.get_meta("realistic_rig")
	world.cycle_gear()
	check(world.gear_style==1 and world.player.get_meta("realistic_rig")!=old_rig,"equipping plate changes visible rig")
	world.cycle_gear()
	check(world.gear_style==0,"unequip armor returns to gambeson")
	world.player.position=world.merchant_pos
	world.trade(false)
	check(world.state.items["Skóra"]==0 and world.state.gold==82,"NPC trade integration")
	world.player.position=world.enemies[-1].position+Vector3(0,0,1.2)
	world.target=world.player.position
	world.enemies[-1].set_meta("hp",1)
	world.state.mana=60
	world.attack(true)
	world.update_cast(0.6)
	check(world.state.boss_kills==1 and world.state.items["Rdzeń"]==1,"boss and AoE skill")
	world.player.position=wolf.position+Vector3(0,0,1.3)
	world.start_enemy_attack(wolf)
	check(is_instance_valid(wolf.get_meta("telegraph")),"enemy attack has telegraph")
	var hp=world.state.hp
	world.dodge()
	world.update_enemy(wolf,1.0)
	check(world.state.hp==hp,"dodge avoids telegraphed damage")
	world.dodge_left=0
	world.start_enemy_attack(wolf)
	world.update_enemy(wolf,1.0)
	check(world.state.hp<hp,"standing in attack zone takes damage")
	world.save_game()
	check(FileAccess.file_exists(world.SAVE_PATH),"local persistent save")
	var saved=JSON.parse_string(FileAccess.get_file_as_string(world.SAVE_PATH))
	check(saved.explored.size()==world.explored.size() and saved.resource_mastery.Drewno==1,"map and gathering progression persisted")
	world.explored.clear()
	world.load_game()
	check(world.explored.size()==saved.explored.size(),"exploration loaded from save")
	world.queue_free()
	await process_frame
	print("RESULT: %d / %d checks passed" % [checks-failures,checks])
	quit(1 if failures>0 else 0)
