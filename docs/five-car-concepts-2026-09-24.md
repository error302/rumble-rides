# Five original Rumble Rides car concepts

Style: stylized 3D with readable silhouettes, glossy paint, simplified materials and separate wheel assemblies. These are concept meshes, not completed production/game-ready vehicles. No branded replicas.

| Concept | Identity | Distinguishing geometry |
|---|---|---|
| Comet | Rally hatch | Short body, tall rear cabin, circular lamps, rally lights and mudflaps |
| Ironclad | Muscle coupe | Long hood, broad shoulders, hood scoop, four round lamps and ducktail |
| Vesper | Wedge supercar | Low nose, compact canopy, side scoops, engine louvers and wing |
| Nomad | Desert runner | Lifted sill, large wheels, roof rack, cargo box, light bar and bullbar |
| Apex Sprint | Club racer | Curved compact coupe body, bonnet vent and race wing |

Files: build/assets/concept-fleet. The combined RumbleRides_ConceptFleet.blend provides a review scene; each numbered car has its own .blend, .fbx and .glb. The script tools/build_five_concepts.py builds in a factory-startup background process; tools/verify_concept_fleet.py reimports GLBs, verifies triangle counts, finite geometry, four wheel pivots and bounding dimensions, and writes individual usable Blender asset scenes. Run both scripts in that order. The open user scene is preserved by appending a separate fleet scene.

Visual review found through-width wheel-arch cuts on the first pass; revised to short outer-fender cutters before delivery. Further work: refine panel transitions and wheel arches at close range; add UVs, LODs, collision proxies and animation rigs; integrate approved cars into Roblox and validate mobile performance.

Roblox retest after restart: the client still reports EditableMesh is not accessible in place 135666456473770. Studio was stopped in Edit mode. This fleet has not been installed in the playable game and no publish was performed.
