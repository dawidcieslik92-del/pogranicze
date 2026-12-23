extends SceneTree
const Motion = preload("res://scripts/net/frontier_remote_motion.gd")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	failures += int(not ok)
	print(("PASS " if ok else "FAIL ")+label)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var actor := Node3D.new()
	root.add_child(actor)
	var motion = Motion.new()
	actor.add_child(motion)
	motion.set_process(false)
	motion.push_sample(Vector3(1,2,3))
	check(actor.position.is_equal_approx(Vector3(1,2,3)),"first remote sample snaps")
	motion.push_sample(Vector3(3,4,5))
	var now := Time.get_ticks_msec()
	motion._times[0] = now-150
	motion._times[1] = now-50
	motion._process(0)
	check(actor.position.distance_to(Vector3(2,3,4))<0.1,"3D interpolation at midpoint")
	motion.push_sample(Vector3(30,0,20))
	check(actor.position.is_equal_approx(Vector3(30,0,20)) and motion._times.size()==1,"teleport resets buffer")
	motion.play_motion(Vector3(30,0,20),Vector3(32,0,20),100)
	motion._override_start_ms=Time.get_ticks_msec()-50
	motion._override_end_ms=motion._override_start_ms+100
	motion._process(0)
	check(actor.position.distance_to(Vector3(31,0,20))<0.1,"scripted remote dash playback")
	motion._override_end_ms=Time.get_ticks_msec()-1
	motion._process(0)
	check(actor.position.is_equal_approx(Vector3(32,0,20)),"dash handoff snaps to landing")
	print("Remote motion: ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
