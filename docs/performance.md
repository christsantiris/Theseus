# Background builds and performance

This guide describes the current ten-level campaign. The measurement tables at
the end are historical snapshots from earlier artwork and shorter routes;
they are not current build sizes, frame rates, or device certification.

## Continuous scenery

Every route is 5,760 world units long, split into six 960-unit areas. Each uses
one 2,172×724 distant landscape, preserving its 3:1 proportions. Parallax and
overscan cover the camera through climbs, jumps, pit beds, and exit approaches.
There is no runtime seam baking, panorama blending, or image readback for scenery.

| Level | Setting | Landscape in world units | Horizontal / vertical camera travel | Landmarks |
| --- | --- | --- | --- | ---: |
| 1 | Temple Road | 768×256 | 8% / 30% | 15 |
| 2 | Rocky Coast | 864×288 | 10% / 25% | 16 |
| 3 | Sacred City | 864×288 | 10% / 25% | 14 |
| 4 | Troy | 912×304 | 10.5% / 25% | 16 |
| 5 | Mountain Sanctuary | 912×304 | 10.5% / 25% | 15 |
| 6 | Gorge Sanctuary | 912×304 | 10.5% / 25% | 13 |
| 7 | Pyramid Road | 912×304 | 10.5% / 25% | 12 |
| 8 | Atlantis | 912×304 | 10.5% / 25% | 15 |
| 9 | Knossos | 912×304 | 10.5% / 25% | 14 |
| 10 | Labyrinth | 912×304 | 10.5% / 25% | 6 torches |

Level 1's midground also scrolls at 82% of horizontal camera travel; its bases
follow the flat road. Levels 2–9 keep standing landmarks on authored landings.
The Labyrinth's torches move with its painted walls. Landscape source folders
retain some earlier numbering, so use each `level_N_geometry.gd` to find the
actual assets rather than assuming an asset folder equals a campaign number.

## Importing assets and launching

Both `tools/play_level.sh` and `tools/play_mobile.sh` run the Godot editor import
before starting the game. Direct Godot launches, tests, and exports should be
preceded by an import after adding or changing resources:

```sh
godot --headless --path . --editor --import
tools/play_level.sh 9
tools/play_mobile.sh 9 --mobile-render=720
```

A missing imported texture can make a geometry script's preload fail. The HUD
can then remain visible while terrain and scenery are absent. Finish the import
and restart the game; changing the level layout does not repair a missing cache.
Source images and their `.import` settings belong in Git. The generated
`.godot/` directory, builds, logs, captures, and scratch scripts do not.

## Texture memory budget

Opaque backgrounds use standard-quality S3TC desktop and ETC2 mobile imports.
The Web preset includes both variants. Characters, transparent scenery, fonts,
and UI remain lossless. Textures fit the project's 4,096-pixel mobile limit.
The five reusable stone terrain textures generate mipmaps and are sampled with
mip-aware filters. Knossos's `cretan_valley.png` currently also generates
mipmaps; the other landscape imports do not.

`tests/texture_budget.gd` currently fails three Knossos mip-policy assertions:
it still expects terrain-only mipmaps, while the panorama and its two imported
variants contain mipmaps. Reconcile the intended policy with that import
setting before treating the texture suite as a pass.

GPU texture accounting is neither total process RSS nor measured device VRAM
residency. Unsupported formats may decode to uncompressed textures. The native
composition framebuffer, fixed world targets, lossless characters, audio, SDKs,
and browser overhead all contribute to memory beyond a compressed panorama.

```sh
godot --path . --script res://tests/texture_budget.gd
```

Add `-- --captures=/tmp/theseus-terrain` to retain terrain comparisons outside
the repository. The test inspects desktop and mobile payloads and compares
minified terrain with lossless references. ETC2 readback on a desktop GPU may
emit conversion warnings; distinguish those from assertion failures.

## Scenery ground contacts

`scenes/levels/scenery_grounding.gd` stores measured painted-base anchors for
transparent scenery. One world unit of ground overlap closes bilinear-filtered
padding gaps. Grounded landmarks leave pit and canal openings clear; their
painted footprint must remain on one supported landing. Gameplay performs no
alpha scanning or image readback.

The shared ground-contact check samples imported alpha and rendered pixels at
preview, 540p, 720p, and desktop scales, includes a floating-tree negative
control, and checks actual landmark placement in Levels 1–9. The Labyrinth's
wall-mounted torches use their own placement and lighting logic.

```sh
godot --path . --script res://tests/scenery_grounding.gd
```

## Mobile rendering budget

