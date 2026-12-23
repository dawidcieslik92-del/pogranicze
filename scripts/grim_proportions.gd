extends SkeletonModifier3D
# Skeleton pose modifier runs after the imported AnimationPlayer.
@export var head_scale: float = 0.78
func _process_modification() -> void:
	var skeleton = get_skeleton()
	if skeleton == null: return
	var index = skeleton.find_bone("head")
	if index < 0: index = skeleton.find_bone("Head")
	if index >= 0:
		# Keep the original joint location and all authored animation rotations.
		skeleton.set_bone_pose_scale(index, Vector3.ONE*head_scale)
