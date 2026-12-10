"""Original GT coupe study. Run in a fresh Blender background process.

Never opens or modifies the user's existing blend files. +Y forward, +Z up,
dimensions in metres. Exports separate wheels and material-bearing mesh parts.
"""
import bpy, math, json
from pathlib import Path
from mathutils import Vector

OUT = Path(__file__).resolve().parents[1] / 'build/assets/rr-apex'
OUT.mkdir(parents=True, exist_ok=True)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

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

body=loft('Body shell',[
 (-2.32,.78,.24,.68),(-2.22,.99,.23,.79),(-1.95,1.02,.23,.88),
 (-1.5,1.05,.24,.95),(-1.05,.98,.25,.93),(-.5,.92,.25,.82),
 (.1,.92,.24,.79),(.7,.97,.24,.81),(1.35,1.04,.24,.91),
 (1.7,1.03,.23,.89),(2.08,.96,.21,.73),(2.3,.85,.23,.61)],paint)
sub=body.modifiers.new('Continuous body curvature','SUBSURF');sub.levels=2
bpy.context.view_layer.objects.active=body;bpy.ops.object.modifier_apply(modifier=sub.name)
# Real wheel openings, rather than wheels intersecting a solid block.
for y in (-1.43,1.4):
    cutter=cylinder('Temporary wheel opening',(0,y,.37),.435,2.8,rubber,64)
    bpy.context.view_layer.objects.active=body
    b=body.modifiers.new('Wheel opening','BOOLEAN');b.operation='DIFFERENCE';b.object=cutter
    bpy.ops.object.modifier_apply(modifier=b.name);bpy.data.objects.remove(cutter,do_unlink=True)
bevel(body,.012,2)

# Fastback canopy with inset glass and narrow paint pillars.
loft('Cabin glazing',[(-1.18,.72,.77,.87),(-.75,.73,.78,1.17),(-.25,.68,.79,1.29),(.2,.66,.8,1.28),(.78,.76,.79,.91)],glass)
roof=loft('Roof panel',[(-.74,.65,1.16,1.19),(-.25,.635,1.285,1.31),(.2,.62,1.275,1.30)],paint,16)
bevel(roof,.012)
for side in (-1,1):
    # Roof rails follow the sloping glazing perimeter.
    for a,b in [((side*.74,.77,.83),(side*.62,.2,1.29)),((side*.65,-.7,1.18),(side*.74,-1.2,.82))]:
        delta=Vector(b)-Vector(a);o=box('Canopy pillar', (Vector(a)+Vector(b))/2,(.038,.035,delta.length),paint,.012)
        o.rotation_euler=delta.to_track_quat('Z','Y').to_euler()
    box('Side skirt',(side*.98,-.05,.21),(.1,3.95,.1),carbon,.025)
    box('Side intake',(side*.931,-.7,.56),(.035,.47,.23),carbon,.055)
    box('Door handle',(side*.942,-.37,.78),(.025,.16,.018),carbon,.008)
    stem=box('Mirror stem',(side*.9,.54,.96),(.22,.045,.035),carbon,.01)
    box('Mirror housing',(side*1.035,.53,1.0),(.19,.25,.09),paint,.04)
    box('Mirror glass',(side*1.035,.398,1.0),(.14,.014,.052),glass,.016)
    # Fine fender louvers over each front wheel.


box('Front splitter',(0,2.17,.205),(1.93,.51,.055),carbon,.055)
box('Front central intake',(0,2.315,.42),(1.0,.065,.18),carbon,.06)
for side in (-1,1):
    box('Front brake duct',(side*.67,2.29,.42),(.25,.15,.2),carbon,.07)
    lamp=box('Headlamp recess',(side*.65,2.01,.718),(.45,.17,.043),carbon,.035);lamp.rotation_euler.x=-.24
    for j in range(2):
        led=box('Headlamp strip',(side*.65,2.035+j*.05,.746-j*.011),(.37,.015,.012),white,.005)
    box('Rear lamp housing',(side*.57,-2.225,.7),(.64,.036,.094),carbon,.025)
    box('Rear LED',(side*.57,-2.25,.719),(.57,.018,.023),tail,.009)
    cylinder('Exhaust',(side*.48,-2.3,.36),.061,.11,steel,32).rotation_euler=(math.pi/2,0,0)
