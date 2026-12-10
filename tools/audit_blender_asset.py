"""Run with Blender --background <saved blend> --python this_file; no scene is saved."""
import bpy
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
report = {'source': bpy.data.filepath, 'collections': [], 'armatures': [], 'actions': []}
for collection in bpy.data.collections:
    meshes = [o for o in collection.all_objects if o.type == 'MESH']
    if not meshes:
        continue
    triangles = 0
    for obj in meshes:
        obj.data.calc_loop_triangles()
        triangles += len(obj.data.loop_triangles)
    report['collections'].append({'name': collection.name, 'meshes': len(meshes), 'triangles': triangles})
for obj in bpy.data.objects:
    if obj.type == 'ARMATURE':
        report['armatures'].append({'name': obj.name, 'bones': len(obj.data.bones)})
report['actions'] = [a.name for a in bpy.data.actions]
output = root / 'build/blender-asset-audit.json'
output.parent.mkdir(exist_ok=True)
output.write_text(json.dumps(report, indent=2), encoding='utf-8')
print(json.dumps(report, indent=2))
