"""Run with Blender --background --factory-startup --python this_file.

Reads source without modifying original. Exports only the assembled Creepy Coupe
and audits FBX round-trip geometry. Original Blender and exported assets stay untouched.
"""
import bpy
import json
import math
from pathlib import Path
from mathutils import Vector, Matrix

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'build' / 'assets'
OUT.mkdir(parents=True, exist_ok=True)

blend_file = ROOT / 'CreepyCoupe_GruesomeTwosome.blend'
bpy.ops.wm.open_mainfile(filepath=str(blend_file))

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

source = bpy.data.collections.get('CREEPY_COUPE_PRODUCTION')
assert source and len(source.all_objects) > 0, "No source objects found in CREEPY_COUPE_PRODUCTION"

depsgraph = bpy.context.evaluated_depsgraph_get()
copies = []
for obj in source.all_objects:
    if obj.type not in {'MESH', 'FONT', 'CURVE'}:
        continue
    evaluated = obj.evaluated_get(depsgraph)
    mesh = bpy.data.meshes.new_from_object(evaluated, depsgraph=depsgraph)
    mesh.transform(obj.matrix_world)
    copy = bpy.data.objects.new(obj.name + '_Export', mesh)
    # copy materials
    for m in obj.data.materials:
        copy.data.materials.append(m)
    copies.append(copy)

for obj in list(bpy.data.objects):
    if obj not in copies:
        bpy.data.objects.remove(obj, do_unlink=True)

for collection in list(bpy.data.collections):
    bpy.data.collections.remove(collection)

collection = bpy.data.collections.new('CreepyCoupeVisual')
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
offset = Vector((-(low.x + high.x) / 2, -(low.y + high.y) / 2, -low.z))
for obj in copies:
    obj.data.transform(Matrix.Translation(offset))
    obj.data.calc_loop_triangles()

low, high = bounds(copies)
part_audit = [{'name': o.name, 'vertices': len(o.data.vertices), 'triangles': len(o.data.loop_triangles),
               'materials': [m.name for m in o.data.materials if m]} for o in copies]

audit = {
    'source': 'CreepyCoupe_GruesomeTwosome.blend',
    'collection': 'CREEPY_COUPE_PRODUCTION',
    'source_axes': {'forward': '+Y', 'up': '+Z'},
    'fbx_axes': {'forward': '-Z', 'up': '+Y'},
    'origin': 'horizontal bounds center at ground plane',
    'dimensions_blender_units': list(high - low),
    'bounds_min': list(low),
    'bounds_max': list(high),
    'parts': part_audit,
    'triangles': sum(p['triangles'] for p in part_audit),
    'mesh_count': len(copies),
    'notes': [
        'Production vehicle asset: The Creepy Coupe & The Gruesome Twosome.',
        'FBX specifies Y up / -Z forward; inspect import orientation in Roblox before use.',
        'Scale to the gameplay chassis after import; these are Blender units, not a verified Roblox stud scale.'
    ]
}

bpy.context.scene.unit_settings.system = 'NONE'
bpy.context.scene.unit_settings.scale_length = 1.0
bpy.ops.object.select_all(action='DESELECT')
for obj in copies:
    obj.select_set(True)
bpy.context.view_layer.objects.active = copies[0]

fbx = OUT / 'RR_CreepyCoupe_GameReady.fbx'
bpy.ops.export_scene.fbx(
    filepath=str(fbx),
    use_selection=True,
    object_types={'MESH'},
    axis_forward='-Z',
    axis_up='Y',
    bake_anim=False,
    use_mesh_modifiers=False,
    add_leaf_bones=False,
    apply_unit_scale=True,
    mesh_smooth_type='FACE'
)

glb = OUT / 'RR_CreepyCoupe_GameReady.glb'
bpy.ops.export_scene.gltf(
    filepath=str(glb),
    export_format='GLB',
    use_selection=True,
    export_yup=True
)

# Test roundtrip
originals = set(bpy.data.objects)
bpy.ops.import_scene.fbx(filepath=str(fbx))
reimported = [o for o in bpy.data.objects if o not in originals and o.type == 'MESH']
import_low, import_high = bounds(reimported)
for obj in reimported:
    obj.data.calc_loop_triangles()

audit['roundtrip'] = {
    'mesh_count': len(reimported),
    'triangles': sum(len(o.data.loop_triangles) for o in reimported),
    'dimensions': list(import_high - import_low),
    'max_bound_error': max(abs(a - b) for a, b in zip(list(low) + list(high), list(import_low) + list(import_high)))
}

assert audit['roundtrip']['mesh_count'] == audit['mesh_count'], f"Mesh count mismatch: {audit['roundtrip']['mesh_count']} != {audit['mesh_count']}"
assert audit['roundtrip']['triangles'] == audit['triangles'], f"Triangle count mismatch: {audit['roundtrip']['triangles']} != {audit['triangles']}"
assert audit['roundtrip']['max_bound_error'] < 0.001, f"Max bound error too high: {audit['roundtrip']['max_bound_error']}"

for obj in list(bpy.data.objects):
    if obj not in originals:
        bpy.data.objects.remove(obj, do_unlink=True)

# Write audit json
(OUT / 'RR_CreepyCoupe_Audit.json').write_text(json.dumps(audit, indent=2), encoding='utf-8')
print('CREEPY_COUPE_AUDIT:' + json.dumps({k: v for k, v in audit.items() if k != 'parts'}))
