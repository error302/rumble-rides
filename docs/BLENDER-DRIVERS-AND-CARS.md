# Blender cars and operators

October 15, 2026. Operators are interpreted as the racers driving the vehicles.

## Delivered assets

`build/assets/racing-operators/RumbleRides_DriverTeam.blend` contains a rendered lineup of a new original helmeted driver design in five team colors. Each driver also has an individual `.blend`, `.fbx`, and `.glb` file named after its matching car. These are variants of one body design, not five distinct character sculpts.

`RumbleRides_CarsAndOperators.blend` pairs the drivers with the existing Comet, Ironclad, Vesper, Nomad, and Apex Sprint car concepts. The car source files in `build/assets/concept-fleet` were preserved and reused; this pass does not claim to have remodeled their bodies.

Drivers have helmet shells, visor seals and reflective visors, chin vents, hinges, paneled suits, belts, knee panels, gloves with thumbs, and boots. Each has 48 meshes, 15,756 triangles, and a 16-bone prototype skeleton. Current weighting is rigid per body segment. There are no authored animation clips, facial rigs, or verified Roblox avatar mappings.

## Evidence

`tools/build_racing_operators.py` builds assets in a separate background Blender process. The live Blender MCP socket was unavailable; the open application scene was not modified. `driver-lineup.png` and `cars-and-operators.png` were rendered and visually inspected.

`tools/verify_racing_operators.py` exports only the active asset scene, reimports each GLB, checks finite coordinates, expected mesh/bone counts, vertex weights, dimensions, and actual arm deformation. All five pass; results are in `roundtrip-verification.json`. Blender's generated bone-display helper meshes are excluded explicitly through bone custom-shape references. The exported GLBs contain 48 skinned meshes and one skin each. FBX export completed but its separate roundtrip remains untested.

## Remaining work

- Refine segmented suit joints and hand anatomy; the current designs remain prototypes.
- Fit the bodies and helmets inside each car, with hands on steering wheels and feet near pedals.
- Author idle, driving, steering, braking, and podium animations.
- Establish Roblox skeleton mapping and test imports, scale, materials, seated clearance, and animations in Studio.
- Create distance detail levels and measure scene cost on target mobile hardware.
- Improve the car bodies and interiors beyond their existing concept-level finish.

The assets are not installed in Roblox and do not yet satisfy the full racing-game production-quality goal.
