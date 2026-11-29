# Level 3 — The Sacred City

A 5,760×320-pixel ancient Greek town with warm plaster houses, terracotta roofs,
blue doors, shuttered windows, columned temples, colonnades, cypress trees, and
amphorae. Background buildings use muted colors; the bright marble caps of the
foreground streets and terraces identify the walkable surfaces.

![Views from the route](level_3_preview.png)

## Cinematic scenery

One continuous city landscape supplies the distant roofs, temples, and hills.
Fourteen complete transparent landmarks establish the route: six plaster
workshops, five shaded stoas, two olive/cypress groves, and one ruined colonnade.
They remain fixed to the original landings while the distant city scrolls at
10% of horizontal camera travel and 25% of vertical travel. The 2,172×724
painting is displayed at 864×288 world units, preserving its natural proportions
and covering the full camera range without wrapping or blending.

Cut-stone masonry covers the thirty terraces. Existing amphorae
and the temple exit retain their positions and behavior.
No collision shapes, movement, encounters, or attack timing change.

Standing scenery uses measured painted bases from `scenery_grounding.gd`, with
one world pixel of overlap at the ground. This closes transparent-padding gaps
under trees, ruins, pots, columns, and waystones while preserving their artwork
and collision layout. See the [ground-contact regression](performance.md#scenery-ground-contacts).

## Kiln vents

Three flame banks span x=128–208 at the City Gate, x=1784–1864 in the Potters’
Quarter, and x=4480–4560 in the Processional Courts. Each uses the existing
kiln cycle: vents glow for 0.8 seconds, flare for one second, and cool for
2.7 seconds. Wait for the flames to die down before crossing. All three sit
on flat terrain, with clear space before and after the vents.

## Route

| Area | World X | Route and encounters |
| --- | --- | --- |
| City Gate | 0–959 | A street-level Hoplite, then Peltast and Spartoi encounters on the first short climbs. The workshop terrace gives a clear approach to the first Lamia. |
| Potters' Quarter | 960–1919 | Lamia on a broad 320-pixel workshop landing, descending streets, a Spartoi, and a Peltast before the agora. |
| Agora Terraces | 1920–2879 | Two Hoplites along the colonnade route, and a Lamia on a 256-pixel landing. |
| Temple District | 2880–3839 | Ascending marble terraces with Peltast and Spartoi encounters, then a Lamia near the highest temple landing and a stepped descent. |
| Processional Courts | 3840–4799 | A raised Peltast, an open Spartoi court and a Lamia landing extend the procession. |
| Acropolis Approach | 4800–5759 | Peltast descent guard, Spartoi, final Lamia landing, and the Hoplite guarding the temple exit. |

## Movement and enemies

Lamia now matches the other characters' cinematic 3D-style artwork across eight
idle, windup, long-strike, retreat, protective-coil, and recovery poses. Her tail
anchor, world size, collision shapes, and attack timing are unchanged. Review
the poses or fight her with `godot --path . res://scenes/reviews/lamia_review.tscn`.

Thirty terraces form eighteen uphill jumps, open courtyards, and descending
steps. Upward steps rise 16 pixels; downward steps drop 16–32 pixels. The highest
landing is y=152, 128 pixels above the street. Connected high terraces prevent
narrow gaps from trapping the player. The street catches missed jumps at lower
ledges, and the camera follows the taller route vertically.

There are four Hoplites, five Peltasts, five Spartoi and five Lamia, nineteen total. Each has two health points,
except HopliteAcropolisGuard: gate guards from this level on are elites with three.
Lamia and Hoplites award 150 points; Spartoi and Peltasts award 100, for a maximum
combat score of 2,350. Earlier fights can be bypassed; the temple Hoplite must be
defeated to open the exit.

| Enemy | Role and counter |
| --- | --- |
| Lamia | Coils on a broad platform, telegraphs a long melee strike, then withdraws into invulnerable coils. Bait the strike and retreat, jump it, or move behind her locked facing. Wait for the coils to open before counterattacking. |
| Hoplite | Reuses the crouch, rise, march, and spear thrust behavior. Avoid body contact after he stands; time sword hits while he is exposed. |
| Spartoi | Reuses Raider's committed sword lunge. Bait the windup and counter during recovery. |
| Peltast | Throws one javelin per life along a clear, level firing lane. Duck during the windup to let it pass overhead. After throwing, closes in for melee jabs; retreat or jump the jab and counter during recovery. |

Lamia's workshop, agora, and temple landings provide room to back out of her
68-pixel engagement range. Her protective retreat and guard last 0.83 seconds, followed
by an exposed recovery and idle cooldown. The final Lamia is on a 192-pixel
landing. No new controls or additional enemy variants are added.

## Recovery and progression

Four health flasks restore two health each.

Every attempt starts at the level entrance with full health and a **2:00 countdown**.
Each hit that costs health also takes two seconds off the clock.
The timer turns red for the final 30 seconds. It freezes during pause, app
interruptions, temple entry, and completion. Running out of time opens Hades,
just like a fatal hit. **Retry Level** there restarts the entire level, including
all enemies and flasks, and restores the score carried in from earlier levels.
There are no checkpoint shrines or mid-level saves.

The title's **Load** button restarts the current level from its entrance
once Level 2 or later has been reached in this session. Replay also resets the
level and countdown. New Game resets the campaign and score to Level 1.
Session progress is held in memory; high scores are saved separately on disk.

Defeating HopliteAcropolisGuard unlocks the temple at (5712, 280). Theseus climbs
the steps and fades into the doorway before any ready mobile ad and the Level 3 completion menu. Replay
Level restarts the town; New Game explicitly clears the run and starts Level 1.
Completion also offers **Continue to Level 4**, entering the
[Troy’s fortifications](level_4.md) and starting a fresh countdown.

## Editing and validation

Run from the repository root. The play-test launchers import changed assets;
before running test scripts directly, run
`godot --headless --path . --editor --import`.

`scenes/levels/level_3_layout.gd` owns the route, patrols, time limit, flasks, and tips.
`level_3_geometry.gd` creates the authored terrain collisions and renders the
cinematic city, including editor previews. `assets/art/backgrounds/level_3/`
contains `city_landscape.png`, complete `workshop.png` and `stoa.png` cutouts,
city masonry, and the existing amphora. Groves and colonnades reuse Level 1 art.
The stone caps and temple facade reuse Level 1's art. The facade keeps its
bronze bars synchronized with unlocking, including paused temple entry. The scene
inherits the existing HUD, pause menu, level countdown, and temple entry flow.
The shared controller registers Lamia and labels Continue for the next level.

```sh
tools/play_level.sh 3
tools/play_mobile.sh 3
godot --headless --path . --script res://tests/level_3_smoke.gd --fixed-fps 60
godot --headless --path . --script res://tests/level_3_scenery.gd --fixed-fps 60
godot --headless --path . --script res://tests/lamia_behavior.gd --fixed-fps 60
```

The integration test checks Level 2→3 progression, the automatic entrance
retry point, title restart, actual death/reload, placement of all nineteen enemies,
Lamia activation on her platform, flask healing, rollback of
level defeats and score, camera scrolling, temple entry, completion,
replay, and New Game. Combat is isolated during the route traversal, which uses
normal movement and eighteen jumps to reach the exit in about 62 simulated
seconds. The scenery check sweeps the full route, verifies one continuous landscape
and fourteen complete landmarks, covers street level and the highest landing,
and checks authored terrace collisions, paused gate updates, and isolation
from the other levels.
Combat difficulty and first-clear pacing still need a human playthrough.

## Route length and music

The route spans 5,760 world units across six 960-unit areas. Music starts and
loops at the configured offset: Ancient Temple, from 0:20.5.
The source recording is unchanged; replaying the same level keeps the track
playing. See the [music credits](../README.md#credits).
