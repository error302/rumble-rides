# Apex Coast — System Architecture

**Version:** 0.2.0 (Alpha Foundation)  
**Date:** 2026-09-29  
**Platform:** Roblox Engine (Luau `--!strict`)  

---

## 1. High-Level Overview

Apex Coast is built around a client-authoritative responsive driving loop backed by server-authoritative race rules, checkpoint verification, and player progression.

```
┌─────────────────────────────────────────────────────────────┐
│                       CLIENT RUNTIME                        │
│                                                             │
│  [VehicleController] ──> Local Physics & Multi-Camera       │
│  [RaceHUD]           ──> Telemetry, Speedo, Lap Clock, Map  │
│  [MainMenu]          ──> GT-style Responsive Shell & Garage │
│  [EffectsController] ──> Dynamic Vignette, FOV, Drift Smoke │
│  [ApexVehicles]      ──> EditableMesh PBR Body & Wheel Spin │
│  [Soundtrack]        ──> Spatial Engine & Ambience Audio    │
└──────────────┬───────────────────────────────▲──────────────┘
               │ RemoteEvents                  │ RemoteEvents
               ▼                               │
┌──────────────────────────────────────────────┴──────────────┐
│                       SERVER RUNTIME                        │
│                                                             │
│  [RaceManager]           ──> State Machine (8 States)       │
│  [CheckpointService]     ──> Ordered Sector & Lap Timing    │
│  [VehicleSpawnerService] ──> Grid Spawning & Net Ownership  │
│  [PaintService]          ──> Livery / Palette Replication   │
│  [VoiceChatManager]      ──> Proximity Driver Spatial Voice │
│  [PlayerDataService]     ──> Profile & Currency Persistence │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. Directory & DataModel Structure

```
ReplicatedStorage/
  ApexCoast/
    Shared/
      ApexTheme.luau         -- Color tokens, typography, UI factory helpers
      Config.luau            -- Race timing, lap limits, player quotas, 8 states
      TrackDefinitions.luau  -- 10 master circuit registries & sector data
      WorldRegions.luau      -- 10 open-world biomes, lighting & ambiance
      VehicleStats.luau      -- Physics coefficients, tuning parameters (KSW_K1)
      RaceDisplayMath.luau   -- Pure telemetry conversions (km/h, lap splits)
      PaintPalette.luau      -- PBR livery swatch definitions
      ApexVisual.luau        -- EditableMesh runtime supercar constructor
    Remotes/
      RaceStateChanged       -- Broadcast state machine transitions
      CountdownTick          -- 3, 2, 1, GO! gantry signals
      ProgressUpdated        -- Live lap, sector, rank & delta timing
      RaceFinished           -- Official podium & finish rank results
      JoinRace / JoinStatus  -- Grid entry handoff protocol
      SelectPaint            -- Livery customization synchronization

ServerScriptService/
  ApexCoastServer/
    ApexCoastMainServer (init.server.luau)
    Services/
      RaceManager.luau
      CheckpointService.luau
      VehicleSpawnerService.luau
      VehicleAppearance.luau
      PaintService.luau
      VoiceChatManager.luau

StarterPlayer/
  StarterPlayerScripts/
    ApexCoastClient/
      MainMenu.client.luau
      RaceHUD.client.luau
      VehicleController.client.luau
      EffectsController.client.luau
      ApexVehicles.client.luau
      Soundtrack.client.luau

ReplicatedFirst/
  ApexCoastBoot/
    Loading.client.luau
    FrontendKit.luau
    FrontendLayout.luau
    CircuitMotion.luau
    CarShowroom.luau
```

---

## 3. Authority Model

- **Server Authoritative**: Race state transitions, checkpoint order validation, lap timing, finish ranking, vehicle grid placement, currency, and save data.
- **Client Authoritative**: Steering, throttle/brake inputs, camera positioning, local tire smoke, speedometer interpolation, and local UI state.
- **Anti-Tamper Principle**: Clients never report lap completion, finish times, or rewards directly. Checkpoints must be crossed sequentially with valid timing intervals.

---

## 4. Race State Machine

```
IDLE
 └──> QUEUING
       └──> FORMING_GRID
             └──> COUNTDOWN (3, 2, 1, GO!)
                   └──> RACING
                         └──> FINISHING
                               └──> RESULTS
                                     └──> CLEANUP ──> IDLE
```
