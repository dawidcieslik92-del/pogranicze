extends SceneTree
const Motion = preload("res://scripts/guard_locomotion.gd")
func _initialize(): call_deferred("run")
func run():
	var holder:=Node3D.new()
	root.add_child(holder)
	var actor:=load("res://assets/realistic/guard.glb").instantiate() as Node3D
	holder.add_child(actor)
	var motion:=Motion.new()
	holder.add_child(motion)
	if not motion.setup(actor):
		quit(1)
		return
	var checks := 0
	if motion.player.has_animation("Idle") and motion.player.has_animation("Walking_A") and motion.player.has_animation("Running_A"): checks+=1
	if motion.source.find_children("*","MeshInstance3D",true,false).size()==1: checks+=1 # target guard only
	var leg:=motion.target.find_bone("LeftUpLeg")
	var original_scale:=motion.target.get_bone_pose_scale(leg)
	var original_position:=motion.target.get_bone_pose_position(leg)
	motion.set_moving(2.4)
	await create_timer(0.13).timeout
	if motion.clip=="Walking_A": checks+=1
	var before:=motion.target.get_bone_pose_rotation(leg)
	await create_timer(0.35).timeout
	var now:=motion.target.get_bone_pose_rotation(leg)
	if before.angle_to(now)>0.05: checks+=1
	if motion.target.get_bone_pose_scale(leg).is_equal_approx(original_scale): checks+=1
	if motion.target.get_bone_pose_position(leg).is_equal_approx(original_position): checks+=1
	motion.set_moving(4.0)
	if motion.clip=="Running_A": checks+=1
	motion.set_moving(0.0)
	if motion.clip=="Idle": checks+=1
	print("Retarget checks: ",checks,"/8; leg rotation difference ",before.angle_to(now))
	quit(0 if checks==8 else 1)