box('Rear diffuser',(0,-2.13,.22),(1.78,.52,.045),carbon,.012)
for x in (-.68,-.34,0,.34,.68):box('Diffuser vane',(x,-2.2,.285),(.018,.47,.14),carbon,.006)
for x in (-.55,.55):box('Wing upright',(x,-1.91,.94),(.035,.18,.3),carbon,.008)
wing=box('Rear wing',(0,-2.01,1.11),(1.95,.3,.047),carbon,.016);wing.rotation_euler.x=.09
for x in (-.985,.985):box('Wing endplate',(x,-2.01,1.12),(.027,.34,.12),carbon,.015)
for side in (-1,1):
    for y,label in ((1.4,'Front'),(-1.43,'Rear')):
        prefix=label+('Left' if side<0 else 'Right')
        x=side*.98;center=Vector((x,y,.365))
        parts=[]
        parts.append(torus(prefix+'_Tire',center,.282,.082,rubber))
        parts[-1].scale.z=1.85 # local tire axle width
        outer=x+side*.135
        parts.append(cylinder(prefix+'_Rim',(outer,y,.365),.267,.026,alloy))
        # Dark recessed barrel with spoke openings represented by bright forged spokes.
        parts.append(cylinder(prefix+'_Barrel',(outer+side*.02,y,.365),.238,.029,carbon))
        parts.append(cylinder(prefix+'_Rotor',(outer+side*.041,y,.365),.195,.014,steel))
        for i in range(10):
            a=i*math.tau/10
            o=box(prefix+'_Spoke',(outer+side*.055,y+math.sin(a)*.145,.365+math.cos(a)*.145),(.038,.032,.195),alloy,.008)
            o.rotation_euler.x=-a;parts.append(o)
        parts.append(cylinder(prefix+'_Hub',(outer+side*.082,y,.365),.057,.035,alloy,32))
        parts.append(box(prefix+'_Caliper',(outer,y+.15,.38),(.06,.075,.19),red,.018))
        for i in range(5):
            a=i*math.tau/5;parts.append(cylinder(prefix+'_Lug',(outer+side*.105,y+math.sin(a)*.037,.365+math.cos(a)*.037),.009,.015,steel,12))
        # Explicit rotating assembly pivot for downstream import.
        pivot=bpy.data.objects.new(prefix+'_Pivot',None);bpy.context.collection.objects.link(pivot);pivot.location=center
        bpy.context.view_layer.update()
        for o in parts:
            matrix=o.matrix_world.copy();o.parent=pivot;o.matrix_world=matrix

# Export evaluated geometry only; retain source modifiers in the editable blend.
asset_meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
for o in asset_meshes:
    bpy.context.view_layer.objects.active=o
    for modifier in list(o.modifiers):bpy.ops.object.modifier_apply(modifier=modifier.name)
    o.data.calc_loop_triangles()
    assert all(math.isfinite(c) for v in o.data.vertices for c in v.co)
audit={'asset':'RR Apex stylized coupe v2','units':'metres','forward':'+Y','up':'+Z',
 'mesh_count':len(asset_meshes),'triangles':sum(len(o.data.loop_triangles) for o in asset_meshes),
 'status':'Blender study; not imported or driving-verified in Roblox',
 'parts':[{'name':o.name,'triangles':len(o.data.loop_triangles)} for o in asset_meshes]}
(OUT/'audit.json').write_text(json.dumps(audit,indent=2),encoding='utf-8')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=str(OUT/'RR_Apex.glb'),export_format='GLB',use_selection=True)
bpy.ops.export_scene.fbx(filepath=str(OUT/'RR_Apex.fbx'),use_selection=True,object_types={'MESH','EMPTY'},axis_forward='-Z',axis_up='Y',add_leaf_bones=False)

# Shared geometry remains reproducible from this Blender source.
groups={}
for o in asset_meshes:
    mat=o.data.materials[0]
    wheel=o.parent.name.replace('_Pivot','') if o.parent else ''
    key=mat.name+'__'+wheel
    g=groups.setdefault(key,{'name':key,'paint':mat==paint,'wheel':wheel,'color':list(mat.diffuse_color[:3]),'vertices':[],'triangles':[]})
    offset=len(g['vertices'])
    for v in o.data.vertices:
        w=o.matrix_world@v.co
        g['vertices'].append([round(w.x*3,5),round(w.z*3-2.5,5),round(-w.y*3,5)])
    for t in o.data.loop_triangles:g['triangles'].append([offset+i+1 for i in t.vertices])
(OUT/'geometry.json').write_text(json.dumps(list(groups.values()),separators=(',',':')))

# Dedicated review scene, with neutral ground and large soft reflections.
ground=material('Review ground',(.055,.066,.076),0,.63)
box('Review ground',(0,0,-.045),(200,200,.08),ground,0)
target=Vector((0,0,.6))
for name,loc,power,size,color in [('Key',(1,3,6),1500,5,(.8,.89,1)),('Rim',(-4,-1,3),1800,4,(1,.87,.7)),('Front',(2,5,2),650,3,(1,1,1))]:
    bpy.ops.object.light_add(type='AREA',location=loc);o=bpy.context.object;o.name=name
    o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.data.color=color
    o.rotation_euler=(target-o.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.object.camera_add(location=(5.5,7,3.1));camera=bpy.context.object
camera.rotation_euler=(target-camera.location).to_track_quat('-Z','Y').to_euler();camera.data.lens=55
scene=bpy.context.scene;scene.camera=camera
scene.world=bpy.data.worlds.new('Review world');scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.18,.22,.29,1)
scene.world.node_tree.nodes['Background'].inputs[1].default_value=.35
scene.render.engine='CYCLES';scene.cycles.samples=24;scene.cycles.use_denoising=True
scene.render.resolution_x=1440;scene.render.resolution_y=900;scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG';scene.render.filepath=str(OUT/'front-review.png')
bpy.ops.wm.save_as_mainfile(filepath=str(OUT/'RR_Apex.blend'))
bpy.ops.render.render(write_still=True)
camera.location=(5,-7,2.6);camera.rotation_euler=(target-camera.location).to_track_quat('-Z','Y').to_euler()
scene.render.filepath=str(OUT/'rear-review.png');bpy.ops.render.render(write_still=True)
print('GT_COUPЕ_AUDIT',json.dumps({k:v for k,v in audit.items() if k!='parts'}))
