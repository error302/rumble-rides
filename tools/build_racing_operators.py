"""Build original helmeted driver prototypes and a non-destructive car/driver review scene."""
import bpy, math, json
from pathlib import Path
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'build/assets/racing-operators';OUT.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def mat(name,color,metal=0,rough=.45):
 m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
 p=m.node_tree.nodes['Principled BSDF'];p.inputs['Base Color'].default_value=(*color,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
 return m
dark=mat('Technical fabric graphite',(.018,.025,.035),0,.7)
white=mat('Ivory suit panels',(.79,.84,.83),0,.55)
visor=mat('Smoked reflective visor',(.009,.025,.039),.72,.13)
metal=mat('Visor hinge titanium',(.21,.25,.29),.8,.25)
soles=mat('Boot soles',(.012,.015,.018),0,.85)
parts=[]
def finish(o,name,material,bone):
 o.name='GEO-'+name;o.data.materials.append(material)
 for poly in o.data.polygons:poly.use_smooth=True
 parts.append((o,bone));return o
def sphere(name,loc,scale,material,bone):
 bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,location=loc)
 o=bpy.context.object;o.scale=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 return finish(o,name,material,bone)
def box(name,loc,size,material,bone,r=.025):
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.scale=size
 bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
 bevel=o.modifiers.new('Tailored edge softness','BEVEL');bevel.width=r;bevel.segments=3
 bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier=bevel.name)
 return finish(o,name,material,bone)
def limb(name,a,b,r1,r2,material,bone):
 delta=Vector(b)-Vector(a)
 bpy.ops.mesh.primitive_cone_add(vertices=24,radius1=r1,radius2=r2,depth=delta.length,location=(Vector(a)+Vector(b))/2)
 o=bpy.context.object;o.rotation_euler=delta.to_track_quat('Z','Y').to_euler()
 mod=o.modifiers.new('Soft seam','BEVEL');mod.width=.025;mod.segments=3;bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier=mod.name)
 return finish(o,name,material,bone)
def loft(name,rings,material,bone):
 verts=[];faces=[];n=32
 for z,rx,ry in rings:
  for i in range(n):
   a=i*math.tau/n;verts.append((rx*math.cos(a),ry*math.sin(a),z))
 for j in range(len(rings)-1):
  for i in range(n):faces.append((j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i))
 faces.extend([tuple(reversed(range(n))),tuple((len(rings)-1)*n+i for i in range(n))])
 mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update();o=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(o)
 return finish(o,name,material,bone)
def visor_patch(name,rx,ry,rz,material):
 verts=[];faces=[];n=32;k=6
 for j in range(k+1):
  elev=-.04+j/k*.57
  for i in range(n+1):
   a=-1.22+i/n*2.44;verts.append((rx*math.cos(elev)*math.sin(a),-ry*math.cos(elev)*math.cos(a),1.88+rz*math.sin(elev)))
 for j in range(k):
  for i in range(n):q=j*(n+1)+i;faces.append((q,q+1,q+n+2,q+n+1))
 mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update();o=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(o)
 return finish(o,name,material,'Head')
