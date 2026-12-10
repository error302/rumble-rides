"""Five original stylized vehicle concepts. Run only with --background --factory-startup."""
import bpy, math, json
from pathlib import Path
from mathutils import Vector
OUT=Path(__file__).resolve().parents[1]/'build/assets/concept-fleet'
OUT.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
def material(name, color, metal=0, rough=.4):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True
    s=m.node_tree.nodes.get('Principled BSDF')
    s.inputs['Base Color'].default_value=(*color,1)
    s.inputs['Metallic'].default_value=metal; s.inputs['Roughness'].default_value=rough
    return m

paint=material('BodyPaint',(.025,.23,.44),.55,.26)
red=material('Vermilion accent',(.42,.012,.018),.35,.3)
carbon=material('Satin carbon aero',(.018,.023,.029),.15,.4)
glass=material('Smoked glazing',(.012,.026,.038),.5,.13)
rubber=material('Tire rubber',(.016,.018,.021),0,.8)
alloy=material('Forged graphite alloy',(.085,.105,.125),.85,.22)
steel=material('Brake steel',(.24,.27,.29),.8,.42)
white=material('Headlamp LED',(.85,.95,1),.1,.17)
white.node_tree.nodes['Principled BSDF'].inputs['Emission Color'].default_value=(.8,.92,1,1)
white.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=2
tail=material('Tail lamp LED',(.6,.003,.008),.2,.2)
tail.node_tree.nodes['Principled BSDF'].inputs['Emission Color'].default_value=(1,.005,.009,1)
tail.node_tree.nodes['Principled BSDF'].inputs['Emission Strength'].default_value=1.4

def finish(o,name,mat):
    o.name=name; o.data.materials.append(mat)
    for p in o.data.polygons:p.use_smooth=True
    return o

def mesh(name,verts,faces,mat):
    d=bpy.data.meshes.new(name);d.from_pydata(verts,[],faces);d.update()
    o=bpy.data.objects.new(name,d);bpy.context.collection.objects.link(o)
    return finish(o,name,mat)

def bevel(o,width=.025,segments=3):
    m=o.modifiers.new('Machined edge radii','BEVEL');m.width=width;m.segments=segments
    return o

def box(name,loc,scale,mat,r=.02):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object
    o.scale=scale;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    finish(o,name,mat)
    if r:bevel(o,r)
    return o

def cylinder(name,loc,radius,depth,mat,vertices=48):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices,radius=radius,depth=depth,location=loc,rotation=(0,math.pi/2,0))
    return bevel(finish(bpy.context.object,name,mat),.008,2)

def torus(name,loc,major,minor,mat):
    bpy.ops.mesh.primitive_torus_add(major_radius=major,minor_radius=minor,major_segments=64,minor_segments=12,location=loc,rotation=(0,math.pi/2,0))
    return finish(bpy.context.object,name,mat)

def loft(name,sections,mat,n=24):
    # y, half-width, lower edge, upper edge. Rounded superellipse perimeter.
    verts=[]
    for y,w,lo,hi in sections:
        for i in range(n):
            a=i*math.tau/n;c,s=math.cos(a),math.sin(a)
            x=w*math.copysign(abs(c)**.65,c)
            z=(lo+hi)/2+(hi-lo)/2*math.copysign(abs(s)**.65,s)
            verts.append((x,y,z))
    faces=[]
    for j in range(len(sections)-1):
        for i in range(n):faces.append((j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i))
    faces += [tuple(reversed(range(n))),tuple((len(sections)-1)*n+i for i in range(n))]
    o=mesh(name,verts,faces,mat)
    bpy.context.view_layer.objects.active=o;o.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
    return o


