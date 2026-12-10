"""Run with Blender --background --factory-startup --python this_file.

Reads source without saving it. Exports only the assembled redesign and audits
FBX round-trip geometry. Original Blender and exported assets stay untouched.
"""
import bpy
import json
import math
from pathlib import Path
from mathutils import Vector, Matrix

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'build' / 'assets'
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(ROOT / 'SlagBrothers_BoulderMobile.blend'))
for c in bpy.data.collections:
    c.hide_viewport = False
    c.hide_render = False
def enable_layer(layer):
    layer.exclude = False
    layer.hide_viewport = False
    for child in layer.children:
        enable_layer(child)
enable_layer(bpy.context.view_layer.layer_collection)
bpy.context.scene.frame_set(1)
bpy.context.view_layer.update()
source = bpy.data.collections.get('STAGE2_SlugBrothers_Production') or bpy.data.collections.get('RR_REDESIGN_ASSEMBLED')
assert source and len(source.all_objects) > 0, "No source objects found in STAGE2 or RR_REDESIGN_ASSEMBLED"
depsgraph = bpy.context.evaluated_depsgraph_get()
copies = []
for obj in source.all_objects:
    if obj.type not in {'MESH', 'FONT', 'CURVE'}:
        continue
    evaluated = obj.evaluated_get(depsgraph)
    mesh = bpy.data.meshes.new_from_object(evaluated, depsgraph=depsgraph)
    mesh.transform(obj.matrix_world)
    copy = bpy.data.objects.new(obj.name + '_Export', mesh)
    copies.append(copy)
for obj in list(bpy.data.objects):
    if obj not in copies:
        bpy.data.objects.remove(obj, do_unlink=True)
for collection in list(bpy.data.collections):
    bpy.data.collections.remove(collection)
collection = bpy.data.collections.new('BoulderMobileVisual')
bpy.context.scene.collection.children.link(collection)
for obj in copies:
    collection.objects.link(obj)
    obj.name = obj.name.removesuffix('_Export')

def bounds(objects):
    vertices = [obj.matrix_world @ vertex.co for obj in objects for vertex in obj.data.vertices]
    low = Vector(tuple(min(v[i] for v in vertices) for i in range(3)))
    high = Vector(tuple(max(v[i] for v in vertices) for i in range(3)))
    return low, high

low, high = bounds(copies)
offset = Vector((-(low.x+high.x)/2, -(low.y+high.y)/2, -low.z))
for obj in copies:
    obj.data.transform(Matrix.Translation(offset))
    obj.data.calc_loop_triangles()
low, high = bounds(copies)
part_audit = [{'name':o.name, 'vertices':len(o.data.vertices), 'triangles':len(o.data.loop_triangles),
               'materials':[m.name for m in o.data.materials if m]} for o in copies]
audit = {'source':'SlagBrothers_BoulderMobile.blend', 'collection':'RR_REDESIGN_ASSEMBLED',
         'source_axes':{'forward':'+Y','up':'+Z'}, 'fbx_axes':{'forward':'-Z','up':'+Y'},
         'origin':'horizontal bounds center at ground plane', 'dimensions_blender_units':list(high-low),
         'bounds_min':list(low),'bounds_max':list(high), 'parts':part_audit,
         'triangles':sum(p['triangles'] for p in part_audit), 'mesh_count':len(copies),
         'notes':['Static visual assembly with baked evaluated geometry; no rig or animation.',
                  'FBX specifies Y up / -Z forward; inspect import orientation in Roblox before use.',
                  'Scale to the gameplay chassis after import; these are Blender units, not a verified Roblox stud scale.']}
bpy.context.scene.unit_settings.system = 'NONE'
bpy.context.scene.unit_settings.scale_length = 1.0
bpy.ops.object.select_all(action='DESELECT')
for obj in copies:
    obj.select_set(True)
