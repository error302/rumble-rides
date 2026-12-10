# 🏎️ RUMBLE RIDES — MASTER GAME DESIGN BIBLE

> **Theme**: *Mario Kart* speed meets *Wacky Races* Saturday-morning cartoon sabotage.  
> **Core Principle**: Driving feel > simulation. Slapstick sabotage > frustration. High replayability > feature bloat.

---

## 🏁 1. The Core Loop ("Zero Waiting Time")
1. **The Stunt Park Hub (Free-Drive)**: Players are *always* in their cars. While waiting for a race, they explore a stunt playground (ramps, destructible crates, loop-de-loops, coin rings).
2. **Dynamic Grand Prix Call (Every 150s)**: A 10-second countdown prompts players to join the starting grid. If solo, smart AI bots fill remaining slots.
3. **The Race (3 Laps of Chaos)**:
   - Mario Kart / CTR hop & drift mechanic with 3-tier mini-turbo sparks (Yellow -> Orange -> Purple).
   - Slapstick power-ups (Homing Rocket, Anvil Drop on 1st place, Boxing Glove Spring traps, Melee Club swings).
   - Auto-recovery: Cars never get stuck upside down; an accordion spring flips them upright in 0.4s.
4. **Podium & Junkyard Scrap**: Winners celebrate with goofy slapstick podium animations; all participants earn Scrap & Crate Keys to customize their cars.

---

## 🚗 2. Vehicle Driving Physics
- **Not a simulation**: Zero spinning out from gentle contact.
- **Snappy arcade feel**:
  - Instant throttle response, zero turbo lag.
  - Generous lateral grip during straightaways.
  - Holding **Drift** engages controllable power-slide with color-coded mini-turbo sparks.
  - Downforce and roll-stabilization so cars land on their wheels after ramps.
  - Squash & stretch mesh deformation on heavy impacts.

---

## 💥 3. Slapstick Power-Up Arsenal
- **Rumble Rocket**: Target-seeking cartoon missile; launches opponent into a 360 mid-air flip.
- **Anvil Drop**: Cast-iron 10-ton anvil drops on 1st place, flattening their car for 2s.
- **Spring-in-the-Box**: Rear-deployed boxing glove spring that catapults tailgaters 60 studs high.
- **Club Smash (Melee)**: Driver leans out and bashes nearby car, stealing 20% of their speed.
- **Dino Roar Shield**: Golden prehistoric aura destroying incoming missiles with ramming immunity.
- **Hamster Overdrive**: (6th-8th place catch-up) Flaming steamroller mode auto-steering at 200% speed.

---

## 🏎️ 4. The 5 Iconic Wacky Roster
1. **Car #1: The Boulder Mobile** (The Slag Brothers - Rock & Gravel) — Heavy brawler, club-swinging saboteurs.
2. **Car #2: The Creepy Coupe** (Gruesome Twosome) — Belfry roof with deployable bat-wing glider jumps.
3. **Car #3: The Compact Pussycat** (Penelope Posh) — Sleek pink speedster with perfume turbo jets.
4. **Car #4: The Mean Machine** (Baron Von Sneer) — Low-slung rocket with spiked wheels and magnet traps.
5. **Car #5: The Professor's Convert-a-Car** (Doc Gizmo) — Wheels fold into hover-jets over water shortcuts.

---

## 🛠️ 5. Technical Architecture
- **Server-Authoritative State**: Race progress, checkpoints, power-up rng, and race finish verified on server.
- **Client-Authoritative Physics**: Vehicle movement computed locally on the driver's client with network ownership for zero-latency handling across PC, Console, and Mobile.
