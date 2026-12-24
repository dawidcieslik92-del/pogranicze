extends "res://scripts/cast_lab.gd"

const CENTER := Vector3(0, 1.8, -0.55)
const OFFSET := Vector3(22, 38, 46)
const VIEW := 11.8
const STANDS := {
	"Knight": [0.2, 1.4, 195.0], "Wolf": [-1.4, 1.95, 78.0],
	"Horse": [3.4, 0.3, -48.0], "Bat": [-1.85, 0.35, 25.0]
}
var pieces := []
var missing := {}

func _ready() -> void:
	super._ready()
	if players.size() != 4:
		return
	camera.position = CENTER + OFFSET
	camera.look_at(CENTER)
	camera.size = VIEW
	for id in actors:
		var model: Node3D = actors[id]
		var stand: Array = STANDS[id]
		model.rotation.y = deg_to_rad(stand[2])
		var box := bounds(model)
		model.position += Vector3(stand[0] - box.get_center().x, 0.025, stand[1] - box.get_center().z)
	for i in range(-5, 6):
		for j in range(-5, 5):
			if abs(i) < 4 or abs(j) < 2:
				piece("Floor_UnevenBrick", Vector3(i*2,0,j*2), posmod(i*7+j,4)*90)
	house(Vector3(-4.25,0,-6), 2)
	house(Vector3(4.25,0,-6), 1)
	house(Vector3(-10.1,0,2.5), 1, 90)
	piece("Prop_Wagon",Vector3(6.5,0.02,-0.4),-55)
	for p in [Vector3(-5.8,0.02,-1.7),Vector3(-6.1,0.02,-0.5),Vector3(-5.8,1.08,-1.7),Vector3(6.8,0.02,1.4)]:
		piece("Prop_Crate", p, p.y * 19)
	available = missing.is_empty()

func piece(id: String, p: Vector3, yaw := 0.0) -> void:
	var path := "res://assets/market/" + id + ".gltf"
	if not ResourceLoader.exists(path):
		if not missing.has(id):
			push_error("Missing kit module: " + id)
		missing[id] = true
		return
	var item: Node3D = load(path).instantiate()
	add_child(item)
	item.position = p
	item.rotation_degrees.y = yaw
	pieces.append([id,p.x,p.y,p.z,yaw])

func house(origin: Vector3, levels: int, facing := 0.0) -> void:
	var base := Basis(Vector3.UP,deg_to_rad(facing))
	for level in levels:
		for side in 4:
			var yaw := facing + side * 90
			var axis := Basis(Vector3.UP,deg_to_rad(yaw))
			for col in [-2,0,2]:
				var p := origin + axis * Vector3(col,3*level,3)
				if side == 0 and col == 0 and level == 0:
					piece("Wall_Plaster_Door_Round",p,yaw)
					piece("Door_1_Round",p+axis*Vector3(-0.5,0,-0.1),yaw)
				elif (side == 0 and col != 0) or (side != 0 and col == 0):
					piece("Wall_Plaster_Window_Wide_Flat",p,yaw)
					piece("Window_Wide_Flat1",p,yaw)
					if side != 0:
						piece("WindowShutters_Wide_Flat_Open",p,yaw)
				else:
					piece("Wall_Plaster_WoodGrid" if level else "Wall_Plaster_Straight",p,yaw)
			piece("Corner_Exterior_Wood",origin+axis*Vector3(3,3*level,3),yaw)
	var top := origin + Vector3.UP*3*levels
	piece("Roof_RoundTiles_6x6",top,facing)
	piece("Roof_Front_Brick6",top+base*Vector3(0,0,3),facing)
	piece("Roof_Front_Brick6",top+base*Vector3(0,0,-3),facing+180)
	piece("Prop_Chimney",top+base*Vector3(1.7,1.7,-1.4),facing)
	piece("Prop_Vine5",origin+base*Vector3(2.85,2.1,3.1),facing)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			camera.size = maxf(6.0, camera.size - 1.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			camera.size = minf(32.0, camera.size + 1.0)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_V:
		camera.size = VIEW
	else:
		super._unhandled_input(event)
