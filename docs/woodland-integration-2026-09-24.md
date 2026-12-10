# Woodland GP race integration

Woodland GP is now the active open Studio test circuit. Glacier and the original
Woodland draft are preserved under ServerStorage.GlacierBeforeWoodland_1790202990.
Activation source: src/setup/ActivateWoodlandCircuit.luau.

Eight starting slots were raycast onto the new road; five ordered checkpoint
volumes use the existing three-lap race system. Boost pads and crates were cloned
onto the new route. 62 curb/rail pieces were removed at pit connectors and kept
in the backup. Track labels now read the active TrackName attribute in loading,
menu and HUD. The map uses the new route's actual road centers.

Fresh testing exposed a missing waiting-area SpawnLocation: menu-stage characters
could spawn over the old origin and lose HumanoidRootPart before joining. Added
a neutral solid paddock spawn at the new track. Fresh entry subsequently seated
the player and activated the driving camera. Keyboard driving moved approximately
504.89 studs with up-axis Y 0.99946; end-sample speed was only 0.167 studs/s, so this
is movement evidence, not a top-speed result or full-course test.

Vehicle recovery fixes:
- Retry client lookup when the model arrives before its chassis/PrimaryPart.
- Prefer the model of the actual occupied seat when old/new client models coexist.
- Always release the server spawn guard on completion or error.
- Move the living character to the replacement seat and retry bounded attachment.

The final fresh server test despawned and replaced a joined player's car, returned
a different live model and reseated successfully. Client confirmed Scriptable
camera and seated state, with no MessageError entries. Reproduction is in
tests/StudioVehicleRecovery.luau. Physical controller and multiplayer are untested.

Additional backups: TrackLabelsBefore_1790203078,
VehicleControllerBeforeReplicationRetry_1790203666, SpawnerBeforeRetry_1790204577.

Rollback in Edit: preserve the current RumbleRidesWorld separately, then move the
backup's GlacierWorld into Workspace and rename it RumbleRidesWorld. Restore
scripts from the named backups only if rolling back those fixes too. Never keep
two active worlds with the same name. Existing original terrain remains untouched.

Still unfinished: full three-lap drive and checkpoint crossing validation, pit
lane driving, checkpoint-safe pit route, artwork and vegetation for the new
location, full collision clearance, mobile performance, save and publication.
Woodland currently has geometry rather than the reference-quality environment.
