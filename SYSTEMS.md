# PW2 → PW3 Systems Map

High-level analysis of how Pixel Wars II (VB6) is structured, what pw3 already covers,
and what still needs to be built.

---

## 1. How PW2 Works — System by System

### Game Loop

A fixed-timestep `Do/DoEvents` loop fires at 40 Hz (25 ms/tick).  
Each tick runs in order:

```
Counters → Input → Doodads → AI → Entities → Players →
GameMechanics → Commands → Sound → Draw → Debug
```

The important constraint: **AI and game-logic steps run independently, not per-unit per-frame**.
`C_CommandUpdateRatio = 25` means only 1 in 25 units processes AI per tick.
This was a performance hack but it produces a nice emergent "stagger" effect.

---

### Units — the core object

`Type_Unit` is a bag-of-structs, no methods, indexed in a 1-500 array.
Sub-structs:

| Sub-struct | What it holds |
|---|---|
| `Condition` | Exists flag, owner (`BelongsTo`), type (`Kind`), HP, status flags, cooldowns, cargo counts |
| `Orders` | Current `Action` enum, `Target` (class+ID union), `DestinationCoords`, signals (bitfield) |
| `Movement` | `Speed`, `Angle`/`VertAngle`/`Roll` (integer degrees), `Delta`, `Momentum` |
| `Experience` | XP, kills, veterancy level, derived stat modifiers |
| `AuxVars` | Screen-space draw coords, turret look angles, `JustFired` flag |
| `Coords` | World-space `{X, Y, Z: Single}` |

**Attachment system**: turrets and sub-components are separate unit slots with a `Master` index and `SubIndex`.
Their `Coords` are derived each tick by rotating the blueprint offset by the master's pitch/yaw/roll.
The master "owns" them; on master death, all attachments die too.

---

### Blueprints (`UnitConsts`)

Static array of `Type_UnitConsts` — immutable data loaded at startup, never changes during play.
Logically grouped into:

- **Abilities**: MaxHP, mass, quark capacity, can-cloak, can-deploy, gets-shot-down, XP weight, resistances
- **Weapon**: range bands (min/max/desired), cooldown, batch count, damage type, seeking, detonates-on-death
- **Movement**: MoveType (Ground/Air), MaxSpeed/MinSpeed, MedianAltitude, Rotation, PerpetuumMobile
- **Carrier**: is-carrier, capacity, unload scatter radius
- **Construction**: quark cost, build time, research tier required
- **Behavior**: AutoAcquisition, Sentinel, Defensive, Evasive, FlankingInitiative, FearsAA, AIUsage role
- **Attachments**: how many sub-units, what kind, relative offset

---

### Event Engine — unit "AI"

`ProcessEvent(unitID, eventType)` is a two-axis dispatch table (`Action × Event`).  
Events:

| Event | When fired |
|---|---|
| `RegularUpdate` | Every tick (staggered by `C_CommandUpdateRatio`) |
| `OnDestination` | Unit arrives at its destination |
| `DamageSuffered` | HP decreased this tick |
| `TargetDestroyed` | Unit the target slot pointed to was killed |
| `BulletFired` | After a shot leaves the barrel |
| `QuarkCollected` / `QuarkDroppedOff` | Harvester lifecycle |

`RegularUpdate` is the primary AI brain: it **reads** the current `Action` and **writes** `DestinationCoords` and `Target`.
It does NOT directly move units — it only sets intent.  
`OnDestination` drives state transitions: `MovingToBombPoint → Bombing`, `ParaMoving → ParaSeeding`, etc.

---

### Motion System

After the event engine sets intent, `SetUnitMotion_New` translates intent into per-tick `Delta` (displacement).
Steps:
1. Compute angle to `DestinationCoords`.
2. Rotate toward it at `Rotation` speed (capped per tick).
3. Accelerate/decelerate `Speed` toward `MaxSpeed` or 0.
4. Write `Delta.X/Y/Z`.
5. Apply `Momentum` (knockback from explosions, fades each tick).
6. Special cases: paradrop gravity, shot-down spiral, minimum-speed aircraft (perpetuum mobile).

Z-axis is altitude. Ground units have Z clamped at 0 with bounce physics.

---

### Firing & Damage

`TryToFire(unitID)` checks: target exists, target in range, cooldown expired, not cloaked.
If all pass: spawns a bullet at the unit's position, sets bullet velocity toward predicted target position.

Bullets are a separate pool (1-300). Each tick their `Delta` is applied, range checked,
and on collision `DamageUnit` is called.

Damage pipeline:
1. Apply per-type resistance multiplier from target's blueprint.
2. Armor bounce chance (reduces damage to 10%, generates ricochet VFX).
3. Critical hit chance (×8 damage, consumes bounce if not bounced).
4. Knockback momentum applied to target.
5. HP subtracted. If ≤ 0: check shotdown (air units only, chance to enter death spiral before removal),
   otherwise destroy immediately.

---

### Resource System (Quarks)

Quarks are floating pickup entities. They come from:
- Quark wells (passive spawn points on the map)
- Meteors (drifting sources)
- Unit death (scatters quarks proportional to unit value)

Workers (`Harvester = true`) auto-cycle:
`Standing → Harvesting → (reach quark) → ReturningHarvest → (reach reactor) → Harvesting`

Player quark totals tracked in `Player(n).Quarks`.
Cloaking costs quarks per tick.

---

### Strategic AI (`AIModule`)

Runs every 100 ticks per player. Three steps:

