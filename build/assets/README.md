# Boulder Racer visual asset

Prepared from `SlagBrothers_BoulderMobile.blend`, collection `RR_REDESIGN_ASSEMBLED`, without modifying the source or open Blender scene.

- `RR_BoulderRacer_GameReady.fbx`: centered static visual assembly for import.
- `RR_BoulderRacer_GameReady.glb`: portable material-preserving alternative.
- `RR_BoulderRacer_Preview.png`: inspected 1400 x 1100 studio render.
- `RR_BoulderRacer_Preview.blend`: isolated preview scene, with camera and lights.
- `RR_BoulderRacer_Audit.json`: individual mesh/material counts and FBX reimport results.

87 meshes, 4,776 evaluated triangles, 18 materials. Blender dimensions: 2.5137 wide x 3.365 long x 2.12304 high. Ground is Z=0; horizontal bounds are centered at the origin. Blender forward is +Y and up is +Z; FBX export uses -Z forward / +Y up. GLB uses Y up. No animation or rig is included.

The FBX was reimported in Blender: mesh and triangle counts match, and maximum bounds discrepancy is 0.000000127 units. The GLB was independently reimported and preserves all 87 meshes, 4,776 triangles and 18 materials. This does not establish Roblox import, stud scale, orientation, collision behavior, or live gameplay verification. In Roblox import as `BoulderMobileVisual`, inspect front/up orientation, scale to the gameplay chassis, and keep visual pieces non-colliding.

Rebuild with installed Blender using `--background --factory-startup --python tools/prepare_blender_asset.py`. The script temporarily unhides source collections in the background process before evaluating world transforms; hidden source collections otherwise return stale identity transforms.
