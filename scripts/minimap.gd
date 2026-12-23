extends Control
var world: Node3D
var full_map := false
const HALF = 32.0
const LOCAL = 10.0
func span() -> float: return HALF if full_map else LOCAL
func center() -> Vector2: return Vector2.ZERO if full_map else Vector2(world.player.position.x,world.player.position.z)
func point(p: Vector3) -> Vector2:
	return (Vector2(p.x,p.z)-center())/(2*span())*minf(size.x,size.y)+size/2
func scale_map() -> float: return minf(size.x,size.y)/(2*span())
func _ready() -> void: clip_contents=true
func _process(_delta: float) -> void: queue_redraw()
func terrain_rect(origin: Vector3, extent: Vector2, c: Color) -> void:
	draw_rect(Rect2(point(origin),extent*scale_map()),c)
func _gui_input(event: InputEvent) -> void:
	if full_map and event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var p = (event.position-size/2)/scale_map()+center()
		world.waypoint=Vector3(clampf(p.x,-30,30),0,clampf(p.y,-30,30))
		accept_event()
func _draw() -> void:
	if not is_instance_valid(world) or not is_instance_valid(world.player): return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101614"))
	terrain_rect(Vector3(-32,0,-32),Vector2(64,64),Color("#35443a"))
	terrain_rect(Vector3(-17.5,0,-10),Vector2(17,18),Color("#77715e"))
	terrain_rect(Vector3(-0.55,0,-32),Vector2(3.1,54),Color("#426c72"))
	draw_line(point(Vector3(-13,0,0)),point(Vector3(15,0,0)),Color("#c1b19b"),3.8*scale_map())
	draw_line(point(Vector3(15,0,0)),point(Vector3(15,0,-14)),Color("#b09e83"),4*scale_map())
	for b in world.blocks:
		draw_circle(point(Vector3(b.x,0,b.z)),maxf(1,b.y*scale_map()),Color("#202d26"))
	for z in range(32):
		for x in range(32):
			if not world.explored.has(z*32+x):
				var at = point(Vector3(-32+x*2,0,-32+z*2))
				var r = Rect2(at,Vector2.ONE*(2*scale_map()+0.5))
				if r.intersects(Rect2(Vector2.ZERO,size)): draw_rect(r,Color("#111916"))
	for e in world.enemies:
		if e.visible and world.is_explored(e.position) and e.position.distance_to(world.player.position)<13:
			draw_circle(point(e.position),4 if e.get_meta("boss") else 2.5,Color("#dd7965"))
	for r in world.resources:
		if r.visible and world.is_explored(r.position): draw_circle(point(r.position),2.5,Color("#b4b17a"))
	for p in [world.smith_pos,world.merchant_pos,world.portal_pos]:
		if world.is_explored(p): draw_circle(point(p),4,Color("#d0ae70"))
	if world.waypoint != Vector3.INF:
		var marker=point(world.waypoint)
		draw_arc(marker,7,0,TAU,24,Color("#efc76f"),2,true)
		draw_line(marker-Vector2(10,0),marker+Vector2(10,0),Color("#efc76f"),1.5)
	var at=point(world.player.position)
	var facing=Vector2(sin(world.player.rotation.y),cos(world.player.rotation.y))
	draw_colored_polygon(PackedVector2Array([at+facing*8,at+facing.rotated(2.5)*6,at+facing.rotated(-2.5)*6]),Color("#fff0bb"))
	draw_arc(at,9,0,TAU,24,Color("#bdb69b"),1,true)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#9a8562"),false,1)
