extends SkeletonModifier3D
var actor: Node3D
var time := 0.0
var prev := ""
func turn_bone(sk: Skeleton3D, name: String, axis: Vector3, angle: float) -> void:
	var idx=sk.find_bone(name)
	if idx<0: return
	var pose=sk.get_bone_global_pose(idx)
	var parent=sk.get_bone_parent(idx)
	var parent_basis=sk.get_bone_global_pose(parent).basis.orthonormalized() if parent>=0 else Basis.IDENTITY
	var q=Quaternion(parent_basis.inverse()*axis,angle)
	sk.set_bone_pose_rotation(idx,q*sk.get_bone_pose_rotation(idx))
func _process_modification() -> void:
	var sk=get_skeleton()
	if sk==null or not is_instance_valid(actor): return
	var mode=str(actor.get_meta("motion","Idle"))
	if mode!=prev:
		time=0.0
		prev=mode
	time+=get_process_delta_time()
	if mode=="Running_A":
		var a=sin(time*12.0)
		turn_bone(sk,"LeftUpLeg",Vector3.RIGHT,a*0.52)
		turn_bone(sk,"RightUpLeg",Vector3.RIGHT,-a*0.52)
		turn_bone(sk,"LeftLeg",Vector3.RIGHT,maxf(0,-a)*0.7)
		turn_bone(sk,"RightLeg",Vector3.RIGHT,maxf(0,a)*0.7)
		turn_bone(sk,"LeftArm",Vector3.RIGHT,-a*0.38)
		turn_bone(sk,"RightArm",Vector3.RIGHT,a*0.38)
	elif "Attack" in mode:
		var t=clampf(time/(0.85 if "Spin" in mode else 0.65),0,1)
		var a=sin(t*PI)
		var sign_v=-1.0 if "Reverse" in mode else 1.0
		turn_bone(sk,"Spine",Vector3.UP,-sin(t*TAU)*0.46*sign_v)
		turn_bone(sk,"RightArm",Vector3.RIGHT,-a*1.35)
		turn_bone(sk,"RightArm",Vector3.FORWARD,-sin(t*TAU)*0.65*sign_v)
		if "Chop" in mode: turn_bone(sk,"RightArm",Vector3.RIGHT,-a*0.45)
		turn_bone(sk,"RightForeArm",Vector3.RIGHT,-a*0.68)
		turn_bone(sk,"LeftUpLeg",Vector3.RIGHT,-a*0.18)
		turn_bone(sk,"RightUpLeg",Vector3.RIGHT,a*0.18)
	elif mode=="Hit_A":
		turn_bone(sk,"Spine",Vector3.RIGHT,sin(clampf(time/0.28,0,1)*PI)*0.25)
	elif mode=="Dodge":
		var a=sin(clampf(time/0.32,0,1)*PI)
		turn_bone(sk,"Spine",Vector3.RIGHT,a*0.45)
		turn_bone(sk,"LeftUpLeg",Vector3.RIGHT,-a*0.40)
		turn_bone(sk,"RightLeg",Vector3.RIGHT,a*0.45)
