extends SceneTree
## Build small CC0 animation-only donor from the verified Quaternius GLB.
const CLIPS := ["Idle","Walk","Walk_Formal","Jog_Fwd","Sprint"]
const BONES := [
	"pelvis","spine_01","spine_02","spine_03","neck_01","Head","clavicle_l","clavicle_r",
	"upperarm_l","lowerarm_l","hand_l","upperarm_r","lowerarm_r","hand_r",
	"thigh_l","calf_l","foot_l","ball_l","thigh_r","calf_r","foot_r","ball_r",
]
func _initialize(): call_deferred("run")
func run():
	var source := load("res://assets/animation/UAL1_Standard.glb") as PackedScene
	if source == null:
		quit(1)
		return
	var donor := source.instantiate() as Node3D
	for m in donor.find_children("*","MeshInstance3D",true,false):
		m.free()
	var player := donor.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	var library := AnimationLibrary.new()
	for name in CLIPS:
		if not player.has_animation(name):
			push_error("Missing clip "+name)
			donor.free()
			quit(1)
			return
		var anim := player.get_animation(name).duplicate(true) as Animation
		anim.loop_mode = Animation.LOOP_LINEAR
		for i in range(anim.get_track_count()-1,-1,-1):
			var path := anim.track_get_path(i)
			if anim.track_get_type(i) != Animation.TYPE_ROTATION_3D or path.get_subname_count()!=1 or String(path.get_subname(0)) not in BONES:
				anim.remove_track(i)
		library.add_animation(name,anim)
	for name in player.get_animation_library_list():
		player.remove_animation_library(name)
	player.add_animation_library("",library)
	var output := PackedScene.new()
	var result := output.pack(donor)
	if result == OK:
		result = ResourceSaver.save(output,"res://assets/animation/ual_locomotion.scn",ResourceSaver.FLAG_COMPRESS)
	donor.free()
	print("Animation donor export code: ",result)
	quit(0 if result == OK else 1)
