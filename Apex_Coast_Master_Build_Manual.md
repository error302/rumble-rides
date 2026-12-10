# PROJECT APEX COAST / VELOCITY HORIZONS - MASTER BUILD MANUAL & ARCHITECTURE SPECIFICATION

**Project Working Titles:** Project Apex Coast / Velocity Horizons  
**Target Platform:** Roblox (PC, Console, Mobile)  
**Genre:** Premium Open-World Motorsport & Circuit Racing  
**Document Type:** Complete Master Specification, Architectural Blueprint, Asset Pipeline & Execution Manual  
**Version:** 2.0 (Post-Reference Vision Integration) — 2026-09-26  

---

## 0. THE CORE DIRECTIVE & VISUAL IDENTITY

This manual synthesizes the project's engineering standards and the visual/feature references from the master concept boards:
1. **Board 1 (UI, HUDs, Cockpit & Asset Pipeline):** Modern automotive luxury UI, seamless open world + racing views, high-fidelity first-person cockpit instrumentation, and a standardized 7-step Blender-to-Roblox production pipeline.
2. **Board 2 (Circuits & Open-World Map):** 10 distinct Grand Prix / sprint circuits (51.0+ km total track distance across 10 biomes) integrated seamlessly into a 30 km open-world road network with dynamic day/night cycles, dynamic weather, player hubs, garages, and live multiplayer events.

The non-negotiable standard is: **AAA discipline inside Roblox constraints.** The game feels premium because driving is tactile, network replication is rock-solid, visuals are cohesive and art-directed, UI is responsive, and performance is optimized across all devices.

---

# PART I — WORLD ARCHITECTURE & THE 10 CIRCUITS

## 1. Seamless Open World Topology ("Drive Anywhere")

The world is designed around an interconnected **loop-and-spoke multi-biome network** spanning ~30 km of drivable scale, connecting 9 major geographical regions:

| Region | Biome & Atmosphere | Key Landmarks & Roads | Integrated Circuits |
|---|---|---|---|
| **Solara Coast** | Tropical coastline, azure ocean, rocky cliffs, palm-lined boulevards | Coastal Highway, Cliffside Overlook, Resort Strip, Beach Marina | **#1 Apex Bay Circuit** |
| **Alpine Region** | High-altitude jagged peaks, snow-capped ridges, pine forests, mist | Mountain Pass switchbacks, Avalanche Tunnel, Summit Observatory | **#2 Valor Ring** |
| **Neon Metropolis** | Dense cyber-industrial cyberpunk skyline, towering glass skyscrapers, neon underglow | Multi-tier elevated highways, Grid Tunnels, Commercial Boulevards | **#3 Ember City GP** |
| **Jade Forest** | Ancient dense canopy, mossy boulders, river crossings, misty valleys | Serpentine River Road, Bamboo Grove S-bends, Temple Gate straight | **#4 Serpentine Valley** |
| **Karu Desert** | Arid sandstone canyons, sun-baked dunes, heat mirages, dust plumes | Desert Expressway, Salt Flats Speed Trap, Canyon Squeeze | **#5 Red Sands Circuit** |
| **Grand Plains** | Rolling green grasslands, golden fields, pastoral vistas, open horizon | Interstate Artery, Wind Farm Straights, Horizon Paddock | **#6 Horizon International** |
| **Volcano Island (Kairo)** | Smoldering caldera, basalt rock, volcanic ash, glowing lava flows | Caldera Rim Bridge, Magma Tunnel, Descent Switchbacks | **#7 Volcano Crest** |
| **Aeria / Skyline Heights** | Futuristic elevated skyways, mega-bridges, architectural flyovers | Skyway Overpasses, Glass Expressway, Anti-Gravity style banked flyovers | **#8 Skyline Heights** |
| **Tideport Harbor** | Heavy shipping terminal, cargo cranes, industrial containers, rail spurs | Freight Docks, Container Maze, Gantry Crane Straight | **#9 Harbor Run** |
| **Solstice (Night Circuit)** | Permanent twilight/night festival ground, ferris wheel, illuminated fairground | Festival Speedway, Neon Promenade, Carnival Ribbon | **#10 Nightfall Speedway** |

