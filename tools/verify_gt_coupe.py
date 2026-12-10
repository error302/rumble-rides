"""Blender factory-startup audit of exported geometry and wheel pivots."""
import bpy,json,math
from pathlib import Path
from mathutils import Vector
out=Path(__file__).resolve().parents[1]/'build/assets/gt-coupe'
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(out/'RR_GT_Coupe.glb'))
meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
triangles=0
for o in meshes:
    o.data.calc_loop_triangles();triangles+=len(o.data.loop_triangles)
    assert all(math.isfinite(c) for v in o.data.vertices for c in v.co),o.name
audit=json.loads((out/'audit.json').read_text())
assert triangles==audit['triangles'],(triangles,audit['triangles'])
assert len(meshes)==audit['mesh_count']
bpy.context.view_layer.update()
wheel_errors={}
for prefix in ['FrontLeft','FrontRight','RearLeft','RearRight']:
    wheel=bpy.data.objects[prefix+'_Tire'];pivot=bpy.data.objects[prefix+'_Pivot']
    err=(wheel.matrix_world.translation-pivot.matrix_world.translation).length
    assert err<.0001,(prefix,err)
    wheel_errors[prefix]=err
verts=[o.matrix_world@v.co for o in meshes for v in o.data.vertices]
dimensions=[max(v[i] for v in verts)-min(v[i] for v in verts) for i in range(3)]
assert 2<dimensions[0]<2.6 and 4.4<dimensions[1]<5.1 and 1.2<dimensions[2]<1.7,dimensions
result={'glb_meshes':len(meshes),'glb_triangles':triangles,'dimensions_metres':dimensions,
 'wheel_pivot_errors_metres':wheel_errors,'roblox_import_verified':False}
(out/'roundtrip-verification.json').write_text(json.dumps(result,indent=2))
print('ROUNDTRIP_PASS',json.dumps(result))