bpy.context.view_layer.objects.active = copies[0]
fbx = OUT / 'RR_BoulderRacer_GameReady.fbx'
bpy.ops.export_scene.fbx(filepath=str(fbx), use_selection=True, object_types={'MESH'},
                         axis_forward='-Z', axis_up='Y', bake_anim=False, use_mesh_modifiers=False,
                         add_leaf_bones=False, apply_unit_scale=True, mesh_smooth_type='FACE')
bpy.ops.export_scene.gltf(filepath=str(OUT / 'RR_BoulderRacer_GameReady.glb'),
                          export_format='GLB', use_selection=True, export_yup=True)
originals = set(bpy.data.objects)
bpy.ops.import_scene.fbx(filepath=str(fbx))
reimported = [o for o in bpy.data.objects if o not in originals and o.type=='MESH']
import_low, import_high = bounds(reimported)
for obj in reimported:
    obj.data.calc_loop_triangles()
audit['roundtrip'] = {'mesh_count':len(reimported),
                      'triangles':sum(len(o.data.loop_triangles) for o in reimported),
                      'dimensions':list(import_high-import_low),
                      'max_bound_error':max(abs(a-b) for a,b in zip(list(low)+list(high),list(import_low)+list(import_high)))}
assert audit['roundtrip']['mesh_count'] == audit['mesh_count']
assert audit['roundtrip']['triangles'] == audit['triangles']
assert audit['roundtrip']['max_bound_error'] < 0.0001
for obj in list(bpy.data.objects):
    if obj not in originals:
        bpy.data.objects.remove(obj, do_unlink=True)

def material(name, color, roughness=0.7):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color,1)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get('Principled BSDF')
    bsdf.inputs['Base Color'].default_value = (*color,1)
    bsdf.inputs['Roughness'].default_value = roughness
    return mat

bpy.ops.mesh.primitive_plane_add(size=200, location=(0,0,-0.035))
bpy.context.object.name='PreviewGround'
bpy.context.object.data.materials.append(material('PreviewGround',(0.027,0.045,0.052)))
target=Vector((0,0,1.03))
bpy.ops.object.camera_add(location=(4.5,6.5,3.9))
camera=bpy.context.object
camera.rotation_euler=(target-camera.location).to_track_quat('-Z','Y').to_euler()
camera.data.type='ORTHO'
camera.data.ortho_scale=5.2
bpy.context.scene.camera=camera
for name, location, energy, size, color in [
    ('Key', (0,3,6), 1100, 5, (1,0.84,0.68)),
    ('Fill', (-4,2,3), 700, 4, (0.65,0.83,1)),
    ('Rim', (2,-4,4), 1500, 3, (0.48,0.86,1))]:
    bpy.ops.object.light_add(type='AREA', location=location)
    lamp=bpy.context.object
    lamp.name=name
    lamp.data.energy=energy
    lamp.data.shape='DISK'
    lamp.data.size=size
    lamp.data.color=color
    lamp.rotation_euler=(target-lamp.location).to_track_quat('-Z','Y').to_euler()
scene=bpy.context.scene
scene.world=bpy.data.worlds.new('PreviewWorld')
scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs['Color'].default_value=(0.08,0.10,0.13,1)
scene.world.node_tree.nodes['Background'].inputs['Strength'].default_value=0.4
scene.render.engine='CYCLES'
scene.cycles.samples=40
scene.cycles.use_denoising=True
scene.render.resolution_x=1400
scene.render.resolution_y=1100
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.filepath=str(OUT/'RR_BoulderRacer_Preview.png')
scene.view_settings.view_transform='AgX'
(OUT/'RR_BoulderRacer_Audit.json').write_text(json.dumps(audit,indent=2),encoding='utf-8')
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'RR_BoulderRacer_Preview.blend'))
bpy.ops.render.render(write_still=True)
print('ASSET_AUDIT:'+json.dumps({k:v for k,v in audit.items() if k!='parts'}))

