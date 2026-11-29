# Theseus

A left-to-right side scroller. Theseus travels from Athens through a rocky coast, sacred city, Troy’s fortifications, mountain terraces, a temple-lined gorge, an Egyptian desert, Atlantis, and the palace of Knossos before confronting the Minotaur in the Labyrinth. Theseus, all fifteen enemy types, and the scenery in all ten levels use detailed cinematic artwork.

All ten levels use continuous backgrounds with independent scenery objects and layered parallax.

## Contents

- [Screenshots](#screenshots)
- [The journey](#the-journey)
  - [The Temple Road](#the-temple-road)
  - [The Rocky Coast](#the-rocky-coast)
  - [The Sacred City](#the-sacred-city)
  - [Troy’s Fortifications](#troys-fortifications)
  - [The Mountain Sanctuary](#the-mountain-sanctuary)
  - [The Gorge Sanctuary](#the-gorge-sanctuary)
  - [The Pyramid Road](#the-pyramid-road)
  - [Atlantis](#atlantis)
  - [Knossos](#knossos)
  - [The Labyrinth](#the-labyrinth)
- [How to play](#how-to-play)
- [Mobile version](#mobile-version)
- [Roadmap](#roadmap)
- [Credits](#credits)
- [Play-test any level](#play-test-any-level)
- [Background builds and performance](docs/performance.md)

## Screenshots

### Title

<img width="1600" height="900" alt="Title screen, with Theseus beside the sea and the temple" src="docs/screenshots/title.png" />

### Broken Colonnade

<img width="1600" height="900" alt="Theseus facing a raider among the broken columns" src="docs/screenshots/broken-colonnade.png" />

### Hoplite

<img width="1600" height="900" alt="Theseus fighting a hoplite in front of the colonnade" src="docs/screenshots/hoplite.png" />

## The journey

Enemy windups, recovery windows, cooldowns, and pursuit speed scale with each level. Encounter layouts, counters, healing, and environmental mechanics also determine how difficult a level feels.

Each Peltast can throw one javelin per life along a clear landing. Duck during
the windup to let the throw pass overhead. After throwing, the Peltast closes
in and uses melee jabs.

Each level is 5,760 world units long, with six areas and three additional
enemies along its extended approach. Soundtracks continue looping throughout.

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

### The Temple Road

The opening level is a 5,760-pixel road in six stretches: the King's Road, the Broken Colonnade, the Olive Terraces, the Ruined Aqueduct, Sacred Grove, and the Temple Approach. Nineteen soldiers wait along it — raiders, peltasts, and hoplites — with health flasks. The temple gate stays shut until its guard falls.

One continuous Attic landscape covers the full road behind complete olive groves, ruined colonnades, and a three-arch aqueduct. Slower background parallax adds depth, with detailed limestone surfaces, carved waystones, and a matching temple entrance. The longer Sacred Grove approach adds terraces and encounters using the existing movement rules.

[Level 1 guide](docs/level_1.md)

### The Rocky Coast

Clear the temple and the road continues onto limestone cliffs above the sea. Birds cross the sky, telchines jab from the ledges, and spartoi hold the landings. The coast is taller than the road, so the view follows Theseus up and down. A sanctuary closes the level.

One continuous Aegean coastline shows blue sea, dry islands, rocky coves, and a distant sanctuary. Complete outcrops, ruined quays, and Cyclopean gateways stay anchored to the authored ledges, while slower sea parallax adds depth through both climbs.

[Level 2 guide](docs/level_2.md)

### The Sacred City

The third level is a Greek town: houses, tiled roofs, an agora, and the climb to the acropolis. Lamia share the streets with hoplites, peltasts, and spartoi. The temple at the top opens the way to Troy.

One continuous sacred-city landscape sits behind complete plaster workshops, blue doors, terracotta roofs, shaded stoas, and ruined colonnades. Grounded buildings and amphorae frame the original cut-stone terraces through the temple climb.

[Level 3 guide](docs/level_3.md)

### Troy’s Fortifications

Level 4 crosses the dry Trojan plain, climbs the outer rampart and gate court,
then follows high battlements and the inner wall to the citadel gate.
Nineteen existing Hoplites, Peltasts and Raiders defend the route, including
an elite Hoplite captain at the exit. Four flasks support the climb.

A continuous Bronze Age fortress panorama scrolls behind seven stone-and-timber
bastions, a large wooden Trojan horse, four Cyclopean gateways and four retaining
walls. All climbs use normal
jumps. The soundtrack is “Ibn Al-Noor” by Kevin MacLeod, playing and looping from
the beginning. Defeating the captain opens the road to the mountain sanctuary,
now Level 5.

[Level 4 guide](docs/level_4.md)

Play-test with `tools/play_level.sh 4`, or `tools/play_mobile.sh 4`.

### The Mountain Sanctuary

Cypress trees rise above Greek mountain slopes and terraced stone walls. Cyclops Slingers hurl breakable boulders and slam a held stone when Theseus gets close. Jump or back away from the slam, then counter during recovery. Satyrs hop between ledges and charge with their horns, and Raiders and Telchines return. Four spike pits interrupt the road: jump across, or climb out after losing a health bar. Satyrs can be bounced on and sometimes drop stolen wine for a brief speed boost.

One continuous mountain landscape shows rocky ridges, cypress slopes, terraced walls, and a distant sanctuary. Complete groves, low retaining walls, rocky outcrops, and weathered column fragments stand on the original terraces, leaving all four spike pits open.

[Level 5 guide](docs/level_5.md)

### The Gorge Sanctuary

Pale limestone cliffs, dark clefts, ruined temples, and stone causeways frame the sixth level. Bronze Bulls charge along flat corridors, Cerberus Pups pursue in pairs, and a three-headed Hydra guards the exit. Two optional high flask ledges reward riding a staggered bull. Three wide, 24-pixel-deep spike pits interrupt the main route. Wait for each bronze bridge to extend before crossing; if you fall, move toward a wall and jump out.

One continuous dry gorge landscape shows stratified limestone walls and distant cliffside temples. Complete ruined shrines, colonnades, and rocky outcrops frame the causeways.

[Level 6 guide](docs/level_6.md)

### The Pyramid Road

Level 7 crosses an Egyptian desert beneath pyramids, with dunes, carved
obelisks and sandstone temple gateways. Twenty-five terraces lead through six
areas to the Temple of the Sun. Cross the sweeping sunbeam before facing the
Spartoi on the next landing. An elite Hoplite captain guards the exit, with
a Raider on the approach. Three flasks support the route.

One continuous desert landscape scrolls behind seven grounded obelisks and five
pylon gateways. The sun temple continues into Atlantis, now Level 8.

[Level 7 guide](docs/level_7.md)

Play-test with `tools/play_level.sh 7`, or `tools/play_mobile.sh 7` for touch
controls.

### Atlantis

Atlantis is a partially flooded city with dry marble causeways, ring canals,
a palace climb, and Poseidon's sanctuary. At half tide or lower, duck under
Merfolk trident thrusts and jump over Reefblade lunges.
Sixteen Merfolk encounters include the elite captain guarding the exit.
A repeating tide floods and drains the causeways. Water slows Theseus by up to
30%. Above half tide, all Merfolk pursue at double speed and charge with a
Spartoi-style lunge. Jump over the charge or back away. Higher
platforms reduce the drag. Three banks of water jets interrupt the causeways.
The jets start bubbling on approach. Cross as soon as the burst ends. Watch the
waterline to read the tide.
The shallow canals remain safe to fall into and can be climbed out of with Jump.

One continuous landscape and grounded wave-carved walls, bronze Poseidon
statues, and ruined arches frame twenty-seven terraces. One flask supports the route. Level 7 continues into Atlantis.

[Level 8 guide](docs/level_8.md)

Play-test Atlantis with `tools/play_level.sh 8`, or `tools/play_mobile.sh 8` for touch
controls. Review both Merfolk roles and the captain with
`godot --path . res://scenes/reviews/merfolk_review.tscn`.

### Knossos

Level 9 climbs through the Cretan mountains to Minoan palaces with vermilion
columns, limestone terraces, and blue bull frescoes. Time three fire jet banks
and jump five spike pits along the route. Raiders, Peltasts, Telchines, and Bronze
Bulls patrol the courts. Defeat the palace Bronze Bull to enter the Labyrinth.

[Level 9 guide](docs/level_9.md)

Play-test with `tools/play_level.sh 9`, or `tools/play_mobile.sh 9`.

### The Labyrinth

Level 10 ends the journey in a dim, torch-lit labyrinth. Raised galleries,
low-roofed passages, three swinging iron spike balls, and a descending stone
gate lead past five Hoplites, five Peltasts, and five Raiders.
Two flasks support the approach.

The eight-health Minotaur winds up, charges with lowered horns, headbutts,
recovers, and backs away before attacking again. Time a full jump over his
charge, then counter during recovery. At half health, two red lines warn of a
follow-up charge before recovery. Defeat him and enter the exit to finish the
campaign. Existing keyboard and touch controls apply throughout.

[Level 10 guide](docs/level_10.md)

Play-test with `tools/play_level.sh 10`, or `tools/play_mobile.sh 10`.

## How to play

Hades and the final victory screen show the five highest scores saved on this
device. A qualifying current result is highlighted in gold.
Scores survive app restarts; they are not an online leaderboard. Each death or
final victory records one result, including all points earned during the attempt.
Reopening the same result screen does not add it again. New lives and replays
can qualify separately, and earlier entries keep their place when scores tie.

Theseus runs, jumps, ducks, and fights. Grounded sword attacks alternate between a stab and a diagonal slash, with the same timing, reach, and one-health damage. Regular airborne attacks always slash, including when Jump and Sword are pressed together. Taking off during a stab changes it to a slash without restarting the attack. Airborne attacks leave the grounded sequence unchanged; Duck + Sword in the air still performs a downward thrust. With a keyboard, releasing Jump early makes a short jump; touch jumps are always full height, so one thumb can jump and then reach Sword. Sword hits and a jump into an enemy each cost that enemy one health; landing on a Satyr bounces Theseus safely. Theseus has five health. Flasks restore two, and they never fill him past five. Stolen wine grants six seconds of extra speed. Spike pits cost one health bar per damaging contact. Move toward a wall and jump out of a pit after falling in.

| Action | Keys |
| --- | --- |
| Move left | A / Left arrow |
| Move right | D / Right arrow |
| Jump | W / Up arrow |
| Duck | S / Down arrow |
| Sword | Space |
| Downward thrust | Hold Duck + Sword while airborne |
| Pause | Escape |

On desktop, Controls on the title screen rebinds these keys for the next time you play. On mobile, it explains the touch controls.

The Bronze Bull is available in a separate review arena. Jump its committed charge, or use a downward thrust on its back to stagger it and ride it briefly. Its cool sheen marks the safe platform; amber warns that it is recovering. Run `godot --path . res://scenes/reviews/bronze_bull_review.tscn` to try it, or open that scene and press **F6**. The pose gallery pauses the fight.

## Mobile version

Android and iOS share the ten levels, artwork, combat, and level countdowns. Landscape touch controls support movement, ducking, jumping, sword attacks, and pause, including simultaneous presses for airborne attacks. Menus have larger touch targets. Tutorial messages sit at the bottom, between the left and right buttons, and gameplay pauses when the app loses focus. After a level is cleared, a ready full-screen ad appears after a brief transition and before the results screen. Continue then opens the next level directly. If no ad is ready, results appear immediately. Desktop and the web build skip ads.

Phones render the world at 1280×720 while keeping HUD, menus, and touch controls at display resolution. A 960×540 option reduces world rendering further; simulators use a separate 320×180 preview. All profiles retain the same 320×180 game coordinates. Desktop keeps native rendering. Compare the phone budgets with `tools/play_mobile.sh 1 --mobile-render=720` and `tools/play_mobile.sh 1 --mobile-render=540`; see the [rendering profiles](docs/mobile.md#rendering-profiles).

Start the installed Pixel 8 Android emulator on this Mac:

```bash
"$HOME/Library/Android/sdk/emulator/emulator" -avd Pixel_8
```

Keep that terminal open while the emulator runs. On another Mac, use `"$HOME/Library/Android/sdk/emulator/emulator" -list-avds` to find its virtual device names and replace `Pixel_8` as needed.

Preview the controls with a mouse on desktop:

```sh
tools/play_mobile.sh        # title screen
tools/play_mobile.sh 2      # Level 2
tools/play_mobile.sh 6      # Level 6 entrance
```

Start the installed iPhone 17 Pro simulator on this Mac:

```bash
xcrun simctl bootstatus 7789BA5B-D179-4740-A908-29924052D442 -b
open -a /Applications/Xcode.app/Contents/Developer/Applications/Simulator.app --args -CurrentDeviceUDID 7789BA5B-D179-4740-A908-29924052D442
```

The first command boots the virtual iPhone if needed and waits until it is ready; the second opens its window. The device ID is specific to this Mac. Use `xcrun simctl list devices available` to find an ID on another Mac.

To run Theseus, open `builds/ios/Theseus.xcodeproj` in Xcode, select an iPhone Simulator run destination, and press **Command-R**.

[Mobile setup and device testing](docs/mobile.md) covers the Android APK and iOS Xcode export. iOS requires your Apple Developer Team ID before Godot can export it.

## Roadmap

### Production ads

The [level-complete interstitial](docs/mobile.md#ads) has Theseus's registered iOS and Android app and ad-unit IDs. Debug mobile builds use Google's test ads; release builds request the registered units. Google's consent message (UMP) runs at launch, ads wait until any required consent is answered, and the title offers **Privacy Choices** where Google requires it. Requests are non-personalized and use restricted data processing, with no cross-app tracking and no sale or sharing of data. Remaining before full serving:

- Validate the consent message and test ads on a physical iPhone, and complete the App Store privacy disclosures. ATT is needed if tracking is introduced.
- Verify `app-ads.txt`, link the public App Store listing, and complete AdMob's readiness review.
- Finish Android's Gradle build and Play privacy disclosures, and validate the Android consent and ad integration separately.

### Remove Ads for $0.99

A one-time $0.99 purchase permanently turns off ads.

- Sell a single non-consumable "Remove Ads" product through the App Store (StoreKit) and Google Play Billing.
- After purchase, never request or show an interstitial again; Continue goes straight to the next level.
- Store the purchase locally so ads stay off offline, and confirm it with the store on launch.
- Add **Restore Purchases**, which App Store review requires, so the purchase carries over to a reinstall or a new device.
- Offer **Remove Ads** on the title screen and the level-complete screen, touch-friendly on phones and still usable with a keyboard.
- Test purchase, cancel, failure, and restore with App Store sandbox and Google Play test accounts.

## Credits

Level 9 — March on Olympos (bundled track)

Menus, Level 1 and Level 10 — Ancient Greek Inspired Folk. Music by <a href="https://pixabay.com/users/moonpub-15209240/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=621132">Johnny Hoeve</a> from <a href="https://pixabay.com/music//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=621132">Pixabay</a>

Level 2 — Santorini Breeze. Music by <a href="https://pixabay.com/users/u_98673jp944-48995615/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=470783">u_98673jp944</a> from <a href="https://pixabay.com//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=470783">Pixabay</a>

Level 3 — Ancient Temple. Music by <a href="https://pixabay.com/users/alex-morgan-54692529/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=587426">Alex Morgan</a> from <a href="https://pixabay.com//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=587426">Pixabay</a>

Level 4 — "Ibn Al-Noor" Kevin MacLeod (incompetech.com)<br>
Licensed under Creative Commons: By Attribution 4.0 License<br>
[http://creativecommons.org/licenses/by/4.0/](http://creativecommons.org/licenses/by/4.0/)

Level 5 — Atlas Egypt. Music by <a href="https://pixabay.com/users/vadim_makes_sound-54823268/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=559404">Vadim</a> from <a href="https://pixabay.com/music//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=559404">Pixabay</a>

Level 6 — Ancient Persian Music. Music by <a href="https://pixabay.com/users/sounovamusic-51943437/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=460551">Sounova Music</a> from <a href="https://pixabay.com/music//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=460551">Pixabay</a>

Level 7 — Ancient Persia Epic Soundtrack 03 (starts and loops from 1:02). Music by <a href="https://pixabay.com/users/vjgalaxy-8110364/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=532242">Alejandro Piñero Amerio</a> from <a href="https://pixabay.com/music//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=532242">Pixabay</a>

Level 8 — Ancient Egypt Historical Epic. Music by <a href="https://pixabay.com/users/openmindaudio-53602733/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=632173">OpenMindAudio</a> from <a href="https://pixabay.com/music//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=632173">Pixabay</a>

Sound effect by <a href="https://pixabay.com/users/daviddumaisaudio-41768500/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=185432">David Dumais</a> from <a href="https://pixabay.com/sound-effects//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=185432">Pixabay</a>

Sound effect by <a href="https://pixabay.com/users/u_qqkrn9bn55-52083300/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=398256">u_qqkrn9bn55</a> from <a href="https://pixabay.com/sound-effects//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=398256">Pixabay</a>

Sound Effect by <a href="https://pixabay.com/users/dragon-studio-38165424/?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=515257">DRAGON-STUDIO</a> from <a href="https://pixabay.com/sound-effects//?utm_source=link-attribution&utm_medium=referral&utm_campaign=music&utm_content=515257">Pixabay</a>

## Play-test any level

To review Theseus, run `godot --path . res://scenes/reviews/theseus_review.tscn`, or open that scene and press **F6**. It shows all eleven animations: breathing idle, walk, crouch, jump rise, jump fall, sword thrust, grounded sword swing, airborne sword swing, downward thrust, hurt, and death. Use **Slow**, **Hold**, and **Flip** to inspect the 48 frames, or **Play level 1** to try them in the game. The airborne slash keeps his knees bent through the whole attack. Walking plays at 8 fps, matching raiders and peltasts and close to the hoplites' 6 fps. Movement speed, collision sizes, attack timing, and the wine boost's 35% cadence increase are unchanged. The title screen also uses the animated character.

To review Cerberus Pups, run `godot --path . res://scenes/reviews/cerberus_pup_review.tscn`, or open that scene and press **F6**. The two hounds run together and take turns making a telegraphed leap. Jump over the attack or interrupt it with a sword hit. Each pup has two health bars; the surviving pup continues to pursue Theseus.

To review the Hydra, run `godot --path . res://scenes/reviews/hydra_review.tscn`, or open that scene and press **F6**. Each of its three heads has two health and a separate hit area. Cut down every head to defeat it; hitting the coiled body does no damage. Jump to reach the higher heads, or counter their telegraphed bites as they dip toward Theseus. Severed heads stay gone, and the survivors continue taking turns attacking.

To check all ten extended landscapes, full-route camera coverage, complete scenery objects, and the absence of checkpoint triggers, run `godot --path . --script res://tests/scenery_art.gd`. This check uses the renderer.

Start any level at its entrance:

```sh
tools/play_level.sh        # choose a level from a menu
tools/play_level.sh 3      # Level 3 from the entrance
```

Both `tools/play_level.sh` and `tools/play_mobile.sh` import new or changed
artwork and music before launching, so standalone runs have the required assets.

To skip the wrapper script, run `godot --path . res://scenes/debug/level_select.tscn -- --level=3`, or open `scenes/debug/level_select.tscn` in the editor and press **F6**.

Check all ten countdowns, expiry to Hades, and entrance retries:

```sh
godot --headless --path . --script res://tests/level_timers.gd --fixed-fps 60
godot --headless --path . --script res://tests/level_timers.gd --fixed-fps 60 -- --mobile-controls
```

Check every soundtrack decoding across its file ending and returning to its selected loop offset:

```sh
godot --headless --path . --script res://tests/music_loops.gd
```

## Background builds and performance

Each level loads one continuous landscape and complete transparent scenery objects. No panorama joins, seam assets, repeated aprons, or image-processing step are needed. Opaque backgrounds use GPU compression; terrain tiles also use mipmaps. Character art, fonts, UI, and transparent props remain lossless. After changing artwork, import it and check camera coverage and painted ground contacts:

```sh
godot --headless --path . --editor --import
godot --path . --script res://tests/scenery_art.gd
godot --path . --script res://tests/scenery_grounding.gd
godot --path . --script res://tests/texture_budget.gd
```

Run each affected level's `tests/level_N_scenery.gd` for full-route coverage and collision checks. See [performance measurements and benchmark instructions](docs/performance.md).
