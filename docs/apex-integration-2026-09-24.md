# RR Apex car and paint integration

## Delivered
- Original blue stylized coupe revision in build/assets/rr-apex/RR_Apex.blend, .fbx and .glb. Appended its review scene to the open Blender file, preserving the original scene.
- Reproducible geometry builder tools/build_apex_coupe.py and Studio source chunk packer tools/pack_apex_geometry.py. Run the packer after rebuilding geometry.
- 26 material/wheel groups recreate the Blender mesh on each client. Same cached geometry is used for the animated showroom and race visuals; original physics chassis remains unchanged. Wheel rotation is implemented but not yet play-verified.
- Eight paint presets; server validates requests and enforces 150ms rate limit. Selection is session-only, not persistent. No purchases, currency or upgrades implemented this turn.
- Added fallback artwork and honest preview-unavailable text when mesh loading fails.

## Studio changes
Place 135666456473770. New shared ApexGeometry and nine chunks, ApexVisual, PaintPalette; first/CarShowroom; client/ApexVehicles; server/PaintService. MainMenu updated. Live main server received only the PaintService initialization call, preserving its existing race logic. The local main server already contains additional RumbleMoment integration, so do not blanket-sync all scripts without reconciling that difference.
Backup: ServerStorage.ApexBefore_1790254024.
Preserved design mesh: ServerStorage.RR_Apex_DesignModel. No temporary car left in Workspace. Studio left in Edit mode.

## Executed checks
- Blender GLB export/re-import: 130 meshes, 44,506 triangles, bounds 2.455 x 4.860 x 1.309 metres; all four wheel pivot errors zero; finite coordinates.
- Studio Edit: created and visually reviewed 26-part mesh car, bounds 7.365 x 3.927 x 14.580 studs.
- Studio Play, one client: clicked Continue, Garage and Paint; authoritative server index changed from Ocean=1 to Crimson=2; menu displayed Crimson. Fallback artwork remained visible when mesh creation failed.
- 55 Luau source files compiled. 13 race regressions plus RumbleMoment and race-display checks passed. Paint malformed arguments, valid colors, rate limiting and disconnect cleanup passed. Two packaging tests passed before final text-only repair.

## Blocking requirement and unverified work
Play rejected EditableMesh with: EditableMesh is not accessible. Go to the Security Tab in Experience Settings to enable this API.
User was asked to enable File > Experience Settings > Security > Allow Mesh / Image APIs and save. No confirmation received during this turn.
After enabling, restart Play and verify showroom, eight colors, race visual alignment, spinning wheels, seated avatar visibility, respawn and another client. New mobile/controller layouts and hardware performance are not verified. Runtime EditableMesh has memory/permission requirements; static uploaded meshes and LODs remain the preferred production asset pipeline. No publish or place-save proof was obtained.

## Successful runtime retest
Mesh permission now works. Client then exhausted dynamic mesh memory. Added tools/optimize_apex_runtime.py (44,506 to 9,772 triangles) and converted each constructed EditableMesh to FixedSize storage, freeing its dynamic allocation. Detailed Blender files unchanged. Fresh Play: showroom Ready true, 26 car parts loaded; clicked Garage > Paint and verified Crimson color on body; clicked Race > Enter Race, confirmed ApexVisual with 26 parts and seated humanoid; client error log empty. This is one-client spawn/paint verification, not a complete driving or multiplayer test.