Physical phones/tablets and mobile web default to a 1280×720 world target.
An optional 960×540 profile reduces shading cost. Detected simulators use a
320×180 preview, including UI; desktop defaults to native rendering. Phone
profiles keep HUD, menus, and touch controls at display resolution. All share
the same 320×180 gameplay coordinates, root camera, physics world, scene
ownership, and attack timing. See [profile selection](mobile.md#rendering-profiles).

The fixed-size world `SubViewport` adds a framebuffer rather than reducing
source texture memory. The historical comparison measured about 7.03 MiB of
extra texture accounting at 720p and 3.96 MiB at 540p. The root viewport still
performs a native-resolution composition pass.

```sh
godot --path . --script res://tests/mobile_rendering.gd --fixed-fps 60 -- --mobile-controls
godot --headless --path . --script res://tests/mobile_controls.gd --fixed-fps 60 -- --mobile-controls --mobile-render=720
godot --headless --path . --script res://tests/mobile_controls.gd --fixed-fps 60 -- --mobile-controls --mobile-render=540
```

The renderer check covers all ten levels, actual world/composition pixels,
resize and safe-area fixtures, mouse input through the presentation layer,
and matching movement/jump/sword histories between profiles. It also compares
underwater player movement in Atlantis. Fixtures and desktop touch previews do
not establish physical iOS/Android performance, rotation quality, or heat.

## Atlantis tides and hazards

Atlantis is Level 8. Its 26-second tide holds low for four seconds, fills for
eight, holds high for six, then drains for eight. Water strips, ripples, and
bubbles are clipped to visible open terrain. There is no tide countdown meter,
extra refraction viewport, or gameplay image readback. Read the waterline.

Drag reduces Theseus from 90 to 63 units/second at full immersion without
changing jump height or sword timing. Above half tide, Merfolk pursue at double
speed and use a committed lunge. At half tide or lower, each role returns to
its normal attack. The three jet banks have approach-triggered warnings and
3–3.25-second bursts. See the [Atlantis guide](level_8.md) for exact timings.

## Knossos and final labyrinth lighting

Knossos is Level 9, between Atlantis and the final Labyrinth. Its Minoan
landscape, grounded porticos, olive groves, and retaining walls use existing
rendering profiles. Three fire banks and five shallow spike pits share the
common hazard controllers. `March_on_Olympos.mp3` starts and loops at 0:00.

The [Labyrinth](level_10.md) is Level 10. Six animated torches share one
128×128 radial light texture, hide distant lights, and disable shadows. Cool
ambient modulation affects the world while leaving HUD and touch controls
readable. The Minotaur and torch atlases remain lossless. Three iron pendulums
clear the ducking pose; the stone gate and final boss retain real collisions.

## Route and audio checks

All ten levels start with 120 seconds. Each hit that costs health removes two
seconds as well. Pause, app interruptions, temple entry, ads, and results freeze
the countdown. Each death or replay starts at the entrance. Music loops from
its selected offset; replaying the same track does not restart it.

```sh
godot --path . --script res://tests/scenery_art.gd --fixed-fps 60
godot --headless --path . --script res://tests/music_loops.gd
godot --headless --path . --script res://tests/level_timers.gd --fixed-fps 60
godot --headless --path . --script res://tests/level_timers.gd --fixed-fps 60 -- --mobile-controls
```

Dedicated `tests/level_N_scenery.gd` checks exist for Levels 1–8. All ten have
`tests/level_N_smoke.gd` gameplay checks. Shared scenery and mobile-rendering
checks include Knossos and the Labyrinth; no level 9/10 scenery test file exists.

## Repeat the probe

Run the opt-in scene on desktop:

```sh
godot --path . res://scenes/debug/performance_probe.tscn -- --level=1 --seconds=20 --output=/tmp/theseus-performance.json
```

The JSON records the adapter, window and logical sizes, title/startup timing, level-ready and first-draw timing, average loop FPS, median/P95/P99/worst intervals, count of frames above 50 ms, and one-second memory/process/physics samples. The output directory must exist. Do not run other game builds or benchmarks concurrently.

For a mobile or web export, use a temporary project copy: set its main scene to `res://scenes/debug/performance_probe.tscn` and remove `scenes/debug/*` from that copy's export exclusions. Normal exports deliberately exclude this scene. Export and install using the [mobile guide](mobile.md). The default exercise takes 20 seconds and writes `user://performance.json`; web also exposes the result as `window.theseusBenchmark` for browser developer tools. On iOS Simulator, retrieve the JSON from the app data container's `Documents` directory. On a debug Android APK, read it with `adb shell run-as com.theseus.adventure cat files/performance.json`. Restore the ordinary playable build after testing. Do not publish the benchmark scene as the game.

Keep raw JSON, logs, captures, and temporary export copies outside the repository. Compare the same input exercise, renderer, dimensions, build mode, and artwork revision. Measure physical phones separately from software-rendered emulators.

## Historical measurements — November 23, 2026

These seam-baking measurements predate the continuous Level 1 scenery rebuild.

These are single paired development runs on this Intel Mac, Godot 4.7.2, Level 1. Both builds contain the same scenery and ongoing downward-extension work; only seam preparation differs. After the title and first level draw, the probe warms up for two seconds, then repeats a 20-second walk, jump, and sword exercise near the entrance. It keeps the player alive. Each target runs separately. These measurements are not a full-level stress test, a distribution build, or a physical-phone benchmark. Disk and driver caches were not purged.

“First draw” starts immediately before loading the level resource and includes instantiation, `_ready`, and an explicitly submitted draw. It excludes the title, app launch, and browser download/Wasm compilation. FPS and frame times describe main-loop intervals; they do not measure display scanout. P95 and worst-frame values below cover the 20-second exercise, with the initial loading stall reported separately.

| Target | Level first draw, before → baked | Loop FPS, before → baked | P95 frame, before → baked | Worst frame, before → baked | Frames >50 ms, before → baked |
| --- | ---: | ---: | ---: | ---: | ---: |
| macOS / Radeon Pro 5300, 1600×900 | 1.28 → 0.75 s | 144.9 → 140.3 | 8.2 → 11.6 ms | 12.0 → 18.2 ms | 0 → 0 |
| Chrome 158 / ANGLE Metal Radeon, 1600×813 | 2.27 → 1.15 s | 60.0 → 60.0 | 17.7 → 17.6 ms | 22.9 → 20.6 ms | 0 → 0 |
| Intel iOS Simulator / Apple Software Renderer, 320×180 internal | 3.50 → 2.14 s | 17.3 → 17.5 | 100.2 → 99.6 ms | 149.8 → 117.4 ms | 209 → 235 |
| Android emulator / SwiftShader, 2400×1080 | 4.90 → 2.11 s | 6.7 → 6.6 | 226.0 → 223.4 ms | 272.5 → 290.7 ms | 134 → 132 |

Both emulators reported software rendering. iOS uses the existing x86_64-only 320×180 preview fallback; the Android probe renders at its full emulated resolution. Neither result predicts physical iOS or Android phone performance. Android used temporary emulator userdata and a standard non-Gradle probe APK without the native AdMob plugin; the production Gradle template was unavailable. Its ads integration was not validated by this probe. The iOS probe used the existing native simulator executable and its linked SDKs. No physical phone or iPhone Safari performance was measured.

Steady gameplay did not gain frame rate from this milestone. The loading work fell substantially; rendering cost remains. These runs do not establish a steady-state performance improvement or regression from the small FPS differences. Mobile resolution and compression settings were unchanged in this first milestone.

### Memory and package cost

These are Godot's allocator and texture counters, in MiB. Allocator peak covers the whole process run, including the title; it is not total process RSS. Texture memory is the engine's accounting, not measured device VRAM residency. Browser/Wasm, driver, emulator, and native SDK overhead can exceed these counters.

| Target | Allocator peak, before → baked | Texture counter at end, before → baked |
| --- | ---: | ---: |
| macOS / Radeon Pro 5300 | 73.04 → 73.04 | 213.56 → 213.66 |
| Chrome 158 / ANGLE Metal Radeon | 87.71 → 87.73 | 209.24 → 209.33 |
| Intel iOS Simulator / Apple Software Renderer | 74.30 → 69.85 | 202.65 → 202.74 |
| Android emulator / SwiftShader | 74.89 → 70.46 | 218.03 → 218.12 |

The packed borders add about 0.09 MiB to the texture counter for this level. Baking ships overlap pixels that previously existed only after loading: the probe PCK grew from 130.5 to 145.3 MiB across all five levels. This trades download/storage size for faster loading; it does not compress the original artwork.

## Historical mobile rendering comparison

These measurements predate the ten-level campaign. Their level, assets, and
software-rendered emulator conditions must be retained when comparing results.

### Available-target comparison

These are separate 20-second Level 1 development runs using the existing scripted exercise and two-second warmup. Chrome used a Radeon Pro 5300 with a phone-sized 2622×1206 physical display at DPR 3; its results are Mac GPU measurements, not iPhone Safari measurements. Native iOS used Apple Software Renderer; native Android used the emulator's SwiftShader. The Android probes used the standard non-Gradle template without the native AdMob plugin, so this does not validate the production Android Gradle/ads integration.

| Target and profile | Loop FPS | P95 frame | Worst frame | Texture counter, MiB |
| --- | ---: | ---: | ---: | ---: |
| Chrome / Radeon, `native` | 60.0 | 17.7 ms | 23.3 ms | 222.03 |
| Chrome / Radeon, `720` | 60.0 | 17.8 ms | 22.5 ms | 229.06 |
| Chrome / Radeon, `540` | 60.0 | 17.6 ms | 20.6 ms | 225.99 |
| iOS Simulator / software, `720` | 3.9 | 283.4 ms | 300.2 ms | 229.06 |
| iOS Simulator / software, `540` | 5.2 | 217.0 ms | 232.9 ms | 225.99 |
| iOS Simulator / software, `preview` | 18.2 | 90.0 ms | 129.2 ms | 203.18 |
| Android emulator / software, `native` | 7.1 | 199.9 ms | 230.8 ms | 218.12 |
| Android emulator / software, `720` | 7.5 | 190.8 ms | 234.8 ms | 225.15 |
| Android emulator / software, `540` | 9.2 | 144.2 ms | 203.7 ms | 222.08 |
| Android emulator / software, `preview` | 14.8 | 92.4 ms | 138.8 ms | 203.18 |

Chrome remained at its approximately 60 FPS cap across all profiles. Software-rendered simulators benefited from the cheaper preview; their low phone-profile frame rates do not establish physical-phone performance. The extra world framebuffer increases the texture counter by about 7.03 MiB at 720p or 3.96 MiB at 540p. This is a shading budget, not a texture-memory optimization. Compression was unchanged in that second-milestone comparison.

The benchmark now records `render_profile`, `world_target_pixels`, and `ui_target_pixels`. Native framebuffer dimensions exclude letterbox margins; physical window dimensions are recorded separately. The renderer regression compares the derived UI dimensions against an actual framebuffer readback. A separate five-second metadata check measured a 2144×1206 native gameplay framebuffer within the 2622×1206 window. The 720p and 540p targets reduce world pixel count by about 64% and 80% respectively; UI stays at 2144×1206. That check also confirmed automatic 720p selection for a touch-enabled Mac user agent, the iPadOS desktop-page case. The earlier comparison probe reported physical window dimensions for `native`; its FPS measurements remain valid, but that field should not be used to calculate the native world's pixel count.

## Historical texture-compression comparison

The following package totals and mip-policy measurements describe the retired
five-level artwork revision, not the current ten-level export.

### Historical memory and download comparison

The following figures predate the continuous Level 1 rebuild. These are five-second Level 1 development probes after a two-second warmup, with the same 1280×720 world target in both builds. They measure texture accounting and format selection; they are too short to establish sustained performance or thermal effects. The desktop probe confirmed RGB8 → DXT1, with its first panorama payload falling from 9,435,168 to 1,572,528 bytes. The 35 background payloads across the whole project total **282.50 → 48.36 MiB** per platform variant, including terrain mips; this is imported pixel payload, not total application memory.

| Target | Texture counter, lossless → compressed |
| --- | ---: |
| macOS / Radeon Pro 5300, 720p | 220.69 → 158.21 MiB |
| Chrome / ANGLE Metal Radeon, 720p, phone-sized display | 229.06 → 166.58 MiB |
| Intel iOS Simulator / Apple Software Renderer, 720p | 229.06 → 166.58 MiB |
| Android emulator / SwiftShader, 720p | 225.15 → 162.68 MiB |

Chrome used a 2622×1206 physical window at DPR 3 on the Mac GPU, not iPhone Safari. WebGL upload inspection confirmed DXT1 for its compressed scenery and accepted every terrain mip level without upload errors. The iOS probe reused the existing simulator executable with its linked native SDKs; its exported pack contains ETC2 backgrounds. The software simulator remained around 3.5 FPS at 720p, so the normal app retains its separate low-resolution preview default. The Android probes used the standard non-Gradle APK template without the native AdMob plugin because its Gradle template was unavailable; production Gradle/ads integration was not validated. Both emulator probes used software rendering. These measurements do not establish physical-phone performance. No physical iOS/Android device or iPhone Safari test was available.

Godot's texture counters are estimates, not device VRAM residency or total process RSS. Render targets, lossless characters, UI, SDKs, and browser/Wasm overhead remain. A GPU without the selected compression support can fall back to an uncompressed texture and lose the expected memory saving.

The following probe exports use the same official non-threaded debug Web template and include all five levels. Numbers cover the HTML, JavaScript, Wasm, PCK and accompanying images. Gzip is an offline level-6 estimate for a server configured to compress those files, not a measured transfer or the default behavior of every host.

| Web package | PCK | Whole package | Estimated gzip transfer |
| --- | ---: | ---: | ---: |
| Lossless baseline, desktop export flag | 145.30 MiB | 181.80 MiB | 154.26 MiB |
| Compressed, desktop variant only (comparison) | 73.14 MiB | 109.64 MiB | 67.84 MiB |
| Compressed, desktop + mobile variants (shipping preset) | 121.50 MiB | 158.00 MiB | 100.41 MiB |

Shipping both variants adds **48.36 MiB** to the desktop-only PCK. The dual package is still about 13% smaller uncompressed and 35% smaller with estimated gzip than the lossless baseline. Both variants travel in the download; only the selected variant is needed as the GPU texture. Importing both variants does not mean loading both into GPU memory during play.