### Open-World Connecting Infrastructure
- **Outer Expressway Loop:** A 4-to-6 lane high-speed freeway encircling the entire island/continent, connecting Solara Coast, Grand Plains, Jade Forest, Neon Metropolis, and Tideport.
- **Mountain Passes & Hill Climbs:** Technical winding roads ascending through Alpine Region to Volcano Island over suspension bridges.
- **Hidden Roads & Scenic Viewpoints:** Off-the-beaten-path gravel and mountain routes rewarding exploration with secret garages, scenic viewpoints, photo-mode spots, and drift zones.
- **Fast Travel & Discovery:** Fast travel unlocks per district/hub only after the player drives through that district once.

---

## 2. Technical Profile of the 10 Master Circuits

```text
[1] Apex Bay Circuit     (Solara Coast)    - 5.8 km | 18 Turns | 2 DRS Zones | Coastal
[2] Valor Ring           (Alpine Region)   - 6.1 km | 16 Turns | 2 DRS Zones | Mountain
[3] Ember City GP        (Neon Metropolis) - 5.2 km | 17 Turns | 3 DRS Zones | City
[4] Serpentine Valley    (Jade Forest)     - 5.6 km | 15 Turns | 2 DRS Zones | Forest
[5] Red Sands Circuit    (Karu Desert)     - 6.3 km | 14 Turns | 2 DRS Zones | Desert
[6] Horizon International(Grand Plains)    - 5.4 km | 16 Turns | 2 DRS Zones | Plains
[7] Volcano Crest        (Kairo Island)    - 6.0 km | 17 Turns | 2 DRS Zones | Volcanic
[8] Skyline Heights      (Aeria)           - 5.9 km | 18 Turns | 3 DRS Zones | Futuristic
[9] Harbor Run           (Tideport)        - 5.1 km | 16 Turns | 2 DRS Zones | Harbor
[10] Nightfall Speedway  (Solstice)        - 5.7 km | 15 Turns | 3 DRS Zones | Night Festival
```

Every circuit features:
1. **Start/Finish Gantry:** High-visibility digital archway with starting lights, timing sensors, and sponsor branding.
2. **Paddock & Pit Lane:** Dedicated off-line pit lane with speed limit zones for future endurance/pit stop mechanics.
3. **DRS / Slipstream Zones:** Measured straights where overtaking assists / drafting aerodynamics provide speed boosts.
4. **Curbing & Runoffs:** FIA-grade red/white rumble strips, asphalt run-offs, and tire barriers with proper collision physics.
5. **Checkpoints:** Server-validated volumetric gates with directional dot-product vectors to prevent shortcuts or reverse driving.

---

# PART II — UI & UX ARCHITECTURE

## 3. Screen Specifications (Matching Visual Reference 1)

### 3.1 Main Menu
- **Top Header:**
  - Game Logo (Velocity Horizons / Apex Coast) with stylized brush-slash accent.
  - Wallet: Credits (Coins, e.g. `12,450`), Style Tokens/Gems (`320`), `+` purchase shortcut, Settings gear button.
  - Driver Profile Badge: Avatar thumbnail, Driver Name ("MoeKenya"), Level badge ("Level 12"), XP progress bar.
- **Left Navigation Rail:**
  - `PLAY` (Primary glowing accent button: "Jump into the open world").
  - `GARAGE` ("Customize your rides").
  - `WORLD` ("Explore & Events" — expandable to City, Beach, Mountains, Desert quick-hubs).
  - `RACES` ("Solo, Online, Time Trials").
  - `SETTINGS` ("Graphics, Controls, Audio").
- **Hero Presentation Area:**
  - 3D Viewport displaying the player's active customized car with active headlights, wet asphalt ground reflection, and driver character standing alongside in full racing suit/streetwear.
  - Background: Live 3D or pre-rendered panoramic sunset skyline of Kisiwa / Neon Metropolis.
  - In-world Billboard: *"DRIVE / EXPLORE / CUSTOMIZE / RACE / BE LEGENDARY"*.
- **Footer Carousel:**
  - Season Tracker: "SEASON 1: SUNSET CIRCUIT" with preview image.
  - Active Live Event: "EVENT: STREET LEGENDS" with special reward teaser.

### 3.2 Dynamic Loading Screen
- Fullscreen cinematic beauty render of high-speed coastal action.
- Central glowing game logo.
- Rotating Pro-Tips database: *"PRO TIP: Different cars handle differently. Try tuning your suspension for better control."*
- Progress bar with percentage readout (`LOADING WORLD... 72%`).
- Asynchronous asset pre-fetching (ReplicatedFirst handles initialization while assets load).

