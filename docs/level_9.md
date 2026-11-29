# Level 9 — Knossos

Knossos follows [Atlantis](level_8.md). The six-part route goes from Cretan
foothills to the Palace of Knossos, with olive groves, mountain ridges, red
Minoan columns, cream limestone, and blue frescoes. The palace gate leads to
[the Labyrinth](level_10.md).

![Theseus faces a Bronze Bull outside a painted Minoan portico](level_9_preview.png)

## Route

The 5,760×352-unit world starts at (48, 280), has twenty raised terraces, and
ends at the palace gate at (5632, 280). The highest landing is y=184. Normal
jumps and base movement speed reach every required landing.

| Area | World X | Encounters and terrain |
| --- | --- | --- |
| Cretan Foothills | 0–959 | Raider, first spike pit, Telchine on the stairs, and a Bronze Bull. |
| North Portico | 960–1919 | First fire bank, two Peltasts, a pit below the portico, and a Telchine. |
| Bull Court | 1920–2879 | Bronze Bull, ground-level pit, Peltast on the stairs, and second fire bank. |
| Grand Staircase | 2880–3839 | Raider, Peltast, recovery flask, and a Bronze Bull on the highest court. |
| Fresco Terrace | 3840–4799 | Telchine on the descent, spike pit, Raider, final fire bank, and a Peltast. |
| Palace of Knossos | 4800–5759 | Telchine, flask, final spike pit, Raider, and the elite Bronze Bull guarding the Labyrinth. |

## Enemies and healing

| Enemy | Count | Health / score each | Counter |
| --- | ---: | --- | --- |
| Bronze Bull | 4 | 4 / 250; palace guard has 5 health | Jump the committed charge, then counter during recovery. A downward thrust onto its back can stagger it. Riding is optional. |
| Peltast | 5 | 2 / 100 | Duck its one javelin throw along a clear, level lane. After throwing, it closes for melee jabs. |
| Raider | 4 | 2 / 100 | Bait the committed sword lunge and counter during recovery. |
| Telchine | 4 | 2 / 100 | Retreat or jump its quick held-trident jab. It never throws. |

All seventeen enemies receive Level 9 difficulty tuning. Only the palace Bull
must be defeated to open the exit. The maximum combat score is 2,300. Two
flasks at (3296, 200) and (5056, 280) each restore two health, up to five;
full health leaves a flask available for later.

## Fire jets and spike pits

The fire banks use the shared kiln controller with individual timings. Embers
warn before the flames rise. Cross after a burst ends.

| Fire bank | World X | Quiet / warning / burst (seconds) |
| --- | --- | --- |
| Portico | 1056–1136 | 2.4 / 0.9 / 1.7 |
| Staircase | 2784–2872 | 2.2 / 0.85 / 1.9 |
| Fresco | 4528–4608 | 2.0 / 0.8 / 2.1 |

All pits have real recessed floors at rim y=280. Jump from the lip while
moving to cross; no speed-potion boost is required. Falling costs one health and
leaves Theseus in the pit. Move toward a wall, then jump out.

| Pit | Left X | Width / depth |
| --- | ---: | --- |
| Foothill | 384 | 36 / 22 |
| Portico | 1552 | 40 / 24 |
| Court | 2464 | 36 / 24 |
| Fresco | 4208 | 44 / 24 |
| Palace | 5120 | 40 / 24 |

## Countdown and progression

Each attempt starts with full health and 2:00 on the countdown. Each hit that
costs health also takes two seconds off the clock. Pause, app interruptions,
temple entry, ads, and results freeze the clock. Death or timeout opens Hades;
Retry Level, Replay, and title Load restart the foothills with the score carried
in from Atlantis. Enemies and flasks reset. There are no checkpoints.

Defeat `BronzeBullPalace` to raise the grille, then enter the palace. A ready
mobile interstitial appears before results; unavailable ads are skipped.
**Continue to Level 10** then opens the Labyrinth directly. Desktop and web
skip ads. Session progress is held in memory; high scores persist separately.

## Artwork and music

`scenes/levels/level_9_geometry.gd` renders one continuous Cretan valley behind
four painted Minoan porticos, five olive groves, and five limestone walls.
Landmarks stay grounded on their landings. The exit portico has a bronze grille
that opens when its guard falls. Bright limestone caps mark solid terrain.

The landscape and portico are in `assets/art/backgrounds/knossos/`; reusable
groves and masonry come from earlier levels. The landscape uses desktop/mobile
GPU compression and currently imports with mipmaps. The transparent portico
stays lossless. Shared native, 720p, 540p, and simulator-preview profiles apply.
The soundtrack `assets/audio/music/March_on_Olympos.mp3` starts and loops from
0:00. See the [music credits](../README.md#credits).

## Play and validation

```sh
tools/play_level.sh 9
tools/play_mobile.sh 9
tools/play_mobile.sh 9 --mobile-render=540
godot --headless --path . --script res://tests/level_9_smoke.gd --fixed-fps 60
godot --headless --path . --script res://tests/level_9_smoke.gd --fixed-fps 60 -- --mobile-controls
godot --path . --script res://tests/scenery_art.gd --fixed-fps 60
```

The wrappers import new assets before launching. For direct test runs after
adding assets, first run `godot --headless --path . --editor --import`.
Missing imported artwork can prevent the world script from loading and leave
the HUD above an empty scene; import and restart instead of changing terrain.

The smoke suite checks Atlantis→Knossos→Labyrinth progression, supported
encounters, looping music, the palace grille, and a complete normal-speed route
through the pits, terraces, and fire banks with combat isolated. The shared
scenery check covers camera bounds and independent landmarks across all ten
levels. Desktop touch simulation does not establish native phone performance.