teams=[('01_COMET',(.045,.58,.34),'07'),('02_IRONCLAD',(.72,.085,.035),'12'),('03_VESPER',(.39,.11,.68),'23'),('04_NOMAD',(.9,.51,.04),'41'),('05_APEX_SPRINT',(.025,.28,.65),'05')]
assets=[];audit=[]
for idx,(name,color,number) in enumerate(teams):
 scene=bpy.data.scenes.new(name+' Driver');bpy.context.window.scene=scene;parts=[]
 paint=mat(name+' Suit',color,0,.56);shell=mat(name+' Helmet shell',color,.25,.25)
 loft(name+'-Torso',[(.98,.19,.125),(1.05,.22,.145),(1.22,.235,.15),(1.44,.285,.155),(1.52,.235,.13),(1.56,.13,.11)],paint,'UpperTorso')
 loft(name+'-Waist',[(.84,.19,.125),(.94,.205,.14),(1.02,.19,.13)],dark,'LowerTorso')
 box(name+'-Belt',(0,-.005,1.01),(.405,.28,.055),dark,'LowerTorso',.02)
 box(name+'-Buckle',(0,-.155,1.01),(.065,.02,.045),metal,'LowerTorso',.009)
 limb(name+'-Collar',(0,0,1.51),(0,0,1.64),.13,.12,dark,'UpperTorso')
 sphere(name+'-Helmet',(0,0,1.88),(.25,.235,.285),shell,'Head')
 visor_patch(name+'-VisorSeal',.258,.244,.292,dark)
 visor_patch(name+'-Visor',.262,.248,.273,visor)
 box(name+'-ChinGuard',(0,-.18,1.74),(.32,.14,.12),shell,'Head',.045)
 for x in [-.08,0,.08]:box(name+'-ChinVent',(x,-.254,1.75),(.045,.008,.027),dark,'Head',.005)
 for side in [-1,1]:
  sphere(name+'-VisorHinge',(side*.244,-.065,1.91),(.018,.045,.045),metal,'Head')
  box(name+'-ShoulderPanel',(side*.21,-.02,1.49),(.14,.27,.065),white,'UpperTorso',.025)
  box(name+'-ChestStripe',(side*.15,-.151,1.32),(.055,.018,.24),white,'UpperTorso',.008)
 box(name+'-Zip',(0,-.158,1.30),(.016,.012,.38),dark,'UpperTorso',.003)
 box(name+'-ChestBadge',(.09,-.169,1.42),(.095,.012,.065),dark,'UpperTorso',.006)
 bones=[('Root',(0,0,0),(0,0,.85),None),('LowerTorso',(0,0,.85),(0,0,1.05),'Root'),('UpperTorso',(0,0,1.05),(0,0,1.55),'LowerTorso'),('Head',(0,0,1.55),(0,0,2.1),'UpperTorso')]
 for side,suffix in [(-1,'L'),(1,'R')]:
  hip=(side*.12,0,.91);knee=(side*.145,-.01,.52);ankle=(side*.16,0,.14)
  shoulder=(side*.28,0,1.46);elbow=(side*.405,0,1.17);wrist=(side*.46,-.035,.94)
  for bn,a,b,parent in [('Thigh',hip,knee,'LowerTorso'),('Shin',knee,ankle,'Thigh'+suffix),('Foot',ankle,(side*.16,-.19,.08),'Shin'+suffix),('Arm',shoulder,elbow,'UpperTorso'),('Forearm',elbow,wrist,'Arm'+suffix),('Hand',wrist,(side*.47,-.04,.81),'Forearm'+suffix)]:bones.append((bn+suffix,a,b,parent))
  limb(name+'-Thigh'+suffix,knee,hip,.105,.125,paint,'Thigh'+suffix)
  sphere(name+'-Knee'+suffix,knee,(.108,.105,.10),dark,'Shin'+suffix)
  limb(name+'-Shin'+suffix,ankle,knee,.075,.10,paint,'Shin'+suffix)
  box(name+'-KneePanel'+suffix,(side*.145,-.10,.54),(.13,.035,.13),white,'Shin'+suffix,.025)
  box(name+'-Boot'+suffix,(side*.16,-.075,.105),(.19,.34,.19),dark,'Foot'+suffix,.055)
  box(name+'-Sole'+suffix,(side*.16,-.075,.025),(.198,.35,.045),soles,'Foot'+suffix,.015)
  box(name+'-BootStripe'+suffix,(side*.16,-.247,.11),(.13,.015,.035),paint,'Foot'+suffix,.009)
  sphere(name+'-Shoulder'+suffix,shoulder,(.115,.12,.125),paint,'Arm'+suffix)
  limb(name+'-UpperArm'+suffix,elbow,shoulder,.075,.10,paint,'Arm'+suffix)
  sphere(name+'-Elbow'+suffix,elbow,(.079,.085,.078),dark,'Forearm'+suffix)
  limb(name+'-Forearm'+suffix,wrist,elbow,.059,.078,paint,'Forearm'+suffix)
  sphere(name+'-Glove'+suffix,(side*.47,-.04,.875),(.071,.07,.10),dark,'Hand'+suffix)
  sphere(name+'-Thumb'+suffix,(side*.42,-.085,.89),(.032,.037,.065),dark,'Hand'+suffix)
  box(name+'-GlovePatch'+suffix,(side*.47,-.104,.89),(.08,.015,.065),white,'Hand'+suffix,.018)
 arm=bpy.data.armatures.new(name+' Skeleton');rig=bpy.data.objects.new('RIG-'+name,arm);scene.collection.objects.link(rig)
 bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
 for bn,a,b,parent in bones:
  bone=arm.edit_bones.new(bn);bone.head=a;bone.tail=b
  if parent:bone.parent=arm.edit_bones[parent]
 bpy.ops.object.mode_set(mode='OBJECT')
 for o,bn in parts:
  group=o.vertex_groups.new(name=bn);group.add(list(range(len(o.data.vertices))),1,'REPLACE')
  modifier=o.modifiers.new('Driver articulation','ARMATURE');modifier.object=rig;o.parent=rig
 rig['asset_status']='Prototype segmented driver rig; Roblox avatar and seated fit not verified'
 rig['team']=name;rig['race_number']=number
 bpy.ops.object.select_all(action='SELECT')
 bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'_Driver.glb')),export_format='GLB',use_selection=True,use_active_scene=True)
 bpy.ops.export_scene.fbx(filepath=str(OUT/(name+'_Driver.fbx')),use_selection=True,object_types={'MESH','ARMATURE'},add_leaf_bones=False,bake_anim=False,axis_forward='-Z',axis_up='Y')
 bpy.data.libraries.write(str(OUT/(name+'_Driver.blend')),{scene},fake_user=True)
 tris=0
 for o,bn in parts:o.data.calc_loop_triangles();tris+=len(o.data.loop_triangles)
 audit.append({'team':name,'meshes':len(parts),'triangles':tris,'bones':len(bones),'status':'Prototype; rigid segment weights, no authored animations'})
 assets.append((scene,rig))
