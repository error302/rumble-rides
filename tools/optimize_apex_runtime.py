import bpy,json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
p=root/'build/assets/rr-apex/geometry.json'
groups=json.loads(p.read_text());before=sum(len(g['triangles']) for g in groups)
for g in groups:
 mesh=bpy.data.meshes.new('Runtime');mesh.from_pydata(g['vertices'],[],[[i-1 for i in t] for t in g['triangles']]);mesh.update()
 obj=bpy.data.objects.new('Runtime',mesh);bpy.context.collection.objects.link(obj);bpy.context.view_layer.objects.active=obj
 mod=obj.modifiers.new('Mobile geometry','DECIMATE');mod.ratio=.2;mod.use_collapse_triangulate=True
 bpy.ops.object.modifier_apply(modifier=mod.name);obj.data.calc_loop_triangles()
 g['vertices']=[[round(c,5) for c in v.co] for v in obj.data.vertices]
 g['triangles']=[[i+1 for i in t.vertices] for t in obj.data.loop_triangles]
 bpy.data.objects.remove(obj,do_unlink=True)
p.with_name('geometry-runtime.json').write_text(json.dumps(groups,separators=(',',':')))
print('RUNTIME_TRIANGLES',before,'->',sum(len(g['triangles']) for g in groups))
