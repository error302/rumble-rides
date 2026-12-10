import bpy
from pathlib import Path

blend_path = Path("cars.blend").resolve()
print("Loading:", blend_path)
bpy.ops.wm.open_mainfile(filepath=str(blend_path))

print("\n--- COLLECTIONS IN CARS.BLEND ---")
for col in bpy.data.collections:
    print(f"Collection: {col.name}, Objects: {len(col.objects)}")

print("\n--- MESH OBJECTS ---")
mesh_objs = [o.name for o in bpy.data.objects if o.type == 'MESH']
print(f"Total Mesh Objects: {len(mesh_objs)}")
print("Sample:", mesh_objs[:20])