# Body profiles are independently authored: y, half-width, sill height, shoulder height.
SPECS=[
 dict(name='01_COMET',title='COMET / RALLY HATCH',color=(.025,.42,.29),kind='hatch',r=.35,axles=(-1.05,1.12),
 profile=[(-1.8,.72,.3,.85),(-1.65,.89,.26,.98),(-1,.91,.27,1.03),(0,.88,.27,.98),(1.1,.92,.27,.97),(1.65,.82,.28,.81),(1.78,.69,.32,.72)],
 cabin=[(-1.45,.69,.86,1.51),(-1.2,.71,.88,1.58),(.25,.68,.88,1.57),(.91,.73,.87,1.02)]),
 dict(name='02_IRONCLAD',title='IRONCLAD / MUSCLE COUPE',color=(.53,.065,.028),kind='muscle',r=.38,axles=(-1.47,1.53),
 profile=[(-2.38,.85,.3,.86),(-2.18,1.02,.27,1.01),(-1.4,1.08,.28,1.05),(-.3,1.01,.28,.95),(1.2,1.04,.26,.93),(2.22,.96,.28,.88),(2.4,.88,.32,.79)],
 cabin=[(-1.32,.8,.88,1.03),(-.79,.74,.91,1.49),(.1,.72,.91,1.49),(.72,.8,.87,1.01)]),
 dict(name='03_VESPER',title='VESPER / WEDGE SUPERCAR',color=(.36,.065,.58),kind='super',r=.35,axles=(-1.38,1.39),
 profile=[(-2.23,.93,.23,.87),(-1.85,1.12,.22,.94),(-1.1,1.02,.23,.82),(0,.94,.22,.73),(1.4,1.09,.2,.75),(2.1,.99,.18,.49),(2.35,.8,.21,.39)],
 cabin=[(-.99,.76,.73,.79),(-.43,.67,.76,1.19),(.32,.63,.72,1.16),(1.02,.77,.68,.76)]),
 dict(name='04_NOMAD',title='NOMAD / DESERT RUNNER',color=(.72,.37,.035),kind='offroad',r=.49,axles=(-1.35,1.38),
 profile=[(-2.04,.8,.61,1.03),(-1.85,.93,.58,1.2),(-1.22,.94,.57,1.21),(0,.92,.57,1.18),(1.3,.94,.58,1.13),(1.98,.82,.6,.96),(2.12,.72,.64,.88)],
 cabin=[(-1.25,.73,1.09,1.64),(-.9,.76,1.1,1.82),(.29,.7,1.08,1.81),(.86,.79,1.04,1.2)]),
 dict(name='05_APEX_SPRINT',title='APEX SPRINT / CLUB RACER',color=(.018,.24,.55),kind='gt',r=.35,axles=(-1.36,1.35),
 profile=[(-2.17,.78,.25,.75),(-1.8,.99,.22,.92),(-1.3,1.02,.23,.98),(-.2,.92,.24,.8),(.7,.96,.23,.83),(1.45,1.04,.22,.92),(2.02,.89,.22,.64),(2.23,.76,.24,.5)],
 cabin=[(-1.25,.68,.81,.91),(-.66,.68,.81,1.28),(.15,.62,.79,1.31),(.81,.73,.79,.87)]),
]

def beam(name,a,b,width,mat):
 a,b=Vector(a),Vector(b);o=box(name,(a+b)/2,(width,width,(b-a).length),mat,width*.3)
 o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler();return o

