import bpy,json,math
from pathlib import Path
root=Path(__file__).resolve().parents[1]/'build/assets/racing-operators'
results=[]
for path in sorted(root.glob('*_Driver.blend')):
 bpy.ops.wm.open_mainfile(filepath=str(path))
 scene=bpy.context.scene
 bpy.ops.object.select_all(action='SELECT')
 bpy.ops.export_scene.gltf(filepath=str(path.with_suffix('.glb')),export_format='GLB',use_selection=True,use_active_scene=True)
 # A fresh scene import proves the portable file contains just one complete driver.
 test=bpy.data.scenes.new('Roundtrip');bpy.context.window.scene=test
 bpy.ops.import_scene.gltf(filepath=str(path.with_suffix('.glb')))
 rigs=[o for o in test.objects if o.type=='ARMATURE']
 helpers={bone.custom_shape for rig in rigs for bone in rig.pose.bones if bone.custom_shape}
 meshes=[o for o in test.objects if o.type=='MESH' and o not in helpers]
 assert len(meshes)==48,(path.name,'unexpected meshes',len(meshes))
 assert len(rigs)==1,(path.name,'rig count',len(rigs))
 assert len(rigs[0].data.bones)==16,(path.name,len(rigs[0].data.bones))
 triangles=0
 for o in meshes:
  assert all(math.isfinite(c) for v in o.data.vertices for c in v.co)
  assert all(len(v.groups)>0 for v in o.data.vertices),(path.name,o.name,'unweighted vertices')
  o.data.calc_loop_triangles();triangles+=len(o.data.loop_triangles)
 bpy.context.view_layer.update()
 pts=[o.matrix_world@v.co for o in meshes for v in o.data.vertices]
 bounds=[max(v[i] for v in pts)-min(v[i] for v in pts) for i in range(3)]
 assert .8<bounds[0]<1.3 and .3<bounds[1]<.65 and 2<bounds[2]<2.3,(path.name,bounds)
 # Pose an arm and check evaluated geometry changes, rather than just counting bones.
 arm=rigs[0].pose.bones['ArmL'];arm.rotation_mode='XYZ';arm.rotation_euler.y=.45
 bpy.context.view_layer.update()
 changed=False
 deps=bpy.context.evaluated_depsgraph_get()
 for o in meshes:
  if 'UpperArmL' in o.name:
   evalobj=o.evaluated_get(deps);em=evalobj.to_mesh()
   changed=any((a.co-b.co).length>.001 for a,b in zip(o.data.vertices,em.vertices));evalobj.to_mesh_clear()
 assert changed,(path.name,'arm does not deform')
 results.append({'asset':path.name,'meshes':len(meshes),'triangles':triangles,'bones':len(rigs[0].data.bones),'bounds_m':bounds,'arm_pose_changes_mesh':changed})
(root/'roundtrip-verification.json').write_text(json.dumps(results,indent=2))
print('DRIVER_ROUNDTRIP_PASS',json.dumps(results),flush=True)
