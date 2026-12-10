import bpy, json
from pathlib import Path

bpy.ops.wm.open_mainfile(filepath=str(Path("cars.blend").resolve()))
data = {
    "collections": [{ "name": c.name, "objects": [o.name for o in c.objects] } for c in bpy.data.collections],
    "objects_count": len(bpy.data.objects),
}
with open("build/cars_inspect.json", "w") as f:
    json.dump(data, f, indent=2)
print("DUMP_OK")