### 3.3 In-Game HUD — Free Roam View
- **Bottom-Left:** Circular GPS Minimap showing player blip, heading arrow, road splines, nearby players, speed traps, and race gateways.
- **Bottom-Right:** Semi-circular digital Tachometer & Speedometer:
  - Large digital speed readout in KM/H (e.g. `186 KM/H`).
  - Active Gear indicator (`5`).
  - Radial RPM sweep bar with redline warning flash.
- **Top-Right:** Active Objective / Quest Tracker:
  - Header: `Open World`
  - Checklist: `[ ] Explore the City`, `[ ] Find the Mountain Pass`, `[ ] Discover Hidden Events`.
- **Top-Center:** Ambient notifications (District entry announcements, drift score banners, speed camera flashes).

### 3.4 In-Game HUD — Circuit Racing View
- **Top-Left:** Telemetry cluster:
  - `LAP 1/3`
  - `TIME 00:00.000`
  - `BEST --:--.---`
  - Split delta (+/- seconds against current leader or personal best).
- **Top-Right:** Live Standings Leaderboard:
  - Stacked list of positions 1 to 6 (or up to 12) with position badges, player names, and avatar heads (e.g., `1. Player1`, `2. Shadow`, `3. DriftKing`, `4. MoeKenya`, `5. TurboTrey`, `6. Vortex`).
  - Live interval distance/time deltas.
- **Center Screen:**
  - 3-2-1-GO Countdown banners.
  - Checkpoint indicators and wrong-way warnings.
  - Race Finish / Results podium screen.
- **Bottom-Right:** Race-tuned Speedometer (KM/H, Gear, RPM, Handbrake/ABS/TCS status indicators).

### 3.5 First-Person Cockpit Camera & Interior Instrumentation
- Fully modeled 3D car cockpit with driver hands gripping the steering wheel (racing gloves).
- **Functional Digital Dashboard Display:**
  - Digital Speedometer (`210 KM/H`).
  - Digital RPM bar / shift lights.
  - Center console display showing GPS mini-map navigation.
- **Working Mirrors:** Rear-view mirror and side-view mirrors (using screen space/local cameras or high-performance reflection textures).
- Dynamic cockpit camera sway: Head tilts into corners, pitches back under hard acceleration, and dips forward under heavy braking.

---

# PART III — BLENDER-TO-ROBLOX 3D ASSET PIPELINE

Every production asset must follow the **7-Step Modeling Pipeline** defined on Master Reference Board 1:

```text
[1. CONCEPT] -> [2. BLOCKOUT] -> [3. DETAILED MODEL] -> [4. UV UNWRAP] -> [5. TEXTURING PBR] -> [6. RIGGING] -> [7. EXPORT TO ROBLOX]
```

### Detailed Pipeline Stages:
1. **Stage 1 — Concept & Blueprint:**
   - Orthographic front, rear, side, and top reference blueprints.
   - Original fictional designs adhering to copyright-safe design language (avoiding trademarked grilles, headlights, or badges).
2. **Stage 2 — Blockout:**
   - Simple low-poly primitive blockout to lock wheelbase, track width, cabin volume, and wheel radius.
   - Immediate scale-test in Roblox Studio against human avatars and road widths.
3. **Stage 3 — Detailed Model & Topology:**
   - Hero mesh modeling with clean quad-dominant edge flow along character lines.
   - Mesh separation into functional parts: BodyShell, Hood, Trunk, LeftDoor, RightDoor, InteriorCockpit, SteeringWheel, Wheel_FL, Wheel_FR, Wheel_RL, Wheel_RR, BrakeCaliper_FL..RR, Glass, LightGlass.
   - Target polycount budget:
     - LOD0 (Hero / Garage / First Person): 35,000 – 55,000 triangles.
     - LOD1 (Mid-distance racing): 18,000 – 25,000 triangles.
     - LOD2 (Traffic / Far stream): 5,000 – 10,000 triangles.
4. **Stage 4 — UV Unwrap:**
   - 0 to 1 UV space packing with consistent texel density.
   - Mirrored symmetrical bodywork for optimal texture resolution.
   - Dedicated UV space for liveries and custom paint mask decals.
5. **Stage 5 — Texturing (PBR):**
   - Texture maps authored for Roblox `SurfaceAppearance`:
     - `ColorMap` (Albedo / Base Color)
     - `NormalMap` (Tangent space normals for micro-details, seams, grilles)
     - `RoughnessMap` (Specular gloss to matte paint, carbon fiber, leather)
     - `MetalnessMap` (Bare aluminum, chrome, painted steel)
   - Dynamic paint system: Body paint is modulated via `Color3` / SurfaceAppearance tinting so players can customize paints without downloading separate 2K textures.