cars=[];audits=[]
for spec in SPECS:
 before=set(bpy.data.objects)
 name=spec['name'];kind=spec['kind'];profile=spec['profile'];cabin=spec['cabin']
 paint=material(name+'_BodyPaint',spec['color'],.38,.28)
 trim=material(name+'_SatinTrim',(.015,.022,.031),.15,.42)
 window=material(name+'_Glass',(.018,.038,.055),.45,.16)
 accent=material(name+'_Accent',(.88,.81,.58),.5,.3)
 body=loft(name+'_Body',profile,paint,24)
 # Round body volumes, with cutouts using isolated temporary cutters.
 sub=body.modifiers.new('Body surface','SUBSURF');sub.levels=1
 bpy.context.view_layer.objects.active=body;bpy.ops.object.modifier_apply(modifier=sub.name)
 radius=spec['r'];wheel_z=radius+.025
 for y in spec['axles']:
  for side in (-1,1):
   cut=cylinder('WheelArchCut',(side*1.03,y,wheel_z),radius+.07,.65,rubber,48)
   bpy.context.view_layer.objects.active=body
   mod=body.modifiers.new('Wheel arch','BOOLEAN');mod.operation='DIFFERENCE';mod.object=cut
   bpy.ops.object.modifier_apply(modifier=mod.name);bpy.data.objects.remove(cut,do_unlink=True)
 bevel(body,.018,2)
 loft(name+'_Glazing',cabin,window,16)
 # Roof spans the two upper cabin stations, avoiding floating panel edges.
 a,b=cabin[1],cabin[2]
 roof=box(name+'_Roof',(0,(a[0]+b[0])/2,(a[3]+b[3])/2+.014),(min(a[1],b[1])*1.83,abs(b[0]-a[0])+.1,.045),paint,.045)
 for side in (-1,1):
  for i,j in [(0,1),(2,3)]:
   a,b=cabin[i],cabin[j]
   beam(name+'_Pillar',(side*a[1]*.94,a[0],a[3]),(side*b[1]*.94,b[0],b[3]),.046,paint)
  a,b=cabin[1],cabin[2]
  beam(name+'_RoofRail',(side*a[1]*.94,a[0],a[3]),(side*b[1]*.94,b[0],b[3]),.05,paint)
  y=(a[0]+b[0])/2
  beam(name+'_WindowDivider',(side*.72,y,.94 if kind!='offroad' else 1.15),(side*.66,y,(a[3]+b[3])/2),.03,trim)
  box(name+'_DoorHandle',(side*.94,-.42,profile[2][3]-.06),(.04,.19,.027),accent,.012)
  box(name+'_Mirror',(side*1.035,.55,1.04 if kind!='offroad' else 1.3),(.23,.23,.115),paint,.045)
  box(name+'_Sill',(side*.95,0,profile[2][2]),(.085,abs(spec['axles'][0]-spec['axles'][1])+1,.11),trim,.035)
 front=profile[-1][0];rear=profile[0][0];frontz=profile[-1][3]-.12
 box(name+'_FrontFascia',(0,front+.025,frontz-.085),(profile[-1][1]*1.9,.1,.22),trim,.05)
 box(name+'_Splitter',(0,front-.06,profile[-1][2]-.015),(profile[-1][1]*2.1,.38,.055),trim,.025)
 box(name+'_RearBumper',(0,rear-.035,profile[0][2]+.13),(profile[0][1]*1.9,.12,.18),trim,.045)
 for side in (-1,1):
  if kind in ('hatch','offroad','muscle'):
   for dx in ([0,.22] if kind=='muscle' else [0]):
    x=side*(.56+dx)
    o=cylinder(name+'_LampBezel',(x,front+.081,frontz),.125 if kind!='muscle' else .086,.035,accent,32);o.rotation_euler=(math.pi/2,0,0)
    o=cylinder(name+'_Headlight',(x,front+.107,frontz),.095 if kind!='muscle' else .062,.02,white,32);o.rotation_euler=(math.pi/2,0,0)
  else:
   box(name+'_LEDSignature',(side*.55,front+.09,frontz+.03),(.4,.025,.033),white,.011)
  box(name+'_TailLight',(side*.58,rear-.09,profile[0][3]-.13),(.41,.026,.055),tail,.014)
  for y,label in zip(spec['axles'],['Rear','Front']):
   x=side*(1.0 if kind!='offroad' else 1.04)
   center=Vector((x,y,wheel_z));parts=[]
   tire=torus(name+'_'+label+'_Tire',center,radius*.78,radius*.22,rubber);tire.scale.z=1.75;parts.append(tire)
   outer=x+side*.13
   parts.append(cylinder(name+'_'+label+'_Rim',(outer,y,wheel_z),radius*.72,.035,alloy,32))
   parts.append(cylinder(name+'_'+label+'_Barrel',(outer+side*.025,y,wheel_z),radius*.61,.02,trim,32))
   parts.append(cylinder(name+'_'+label+'_Hub',(outer+side*.06,y,wheel_z),radius*.18,.035,accent,24))
   for j in range(6 if kind!='super' else 5):
    angle=j*math.tau/(6 if kind!='super' else 5)
    o=box(name+'_'+label+'_Spoke',(outer+side*.05,y+math.sin(angle)*radius*.42,wheel_z+math.cos(angle)*radius*.42),(.032,.037,radius*.57),accent,.008)
    o.rotation_euler.x=-angle;parts.append(o)
   pivot=bpy.data.objects.new(name+'_'+label+('_L' if side<0 else '_R')+'_WheelPivot',None);bpy.context.collection.objects.link(pivot);pivot.location=center
   bpy.context.view_layer.update()
   for o in parts:
    matrix=o.matrix_world.copy();o.parent=pivot;o.matrix_world=matrix
 if kind=='muscle':
  box(name+'_HoodScoop',(0,1.14,1.015),(.68,.9,.13),trim,.035)
  box(name+'_ScoopMouth',(0,1.6,1.02),(.55,.025,.072),rubber,.012)
  box(name+'_RearDucktail',(0,rear+.23,1.08),(1.8,.29,.13),paint,.025)
 elif kind=='hatch':
  box(name+'_RoofSpoiler',(0,-1.43,1.62),(1.65,.28,.065),trim,.025)
  for side in (-1,1):
   o=cylinder(name+'_RallyLamp',(side*.22,front+.16,.73),.13,.06,white,32);o.rotation_euler=(math.pi/2,0,0)
   box(name+'_Mudflap',(side*.98,-1.45,.34),(.26,.035,.42),rubber,.008)
 elif kind=='offroad':
  for side in (-1,1):
   beam(name+'_RackRail',(side*.62,-1.07,1.93),(side*.62,.2,1.93),.055,trim)
   for y in (-.9,.12):beam(name+'_RackMount',(side*.6,y,1.78),(side*.6,y,1.93),.04,trim)
  for y in (-1,-.4,.2):beam(name+'_RackCross',(-.66,y,1.93),(.66,y,1.93),.045,trim)
  box(name+'_CargoCase',(0,-.55,2.02),(.95,.7,.2),trim,.045)
  box(name+'_LightBar',(0,.32,1.93),(1.21,.09,.1),white,.02)
  beam(name+'_Bullbar',(-.88,front+.27,.91),(.88,front+.27,.91),.085,trim)
 else:
  for x in (-.59,.59):box(name+'_WingMount',(x,rear+.3,1.0),(.045,.16,.4),trim,.008)
  box(name+'_Wing',(0,rear+.25,1.21),(2.04,.3,.055),trim,.018)
  if kind=='super':
   for side in (-1,1):
    box(name+'_SideScoop',(side*.985,-.62,.63),(.065,.65,.26),trim,.035)
    for k in range(5):box(name+'_EngineLouver',(0,-1.25-k*.115,.95),(1.25,.038,.02),trim,.01)
  else:
   box(name+'_BonnetVent',(0,1.25,.905),(.65,.32,.025),trim,.025)
 objects=[o for o in bpy.data.objects if o not in before]
 collection=bpy.data.collections.new(name);bpy.context.scene.collection.children.link(collection)
 for o in objects:
  for c in list(o.users_collection):c.objects.unlink(o)
  collection.objects.link(o)
 root=bpy.data.objects.new(name+'_Root',None);collection.objects.link(root)
 for o in objects:
  if not o.parent:o.parent=root
 # Evaluate modifiers for portable exports; keep separate material/animation systems.
 tri=0
 for o in objects:
  if o.type=='MESH':
   bpy.context.view_layer.objects.active=o
   for m in list(o.modifiers):bpy.ops.object.modifier_apply(modifier=m.name)
   o.data.calc_loop_triangles();tri+=len(o.data.loop_triangles)
   assert all(math.isfinite(c) for v in o.data.vertices for c in v.co)
 bpy.ops.object.select_all(action='DESELECT')
 root.select_set(True)
 for o in objects:o.select_set(True)
 bpy.ops.export_scene.gltf(filepath=str(OUT/(name+'.glb')),export_format='GLB',use_selection=True)
 bpy.ops.export_scene.fbx(filepath=str(OUT/(name+'.fbx')),use_selection=True,object_types={'MESH','EMPTY'},axis_forward='-Z',axis_up='Y',add_leaf_bones=False)
 # Separate editable asset file, without unrelated fleet or review stage.
 bpy.data.libraries.write(str(OUT/(name+'.blend')),{collection},fake_user=True)
 cars.append((spec,root,objects));audits.append({'name':name,'triangles':tri,'meshes':sum(o.type=='MESH' for o in objects),'wheel_pivots':4,'status':'Concept model; not Roblox driving verified'})

