extends Node
## Uses existing CC0 KayKit clips and built-in Godot RetargetModifier3D.
## Only rotations are transferred: the realistic guard retains its own bone lengths and scale.
const SOURCE := preload("res://assets/kaykit/Knight.glb")
const MAP := {
	"hips":"Hips", "spine":"Spine02", "chest":"Spine",
	"head":"Head", "upperarm.l":"LeftArm", "lowerarm.l":"LeftForeArm",
	"hand.l":"LeftHand", "upperarm.r":"RightArm", "lowerarm.r":"RightForeArm",
	"hand.r":"RightHand", "upperleg.l":"LeftUpLeg", "lowerleg.l":"LeftLeg",
	"foot.l":"LeftFoot", "toes.l":"LeftToeBase", "upperleg.r":"RightUpLeg",
	"lowerleg.r":"RightLeg", "foot.r":"RightFoot", "toes.r":"RightToeBase",
}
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
	# The source is animation data only; never show the stylized model.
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
		source.set_bone_name(s,MAP[key])
		profile.set_bone_name(index,MAP[key])
		index += 1
	# Copy and rewrite only the existing locomotion clips. Never mutate the imported library.
	var lib := AnimationLibrary.new()
	for name in ["Idle","Walking_A","Running_A"]:
		var anim := player.get_animation(name).duplicate(true) as Animation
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