6. **Stage 6 — Rigging (Vehicles & Drivers):**
   - **Vehicle Rig:** Root `Chassis` bone / primary part with `SteeringWheel` hinge, functional suspension constraint points, and 4 wheel hubs.
   - **Driver Rig:** R15 / custom operator armature with seated driving animation clips, gear-shift animations, and head-look tracking toward apex corners.
7. **Stage 7 — Export & Roblox Optimization:**
   - Coordinate system: -Z Forward, Y Up. Scale: 1 unit = 1 stud (or converted from meters at 1m = 3.57 studs).
   - Collision geometry: Simplified `CollisionHull` (Compound box/convex hulls) tagged `CanCollide = true`, while high-poly visual meshes are tagged `CanCollide = false`, `CanTouch = false`, `CanQuery = false`.
   - Exported as clean FBX / GLB with embedded textures and LOD groups.

---

# PART IV — TECHNICAL ARCHITECTURE & SYSTEMS

## 4. Roblox DataModel & Service Hierarchy

```text
ReplicatedStorage/
  ApexCoast/
    Shared/
      Config/
        VehicleDefinitions/      -- Handling data, gears, suspension curves
        TrackDefinitions/        -- 10 circuits, checkpoints, lap counts, DRS zones
        WorldRegions/            -- Biome weather presets, soundscapes
      Utilities/
        MathHelper.luau
        SplineUtility.luau
      RumbleTheme.luau           -- Modern luxury UI theme colors, typography
    Remotes/
      Race/                      -- JoinQueue, LeaveQueue, CheckpointHit, FinishRace
      Vehicle/                   -- SpawnVehicle, CustomizeVehicle, TuneVehicle
      Profile/                   -- SyncProfile, PurchaseItem
      Social/                    -- PartyInvite, PartyLeave, VoiceStateChanged

ServerScriptService/
  ApexCoastServer/
    Bootstrap.server.luau
    Services/
      PlayerDataService.luau     -- ProfileService / DataStore2 with Schema v1
      VehicleService.luau        -- Server-authoritative spawner & tuning validator
      RaceService.luau           -- 10 circuit state machines, DRS validation, timing
      WorldEventService.luau     -- Day/night cycles, dynamic weather manager
      AntiExploitService.luau    -- Velocity, teleport, and checkpoint validation
      EconomyService.luau        -- Credits, Style Tokens, idempotent receipt processor
      VoiceChatService.luau      -- Proximity voice manager with audio fallbacks

StarterPlayer/
  StarterPlayerScripts/
    ApexCoastClient/
      Bootstrap.client.luau
      Controllers/
        VehicleController.luau   -- Raycast/Constraint physics, local input, assists
        CameraController.luau    -- Chase, Cockpit, Hood, Orbit, Cinematic cameras
        RaceController.luau      -- Client HUD telemetry, split times, race audio
        UIController.luau        -- MainMenu, Garage, Shop, FreeRoam HUD
        InputController.luau     -- Keyboard, Gamepad, Touch/Mobile steering
        AudioController.luau     -- Dynamic engine pitch, tire screech, wind, reverb

Workspace/
  World/
    Terrain                      -- Smooth terrain for mountains, sand, water
    Districts/                   -- Streaming-enabled regional folders
      SolaraCoast/
      AlpineRegion/
      NeonMetropolis/
      JadeForest/
      KaruDesert/
      GrandPlains/
      VolcanoIsland/
      AeriaSkyline/
      TideportHarbor/
      SolsticeFestival/
    Circuits/                    -- 10 Track models with visual road + checkpoint nodes
    RoadNetwork/                 -- Interconnecting freeways, bridges, tunnels
    EventEntrances/              -- 3D world gateways to trigger race queues
    PlayerHubs/                  -- Garages, dealerships, social meet parking lots
```

---

## 5. Vehicle Physics, Handling & Cockpit Systems

### 5.1 Physics Model
- **Hybrid Constraint/Raycast Suspension:** 4 spring-damper cylindrical/spring constraints or 4 raycasts per frame calculating wheel contact, slip angle, and normal force.
- **Local Network Ownership:** When a player enters their vehicle, `Chassis:SetNetworkOwner(player)` ensures instantaneous steering and acceleration response without network latency.
- **Driving Assists Matrix:**
  - **TCS (Traction Control System):** Cuts engine torque when wheel slip velocity exceeds threshold.
  - **ABS (Anti-lock Braking System):** Pulses brake force when wheel rotational speed hits zero while ground speed > 0.
  - **ESP (Electronic Stability Program):** Applies counter-yaw moment if vehicle slip angle deviates sharply from steering intent.
  - **Steering Assist:** Speed-sensitive steering angle decay (higher speed = lower max steering lock to prevent spinouts).
