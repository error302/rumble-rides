# Gameplay reference pass — September 24

## Installed in Studio

Added BUMPER as the fourth camera (C / gamepad Y / camera button) with a forward
road-level eye, road-height sampling and direct vehicle tracking. Camera switches
snap to the new preset so the view does not fly through the car. HUD accents are
red with translucent neutral panels; the circuit map background is transparent.
Fresh Play check selected BUMPER via three C presses, remained seated, and logged
no client errors. Source readback matched both changed local scripts.

Client backup: `ServerStorage.GameplayReferenceBefore_1790199681`.

Added a first forest section with free Creator Store asset 73454171742334,
"Big Realistic Pine tree" by StoneSymmetry. Two mesh parts per instance; no scripts
were found in the imported model. Stored template: ServerStorage.PineVisualCandidate.
99 trees remain after excluding 17 overlaps with pit/grandstand structures;
304 nearby primitive tree parts were archived. Brighter afternoon lighting is
installed. Backup: ServerStorage.ReferenceForestBefore_1790200476, including old
lighting attributes. The forest is non-colliding and does not alter road physics.
Mesh loading and an Edit viewport capture were checked; phone rendering cost and
a fresh full race after the forest update remain unverified.
Final fresh Play also loaded all 99 trees, entered the race, selected BUMPER via
keyboard and returned an empty client error log. The captured gameplay still
shows sparse ground cover and remaining block trees beyond the updated section.

Replay: BuildReferenceForest then RefineReferenceForest, after the pine template
has been imported. For rollback, remove/archive ReferenceForestSlice, restore
the archived FirCrown/FirTrunk parts to AlpinePresentation and restore the lighting
attributes from ReferenceForestBefore. Do not move its archived pine models back.

## Blender output — work in progress

`build/assets/gt-coupe/RR_GT_Coupe.blend`, `.fbx`, `.glb`, front-review.png and
rear-review.png were created using a separate factory-startup Blender process.
Existing Blender models and the open user's scene were not overwritten.

The original coupe study has body shell with cut wheel openings, canopy/glazing,
mirrors, separate wheels/pivots, brakes, splitter, diffuser, wing and lamps.
It is not a finished production car: front openings intersect the body, panel
shading, livery, proportions and material response need another pass. It does
not yet meet the supplied GT7 visual benchmark. Do not replace the race car yet.

GLB re-import passed: 142 meshes, 46,392 triangles, overall bounds approximately
2.455 x 4.860 x 1.469 metres, all four wheel pivot errors zero. This count is before
mesh consolidation and LOD work and is not a validated mobile budget. Blender's
thumbnail cache emitted a write warning; blend/export/render outputs were written
and the exported geometry re-imported successfully.

Rebuild: run tools/build_gt_coupe.py using Blender --background --factory-startup.
Verify: run tools/verify_gt_coupe.py with the same fresh-process options.

## Connection/import boundary

Blender is running, but no callable Blender MCP tool or listening server was
available. The installed blendertoolkit add-on also reported an aiohttp import
error in a separate non-factory inspection process. Factory-startup scripting
works independently. The user has been asked to start the Blender MCP sidebar
server. Studio MCP did not expose a usable AssetImportService local-file session;
the coupe has not been imported, fitted, road-tested or published.

Still required: a genuinely finished vehicle, denser layered forest/grass/rock
banks, realistic circuit assets/materials, camera motion testing, physical mobile
performance and side-by-side gameplay review against the preserved reference.
