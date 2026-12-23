extends Node
## Uses existing CC0 Quaternius Universal Animation Library clips and built-in Godot RetargetModifier3D.
## Only rotations are transferred: the realistic guard retains its own bone lengths and scale.
const SOURCE := preload("res://assets/animation/ual_locomotion.scn")
const MAP := {
	"pelvis":"Hips", "spine_01":"Spine02", "spine_02":"Spine01", "spine_03":"Spine",
	"neck_01":"neck", "Head":"Head", "clavicle_l":"LeftShoulder", "clavicle_r":"RightShoulder",
	"upperarm_l":"LeftArm", "lowerarm_l":"LeftForeArm", "hand_l":"LeftHand",
	"upperarm_r":"RightArm", "lowerarm_r":"RightForeArm", "hand_r":"RightHand",
	"thigh_l":"LeftUpLeg", "calf_l":"LeftLeg", "foot_l":"LeftFoot", "ball_l":"LeftToeBase",
	"thigh_r":"RightUpLeg", "calf_r":"RightLeg", "foot_r":"RightFoot", "ball_r":"RightToeBase",
}
const CLIPS := {"Idle":"Idle","Walking_A":"Walk","Walking_B":"Walk_Formal","Running_A":"Jog_Fwd","Running_B":"Sprint"}
var player: AnimationPlayer
var target: Skeleton3D
var source: Skeleton3D
var modifier: RetargetModifier3D
var clip := ""

func setup(actor: Node3D) -> bool:
	target = actor.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	var original_player := actor.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	original_player.stop()
	target.reset_bone_poses()
	# The source is animation data only; donor has no visible mesh.
	var donor := SOURCE.instantiate() as Node3D
	add_child(donor)
	source = donor.find_children("*","Skeleton3D",true,false)[0] as Skeleton3D
	player = donor.find_children("*","AnimationPlayer",true,false)[0] as AnimationPlayer
	player.stop()
	for mesh in donor.find_children("*","MeshInstance3D",true,false):
		mesh.free()
	var profile := SkeletonProfile.new()
	profile.bone_size = MAP.size()
	var index := 0
	for key in MAP:
		var s := source.find_bone(key)
		var t := target.find_bone(MAP[key])
		if s < 0 or t < 0:
			push_error("Missing mapped bone: "+key)
			return false
		if key != MAP[key]: source.set_bone_name(s,MAP[key])
		profile.set_bone_name(index,MAP[key])
		index += 1
	# Copy and rewrite only the existing locomotion clips. Never mutate the imported library.
	var lib := AnimationLibrary.new()
	for name in CLIPS:
		var anim := player.get_animation(CLIPS[name]).duplicate(true) as Animation
		anim.loop_mode = Animation.LOOP_LINEAR
		for i in range(anim.get_track_count()-1,-1,-1):
			var path := anim.track_get_path(i)
			if anim.track_get_type(i) != Animation.TYPE_ROTATION_3D or path.get_subname_count()!=1:
				anim.remove_track(i)
				continue
			var key := String(path.get_subname(0))
			if not MAP.has(key):
				anim.remove_track(i)
				continue
			anim.track_set_path(i,NodePath(String(path.get_concatenated_names())+":"+MAP[key]))
		lib.add_animation(name,anim)
	for name in player.get_animation_library_list():
		player.remove_animation_library(name)
	player.add_animation_library("",lib)
	modifier = RetargetModifier3D.new()
	modifier.profile = profile
	modifier.enable = RetargetModifier3D.TRANSFORM_FLAG_ROTATION
	modifier.copy_bone_skin_scale = false
	source.add_child(modifier)
	target.reparent(modifier,true)
	play("Idle")
	return true

func play(name: String) -> void:
	if name == clip: return
	clip = name
	player.play(name,0.12)

func set_moving(speed: float) -> void:
	play("Running_A" if speed > 3.0 else ("Walking_A" if speed > 0.05 else "Idle"))