# A shared presentation scene with five individually selectable collections.
scene=bpy.context.scene;scene.name='Rumble Rides - Five Concept Fleet'
ground=material('Stage graphite',(.028,.042,.055),.1,.6)
box('GalleryFloor',(0,0,-.14),(100,100,.2),ground,0)
for i,(spec,root,objects) in enumerate(cars):
 pos=[(-6,4,0),(0,4,0),(6,4,0),(-3,-3.2,0),(3,-3.2,0)][i]
 root.location=pos
 # Text lies flat on floor, just ahead of each vehicle.
 bpy.ops.object.text_add(location=(pos[0]+2.05,pos[1]+3.35,-.024))
 text=bpy.context.object;text.name=spec['name']+'_Label';text.data.body=spec['title'];text.rotation_euler.z=math.pi;text.data.size=.24;text.data.extrude=.001;text.data.materials.append(white)
world=bpy.data.worlds.new('FleetWorld');world.use_nodes=True;scene.world=world
world.node_tree.nodes['Background'].inputs[0].default_value=(.16,.2,.27,1);world.node_tree.nodes['Background'].inputs[1].default_value=.35
for name,loc,power,size,color in [('Key',(0,7,13),4500,10,(.82,.9,1)),('Rim',(-8,-6,9),5000,9,(1,.8,.55)),('Fill',(11,3,7),3200,8,(.7,.83,1))]:
 bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.name=name;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.data.color=color;o.rotation_euler=(Vector((0,0,0))-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(17,24,23));cam=bpy.context.object;cam.name='Fleet_Review_Camera';cam.rotation_euler=(Vector((0,1,.4))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=23
scene.camera=cam;scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True
scene.render.resolution_x=1800;scene.render.resolution_y=1300;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.filepath=str(OUT/'fleet-review.png')
(OUT/'audit.json').write_text(json.dumps(audits,indent=2))
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'RumbleRides_ConceptFleet.blend'))
bpy.ops.render.render(write_still=True)
print('FLEET_COMPLETE',json.dumps(audits))
