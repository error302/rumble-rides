import bpy,json,math
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
out=ROOT/'build/assets/concept-fleet'
expected=json.loads((out/'audit.json').read_text())
results=[]
for item in expected:
 scene=bpy.data.scenes.new(item['name']+' Asset');bpy.context.window.scene=scene
 bpy.ops.import_scene.gltf(filepath=str(out/(item['name']+'.glb')))
 meshes=[o for o in scene.objects if o.type=='MESH']
 tris=0
 for o in meshes:
  o.data.calc_loop_triangles();tris+=len(o.data.loop_triangles)
  assert all(math.isfinite(c) for v in o.data.vertices for c in v.co)
 assert tris==item['triangles'],(item['name'],tris,item['triangles'])
 pivots=[o for o in scene.objects if o.name.endswith('WheelPivot')]
 assert len(pivots)==4,(item['name'],len(pivots))
 bpy.context.view_layer.update()
 points=[o.matrix_world@v.co for o in meshes for v in o.data.vertices]
 bounds=[max(v[i] for v in points)-min(v[i] for v in points) for i in range(3)]
 assert 1.5<bounds[0]<3 and 3<bounds[1]<6 and .9<bounds[2]<2.5,(item['name'],bounds)
 # Save a usable scene in each individual asset file.
 bpy.data.libraries.write(str(out/(item['name']+'.blend')),{scene},fake_user=True)
 results.append({'name':item['name'],'triangles':tris,'meshes':len(meshes),'wheel_pivots':len(pivots),'bounds_metres':bounds})
(out/'roundtrip-verification.json').write_text(json.dumps(results,indent=2))
print('FLEET_ROUNDTRIP_PASS',json.dumps(results))
