"""Blender 4.3 offline preview from Godot's exported market layout."""
import bpy, json, math, sys
from pathlib import Path
from mathutils import Vector

layout, output, width, samples = sys.argv[sys.argv.index("--")+1:]
data = json.loads(Path(layout).read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = int(samples)
scene.cycles.max_bounces = 3
scene.render.image_settings.file_format = "JPEG"
scene.render.image_settings.quality = 94
scene.cycles.use_denoising = False
scene.render.resolution_x = int(width)
scene.render.resolution_y = int(width)*9//16
scene.render.filepath = output
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.world = bpy.data.worlds.new("Sky")
scene.world.color = (.5,.61,.8)
bpy.ops.object.light_add(type='SUN',rotation=(.55,.28,-.35))
sun = bpy.context.object.data
sun.energy = 3.8
sun.color = (1,.81,.56)
sun.angle = .12

def coord(p):
    return Vector((p[0],-p[2],p[1]))

def load(path):
    bpy.ops.import_scene.gltf(filepath=str(Path(path).resolve()))
    return list(bpy.context.selected_objects)

bpy.ops.object.camera_add(location=coord(data['camera']))
cam = scene.camera = bpy.context.object
cam.rotation_euler = (coord(data['target'])-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type = 'ORTHO'
cam.data.ortho_scale = data['view']*16/9
bpy.ops.mesh.primitive_plane_add(size=140, location=(0,0,-.013))
ground = bpy.data.materials.new('Grass')
ground.diffuse_color = (.16,.24,.085,1)
bpy.context.object.data.materials.append(ground)
templates = {}
for name,x,y,z,yaw in data['pieces']:
    if name not in templates:
        obj, = load('assets/market/'+name+'.gltf')
        templates[name] = obj
    else:
        obj = templates[name].copy()
        scene.collection.objects.link(obj)
    obj.location = coord((x,y,z))
    obj.rotation_euler.z = math.radians(yaw)

for name,(x,z,yaw) in data['stands'].items():
    old = set(bpy.data.actions)
    parts = load('assets/probe/'+name+'.glb')
    if name == 'Knight':
        for obj in parts:
            for slot in obj.material_slots:
                mat = slot.material
                if mat and mat.use_nodes:
                    for node in mat.node_tree.nodes:
                        if node.type == 'BSDF_PRINCIPLED':
                            alpha = node.inputs['Alpha']
                            for link in list(alpha.links):
                                mat.node_tree.links.remove(link)
                            alpha.default_value = 1.0
                elif mat:
                    mat.diffuse_color[3] = 1
    rig = next(o for o in parts if o.type=='ARMATURE')
    clip = 'Bat_Flying' if name=='Bat' else 'Idle'
    actions = sorted(set(bpy.data.actions)-old, key=lambda a: (len(a.name),a.name))
    rig.animation_data.action = next(a for a in actions if a.name.split('|')[-1].startswith(clip+'_'))
    scene.frame_set(7)
    holder = bpy.data.objects.new(name+'_stand',None)
    scene.collection.objects.link(holder)
    for o in parts:
        if o.parent is None:
            o.parent = holder
    bpy.context.view_layer.update()
    pts = [o.matrix_world @ Vector(v) for o in parts if o.type=='MESH' for v in o.bound_box]
    low,high = [Vector([fn(p[i] for p in pts) for i in range(3)]) for fn in (min,max)]
    height = dict(Knight=1.82,Horse=2.12,Wolf=.95,Bat=.48)[name]
    holder.scale *= height/(high.z-low.z)
    holder.rotation_euler.z = math.radians(yaw)
    bpy.context.view_layer.update()
    holder.location = coord((x,1.675 if name=='Bat' else .025,z)) - holder.matrix_world @ Vector(((low.x+high.x)/2,(low.y+high.y)/2,low.z))
scene.frame_set(7)
bpy.ops.render.render(write_still=True)