1. **EstimatePotential**: counts workers, military units, quark surplus, assigns an economy class.
2. **TakeAction**: based on potential thresholds and current `AIPersonMode`, queues commands:
   - spawn workers if below `AI_C_MinWorkers`
   - switch between Defense/Offense/Blitzkrieg modes
   - issue hunt/attack commands to role-tagged unit pools
3. **Role tags** (`Enum_UnitAIUsage`): each unit type declares its AI role in its blueprint
   (Tank, Artillery, Bomber, MobileAADefense, Kamikaze, etc.).
   The AI builds a "selection buffer" grouped by role and issues bulk orders per role.

---

### Squads

Up to 100 squads per player, up to 250 units per squad.
Squads are purely a player-control grouping — not used by the AI.
Used for: selection box results, number-key groups, formation commands.

---

### Doodads (VFX)

Chunk particles (debris), smoke rings, lightning arcs, flames, soil shrapnel (klonks).
Pure visual — no gameplay logic reads them.
Each type is a fixed pool ticked independently. Life counters drive fade-out and removal.

---

### Camera

World-space offset + zoom. Can optionally track a unit (`TrackingUnitID`).
No path smoothing — instant follow.

---

## 2. What pw3 Already Has

| Area | Status |
|---|---|
| Handle pool (`genmap`) for units/parts/factions | Done |
| `Unit` struct matching VB2 logical groupings | Done |
| `UnitDeclaration` (blueprint) with behavior, movement, construction | Done |
| Immutable rule-state vs mutable game-state memory split | Done |
| `Motor` union (`TankMotor` stub) | Stub |
| `Orders` with typed `Target` union | Done |
| `UnitStatus` bit_set | Done |
| Part hierarchy + `propagate_transform` | Done |
| `game_tick` loop structure | Done |
| Motion type dispatch (ActivelySteered / DeathSpiral / Paradrop) | Dispatch done, bodies empty |
| `tick_motor` (steering toward target coords) | Partial |
| Rendering adapter, camera, frame | Partial |

---

## 3. What Still Needs Building

Listed in rough dependency order.

### Core simulation (must-have for anything to work)

1. **Motor completion** — `TankMotor` needs: acceleration curve, rotation-before-move, destination-reached signal.
   Add `AirMotor` (minimum speed, altitude targeting, perpetuum mobile loop) only once ground is solid.

2. **Unit think / Event engine** — `unit_think_highlevel` is a stub. Needs:
   - `RegularUpdate` path: read `Action`, set `Target` and destination.
   - `OnDestination` path: action state transitions.
   - `DamageSuffered` / `TargetDestroyed` reactions.
   - Can be a plain `switch action { switch event { } }` table — no cleverness needed.

3. **Bullet pool** — fixed-capacity pool (or genmap), per-tick delta application, collision check against unit AABBs/radii.

4. **Damage resolution** — `damage_unit`: resistance lookup, bounce roll, critical roll, momentum knockback, HP decrement, death/shotdown dispatch.

5. **Firing** — `try_to_fire`: range check, cooldown, bullet spawn with predicted intercept.

### Resources

6. **Quark entities** — pool of pickup objects, spawned from wells/meteor/death.
   Harvester motor mode: seek nearest quark → move to it → collect → return to reactor → repeat.
   Player resource totals.

### Player + AI

7. **Faction/player state** — quark totals, reactor unit reference, tech level, color scheme. Already have `Faction` struct — needs expansion.

8. **Strategic AI** — runs on long interval (every N ticks). Minimal version:
   - Count own units by `AIUsage` role.
   - Decide Defense/Offense mode.
   - Issue bulk hunt/move commands to appropriate units.

### Squads (for player control)

9. **Squad system** — group assignment on selection, number-key recall, formation scatter on move command.
   Not needed for AI-only play.

### VFX

10. **Doodads** — chunk particles, smoke. Low priority; cosmetic only.

---

## 4. Key Design Differences to Preserve (VB2 → pw3)

| VB2 pattern | pw3 equivalent | Note |
|---|---|---|
| Array index `1..500` | `genmap.Key(Unit)` | Generation counter = no dangling references |
| `Kind: Byte` | `Blueprint: RefUnitDecl` | Typed, bounds-checked |
| `BelongsTo: Byte` | `Faction: Key(Faction)` | Can resolve to struct |
| `Condition.Flags` bitmask | `status: bit_set[UnitStatus]` | Named, exhaustive |
| `Target.Class + Target.ID` | `Target :: union{Key(Unit), vec3, vec2}` | Tagged union is cleaner |
| `Action` enum drives 2-axis dispatch | Keep `Action` enum, same dispatch structure | Proven to work |
| AI stagger (`CommandUpdateRatio`) | Stagger `unit_think` by `unit.key.index % N` | Keep; it's a feature not a bug |
| Attachment = separate unit slot | `Part` pool + parent index | Already done in pw3 |
| Blueprint = immutable at mission time | `pinned_memory` / `Rules` | Already done in pw3 |

---

## 5. Suggested Build Order for a Playable Demo

1. Motor (ground units move to a clicked position)
2. Event engine stub (Standing → Attacking when target acquired)
3. Firing + damage (units shoot and die)
4. Strategic AI shell (enemy spawns and hunts)
5. Quarks + harvester loop (economy runs)
6. Player controls + squads (selection, commands)
7. Air units + paradrop (MoveType = Flying)
8. VFX pass (doodads, smoke)