# Render a studio lineup, preserving every standalone asset at its origin.
scene=bpy.data.scenes.new('Rumble Rides - Driver Team Review');bpy.context.window.scene=scene
for i,(source,rig) in enumerate(assets):
 copies={}
 for o in source.objects:
  c=o.copy();scene.collection.objects.link(c);copies[o]=c
 for o,c in copies.items():
  if o.parent:c.parent=copies[o.parent]
  for modifier in c.modifiers:
   if modifier.type=='ARMATURE':modifier.object=copies[rig]
 copies[rig].location.x=(i-2)*1.35

def stage(camera_location,target,scale,path):
 ground=mat('Review floor',(.027,.04,.055),.1,.6)
 bpy.ops.mesh.primitive_plane_add(size=100);bpy.context.object.name='GEO-ReviewFloor';bpy.context.object.data.materials.append(ground)
 world=bpy.data.worlds.new('Review World');world.use_nodes=True;world.node_tree.nodes['Background'].inputs[0].default_value=(.14,.18,.24,1);world.node_tree.nodes['Background'].inputs[1].default_value=.35;scene.world=world
 for loc,power,size in [((0,-4,7),1400,7),((5,2,5),1800,5),((-5,-1,3),900,4)]:
  bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.rotation_euler=(Vector(target)-o.location).to_track_quat('-Z','Y').to_euler()
 bpy.ops.object.camera_add(location=camera_location);cam=bpy.context.object;cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=scale;scene.camera=cam
 scene.render.engine='CYCLES';scene.cycles.samples=16;scene.cycles.use_denoising=True
 scene.render.resolution_x=1600;scene.render.resolution_y=800;scene.render.resolution_percentage=100;scene.render.image_settings.file_format='PNG';scene.render.filepath=str(path)
stage((4,-12,4),(0,0,1),8.2,OUT/'driver-lineup.png')
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'RumbleRides_DriverTeam.blend'))
bpy.ops.render.render(write_still=True)
# Matching car/driver pairs in their own review scene; original car files are untouched.
scene=bpy.data.scenes.new('Rumble Rides - Cars and Operators');bpy.context.window.scene=scene
for i,(name,color,number) in enumerate(teams):
 pos=Vector(((i-2)*5.3,0,0))
 before=set(scene.objects)
 bpy.ops.import_scene.gltf(filepath=str(ROOT/'build/assets/concept-fleet'/(name+'.glb')))
 new=[o for o in scene.objects if o not in before]
 for o in new:
  if not o.parent:o.location+=pos
 source,rig=assets[i];copies={}
 for o in source.objects:
  c=o.copy();scene.collection.objects.link(c);copies[o]=c
 for o,c in copies.items():
  if o.parent:c.parent=copies[o.parent]
  for mod in c.modifiers:
   if mod.type=='ARMATURE':mod.object=copies[rig]
 copies[rig].location=pos+Vector((1.65,1.2,0));copies[rig].rotation_euler.z=math.pi
stage((17,28,22),(0,0,.7),29,OUT/'cars-and-operators.png')
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'RumbleRides_CarsAndOperators.blend'))
bpy.ops.render.render(write_still=True)
(OUT/'audit.json').write_text(json.dumps(audit,indent=2))
print('OPERATORS_COMPLETE',json.dumps(audit),flush=True)