- **Assists Presets:** `Comfort` (Full assists, auto-countersteer), `Sport` (Moderate slip allowed, late TCS), `Pro` (Assists off, full manual control).

### 5.2 Cockpit Camera & Instrumentation Controller
- Dynamic camera anchored to a `CockpitCameraPart` inside the cabin.
- Real-time updates to SurfaceGui or 3D needles on the dashboard:
  - `DigitalSpeedometer.Text = tostring(math.floor(Chassis.AssemblyLinearVelocity.Magnitude * 3.6 / 3.57))` (km/h)
  - `GearIndicator.Text = tostring(CurrentGear)`
  - `TachometerNeedle.Rotation = (CurrentRPM / RedlineRPM) * 240`
  - `MiniMapFrame.Image = CurrentDistrictTileMap` with local GPS heading rotation.

---

## 6. Race State Machine & Server-Authoritative Integrity

```text
[IDLE / OPEN-WORLD]
       |
  (Enter Event Gate / World Queue)
       v
   [QUEUED] (Solo or 2-12 Multiplayer Lobby)
       v
[FORMING GRID] (Teleport to Starting Grid, Freeze Controls, Camera Sweep)
       v
  [COUNTDOWN] (3 - 2 - 1 - GO!, Engine Revving, Camera Transition)
       v
    [RACING]
       |---> Checkpoint Validation (Ordered, plausible time, directional dot product)
       |---> Lap Counter (1/3, 2/3, 3/3)
       |---> DRS Zone Activation (Active if within 1.0s of car ahead in detection sector)
       v
   [FINISHING] (Player crosses finish line -> records official server timestamp)
       v
    [RESULTS] (Podium display, XP & Credit payout calculation, Leaderboard update)
       v
   [CLEANUP] (Teleport back to open world paddock or garage)
```

### Checkpoint Anti-Cheat & Exploit Prevention
- Checkpoints are invisible directional volumes spanning the road width.
- To validate checkpoint $N$:
  1. Checkpoint $N-1$ must have been recorded for this racer.
  2. $\Delta t = t_N - t_{N-1}$ must exceed the theoretical maximum speed minimum time $\frac{\text{Distance}}{V_{\max}}$.
  3. Directional dot product: $\vec{V}_{\text{vehicle}} \cdot \vec{N}_{\text{checkpoint}} > 0$ (rejects reverse entries).
  4. Vehicle instance must match the registered racer chassis.

---

## 7. Economy, Progression & Social Architecture

### 7.1 Currencies
1. **Credits (CR - Earned):**
   - Earned through: Circuit races, open-world speed cameras, drift zones, exploration milestones, daily challenges, clean race bonuses.
   - Spent on: Purchasing new cars, performance upgrades (engine stages, turbos, racing tires, brake pads, suspension kits), cosmetic parts (rims, bodykits, paints).
2. **Style Tokens (ST / Gems - Premium & Special Earnable):**
   - Earned through: Leveling up, seasonal event achievements, or optional Robux purchase.
   - Spent on: Exclusive visual liveries, neon underglow, designer driver helmets/suits, luxury garage themes, photo mode filters.
   - **Zero Pay-to-Win:** Style Tokens cannot buy performance parts or faster vehicles that cannot be earned with normal Credits.

### 7.2 Social, Voice & Convoys
- **Convoys (Parties):** 2 to 6 players can form a convoy. Convoy members appear highlighted on the minimap, share fast travel destinations, and can queue into races together as a party.
- **Spatial Voice Chat:** Utilizing Roblox `VoiceChatService` with 3D audio rolloff in free roam, car meets, and paddocks. Text and visual chat remain fully supported so voice is never mandatory.
- **Car Meets:** Dedicated parking hubs at Solara Beach, Neon Metropolis Rooftop, and Apex Paddock where vehicle collisions are softened/ghosted, engines can be revved, and players can inspect each other's custom tunes and liveries.

---

# PART V — STEP-BY-STEP IMPLEMENTATION ROADMAP

```text
PHASE 0: FOUNDATION & STANDARDIZATION (Days 1–5)
  ├── 0.1 Normalize project architecture into ReplicatedStorage / ServerScriptService / StarterPlayer
  ├── 0.2 Establish shared Configuration (Themes, Remotes, Data Models)
  └── 0.3 Build a 1-Chassis Physics Vertical Slice & Greybox Test Track

PHASE 1: THE DRIVING VERTICAL SLICE & UI SHELL (Days 6–15)
  ├── 1.1 Complete Vehicle Controller (Raycast/Constraint, Assists, Audio)
  ├── 1.2 Multi-Camera System (Third-Person Chase, Dynamic First-Person Cockpit)
  ├── 1.3 Main Menu UI (Matching Reference 1: Play, Garage, World, Races, Settings)
  └── 1.4 Loading Screen with asynchronous asset preloading & Pro-Tips

PHASE 2: RACE ENGINE & MULTIPLAYER CHECKPOINTS (Days 16–25)
  ├── 2.1 Server-Authoritative Race Service (10 Circuit Definitions)
  ├── 2.2 Directional Checkpoint Validation & DRS Zone Logic
  ├── 2.3 Racing HUD (Lap, Time, Best, Split Times, Live Standings Leaderboard)
  └── 2.4 Multi-client Grid Formation, Countdown, and Results Lifecycle

PHASE 3: WORLD ROAD NETWORK & 10 CIRCUITS (Days 26–45)
  ├── 3.1 Generate Open-World Spline Network connecting the 9 Regional Biomes
  ├── 3.2 Implement Track #1: Apex Bay Circuit (Solara Coast)
  ├── 3.3 Implement Track #2: Valor Ring (Alpine Region)
  ├── 3.4 Implement Track #3: Ember City GP (Neon Metropolis)
  ├── 3.5 Implement Tracks #4 - #10 (Jade Forest, Desert, Plains, Volcano, Aeria, Tideport, Solstice)
  └── 3.6 Open World Event Entrances & Free-Roam Teleport Gateways

PHASE 4: GARAGE, CUSTOMIZATION & PERSISTENCE (Days 46–60)
  ├── 4.1 3D Garage Showroom Scene (360 Orbit, Lighting, Reflection Floor)
  ├── 4.2 Customization System (Paint, Materials, Wheels, Tuning Sliders)
  ├── 4.3 ProfileService / DataStore persistence (Credits, Owned Cars, Active Tunes)
  └── 4.4 First-Person Cockpit Customization (Steering Wheels, Dashboard Displays)

PHASE 5: BLENDER ASSET UPGRADE (7-STEP PIPELINE) (Days 61–75)
  ├── 5.1 Author 8 Original Fictional Launch Vehicles through the 7-Step Pipeline
  ├── 5.2 Author Detailed Cockpit Interiors for each vehicle class
  ├── 5.3 Modular World Kit generation (City buildings, highway barriers, palm trees, streetlights)
  └── 5.4 Character Racing Outfits & Seated R15 Driver Animations

PHASE 6: SOCIAL, VOICE, POLISH & LAUNCH READINESS (Days 76–90)
  ├── 6.1 Spatial Voice Chat integration & Convoy / Party System
  ├── 6.2 Dynamic Weather & Day/Night Cycle lighting transitions
  ├── 6.3 Performance Profiling (Instance Streaming, LOD verification, Mobile optimization)
  ├── 6.4 Ethical Monetization / Shop implementation (MarketplaceService integration)
  └── 6.5 Full QA Verification Matrix (Single-player, 12-Player stress test, Multi-device)
```

---

# PART VI — VERIFICATION CRITERIA & DEFINITION OF DONE

A milestone or feature is considered **DONE** only when:
1. **Handling Feel:** The vehicle drives with snappy, responsive arcade-sim feel, smooth steering recovery, zero physics glitches, and zero unintended rollovers.
2. **Camera Transitions:** Seamless switching between Chase, Wide, Hood, and Cockpit views with active dashboard gauges.
3. **Race Authority:** Laps and finishes are computed and validated exclusively by the server; impossible shortcuts or reverse driving are rejected.
4. **Multiplayer Stability:** 2 to 12 racers can form up on the grid, race through all checkpoints, and receive results simultaneously without replication lag or desync.
5. **Persistence Safety:** Player currency, owned vehicles, and custom paint/tuning configurations persist across joins, leaves, and server restarts without data loss.
6. **Performance:** Maintains stable 60 FPS on mid-range PC and 30+ FPS on mobile devices with streaming enabled and no memory leaks.
