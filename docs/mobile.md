# Mobile setup and testing

The same Godot project targets iOS and Android, with iOS as the primary release
platform. Both share all ten levels, player physics, combat, two-minute level
countdowns, damage time penalties, and entrance retries. The mobile interface
activates automatically on phones and tablets. Desktop keeps keyboard controls.

## Controls and display

Hold Left or Right to walk, or slide between the arrows to change direction. Hold Duck to crouch. Tap Jump for a full jump: touch jumps keep their height when the thumb lifts, so the same thumb can reach Sword mid-jump. Tap Sword to attack, or slide a thumb from Jump onto Sword. Keyboard and gamepad keep hold-for-height jumps. Jump + Sword performs an airborne slash; while airborne, Duck + Sword performs the downward thrust. These actions accept separate fingers at the same time.

The top-right button pauses and resumes. Gameplay controls hide in menus, during death, and when entering the exit temple. Returning from another app leaves gameplay paused and releases held touches. Android Back toggles pause in a level and closes the title's Controls screen.

The game uses either landscape orientation and retains its 320×180 gameplay view. Fractional scaling fits the display; wider phones and tablets can have black bars. Touch targets stay inside the reported safe display area. The title, pause, and Hades menus use larger buttons, and Controls displays touch instructions. The title and pause menus include Sound On/Off, which mutes music and effects and is saved on the device. Each level has a two-minute countdown. Each hit that costs health takes two seconds off the clock. Running out of time opens Hades; Retry Level restarts the entire level and its timer. Level progression retains **current-session** behavior; closing the process does not save progress to disk. High scores are saved separately on this device and survive process termination. Hades and final victory display the top five, with a qualifying current result highlighted in gold.

Character sheets keep their full-resolution artwork and transparency, with frames arranged into rows so every texture fits within 4096×4096. Frame sizes, animation timing, and collision shapes are unchanged. Display safe areas are converted from physical screen pixels to game coordinates, including letterboxing, so movement and action buttons remain separated on phones and tablets.

Opaque continuous landscapes and terrain tiles use S3TC on supported desktop GPUs and ETC2 on supported mobile GPUs. Character sheets, transparent props, fonts and UI stay lossless. The five separate terrain tiles generate mipmaps; Knossos's landscape also currently imports with mipmaps. Other landscapes and character atlases do not. Unsupported GPUs may decode textures to uncompressed memory, so emulator results need separate interpretation. See the [texture measurements and tradeoffs](performance.md#texture-memory-budget).

Level 1 uses one non-repeating landscape and fifteen complete transparent scenery objects. Its cutouts stay lossless; the grove and colonnade import at a 1,024-pixel maximum dimension and the aqueduct at its full 2,172-pixel width. Gameplay coordinates and touch placement are shared across render profiles.

Level 2 uses one continuous coast and sixteen complete landmarks anchored to its ledges. Its three cutouts stay lossless with a 1,024-pixel import limit; the sea painting uses GPU compression. Every level uses a continuous landscape: Troy is Level 4, Egypt Level 7, Atlantis Level 8, Knossos Level 9, and the final Labyrinth Level 10.

## Rendering profiles

Physical Android/iOS devices default to a **1280×720 world render target**. The world still uses 320×180 coordinates, the same root camera and zoom, physics world, collisions, movement, and attack timing. Scenery, platforms, and characters render into a shared-world `SubViewport`; a presentation layer displays that texture behind the original UI. Scenes stay direct children of the root, preserving scene changes, reloads, countdowns, and pause behavior.

HUD, menus, and touch controls render at display resolution on phone profiles. HUD content and touch buttons follow the reported safe display area in either landscape direction. A lower world resolution does not shrink or blur those controls. The root viewport still has a native-resolution composition pass; the budget caps world shading rather than every display pixel.

| Profile | World target | UI target | Default |
| --- | --- | --- | --- |
| `720` | 1280×720 | Display resolution | Physical phones and tablets |
| `540` | 960×540 | Display resolution | Optional lower-cost mode |
| `preview` | 320×180 | 320×180, then upscaled | Detected iOS/Android simulators |
| `native` | Display resolution | Display resolution | Desktop |

Set **`rendering/mobile/world_profile`** to `"540"` in `project.godot` for a native phone build using the lower budget. **`rendering/mobile/simulator_profile`** defaults to `"preview"`; set it to `"720"` or `"540"` to inspect phone rendering on an emulator. Intel iOS and Android emulator models are detected; Apple Silicon iOS Simulator is identified by its simulator environment. Physical-device speed and image quality still require phone testing.

Compare profiles on desktop without changing its normal defaults:

```sh
tools/play_mobile.sh 1 --mobile-render=720
tools/play_mobile.sh 1 --mobile-render=540
tools/play_mobile.sh 1 --mobile-render=preview
tools/play_mobile.sh 1 --mobile-render=native
```

The wrapper also accepts engine flags, for example `tools/play_mobile.sh 1 --resolution 1600x900 --mobile-render=540`. Direct Godot launches put the profile after `--`: `godot --path . -- --mobile-controls --mobile-render=720`. None of these choices changes texture compression or source artwork.

## Preview on desktop

```sh
tools/play_mobile.sh
tools/play_mobile.sh 3       # level entrance
```

Both play-test wrappers import new or changed artwork and music before launching.
Click and hold the touch buttons with a mouse. A mouse tests one touch at a time; a device is needed for manual multitouch testing. Keyboard controls also work in the preview. Set `GODOT=/path/to/godot` if needed. Extra engine flags follow the level argument, for example `tools/play_mobile.sh 2 --resolution 1280x720`.

Without the wrapper:

```sh
godot --headless --path . --editor --import
godot --path . -- --mobile-controls
```

Run the import command before direct launches, tests, or exports after adding
assets. The generated `.godot/` cache stays out of Git. If a level shows its HUD
over an empty world, check the console for failed texture or script preloads,
finish the import, and restart the running game.

## Android

The `Android` export preset builds an APK with ARM64 and x86_64 enabled, package `com.theseus.adventure`, version `1.0.3`, version code `4`. It uses Gradle so the AdMob library can be packaged. Minimum SDK and build-tool requirements come from the matching Godot template. The preset requests Internet and network-state permission so between-level ads can load.

Install export templates matching your Godot version through **Editor → Manage Export Templates**. Configure Java SDK Path and Android SDK Path in **Editor Settings → Export → Android**. See [Godot's Android export instructions](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) for SDK setup.

From the repository root:

```sh
mkdir -p builds/android
godot --headless --path . --install-android-build-template --export-debug Android builds/android/theseus.apk
```

The install flag writes Godot's Gradle project into `android/` the first time. Later exports can omit it once that directory is present. The export templates package must include `android_source.zip`.

Enable USB debugging on a connected Android phone and install the APK:

```sh
adb install -r builds/android/theseus.apk
adb shell am start -n com.theseus.adventure/com.godot.game.GodotAppLauncher
```

You can also copy the APK to the phone and open it there. The debug APK is for local testing. Store distribution needs a release keystore, an Android App Bundle export using Gradle, and a final package identifier. Keep signing credentials out of Git.

### Android emulator

List installed virtual devices, then start one by name. `Pixel_8` is an example;
substitute a name returned by the first command:

```sh
"$HOME/Library/Android/sdk/emulator/emulator" -list-avds
"$HOME/Library/Android/sdk/emulator/emulator" -avd Pixel_8
```

Once Android's home screen appears, rebuild the APK using the export command above. In another terminal, install and launch it:

```sh
"$HOME/Library/Android/sdk/platform-tools/adb" -e install -r builds/android/theseus.apk
"$HOME/Library/Android/sdk/platform-tools/adb" -e shell am start -n com.theseus.adventure/com.godot.game.GodotAppLauncher
```

`-e` selects the emulator instead of a connected physical phone. Keep the
emulator terminal open while it runs. No architecture changes in Godot's UI
are needed for the enabled ARM64/x86_64 targets.

## iOS

The `iOS` preset targets ARM64 iPhones and iPads running iOS 15 or later. It exports an Xcode project, with bundle identifier `com.theseus.adventure`, version `1.0.3`, and build `4`. It declares `ITSAppUsesNonExemptEncryption` as false, so uploads skip App Store Connect's encryption question. `project.godot` disables `display/window/ios/hide_home_indicator` and `display/window/ios/suppress_ui_gesture` so the Home bar stays visible and a single upward swipe opens the App Switcher or returns Home (automatically pausing gameplay). Its app icon is `assets/art/ui/app_icon.png`, a 1024×1024 painting of Theseus that is also the project icon. The Android preset uses the same art, with `app_icon_adaptive.png` padding it for adaptive launcher masks so circular icons keep his crest.

Install matching Godot export templates and Xcode on macOS. Open **Project → Export → iOS** to review the configured 10-character **App Store Team ID**. Godot requires a valid Team ID and bundle identifier even for a project-only export; use a Team ID belonging to your development team. See [Godot's iOS export instructions](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_ios.html).

```sh
tools/export_ios.sh            # debug: Google's test ads
tools/export_ios.sh --release  # release: registered ad units, for App Store archives
```

The helper requires Python 3 and Xcode's command-line tools, and uses `GODOT` if set. It exports the game, then sets **Architectures** to `$(ARCHS_STANDARD)` in every generated Xcode build configuration. It inspects the exported simulator library and adds an iOS Simulator override matching its available slices. The available simulator architectures depend on the installed export template; the helper prints them. Use it for subsequent exports because a direct Godot export rewrites these settings. The generated Xcode project remains in the ignored `builds/ios/` directory. Import new assets before invoking this export helper.

Open the generated Xcode project in the export directory, select your development team under **Signing & Capabilities**, connect an iPhone or iPad, choose it as the run destination, and run. Xcode manages the device's signing and provisioning. App Store or TestFlight publishing is a separate step.

### iOS Simulator

```sh
open builds/ios/Theseus.xcodeproj
```

In Xcode, choose the **Theseus** scheme and an **iPhone Simulator** run destination, then press **Command-R**. If no simulator is available, install an iOS Simulator runtime through **Xcode → Settings → Components**. The game's Compatibility renderer and the exported simulator library support this path; no manual architecture edits are needed after running `tools/export_ios.sh`.

### Share button

On iOS, the title menu has a **Share** button. It opens the iOS share sheet with a short message and a link to `https://theseus-adventure.web.app`. Players can then send it through Messages, Mail, AirDrop, or an installed app such as X or Facebook. On iPad, the sheet appears as a popover pointing at the button. On macOS and other desktop builds (including a Mac `.dmg`), the title menu detects the desktop platform and shows **Share**, which opens an in-game share menu with **Copy Link**, **Post on X**, **Facebook**, **Email**, and (on macOS) **Mac Share Menu** (`NSSharingServicePicker`). Sharing earns no reward, and the game does not record whether the player shared. Android leaves the button hidden.

The iOS sheet comes from a small GDExtension in `native/ios_share/` with prebuilt debug and release xcframeworks in `addons/ios_share/bin/`. `tools/export_ios.sh` copies `ios_share.gdextension` into `addons/ios_share/` only for the iOS export, hides `addons/macos_share/macos_share.gdextension` while exporting, and restores both afterward. A manual iOS export from the editor leaves out the iOS Share button. Rebuild the iOS frameworks with `tools/build_ios_share.sh`.

The macOS share menu comes from a matching universal (`arm64` + `x86_64`) GDExtension in `native/macos_share/`, built into `addons/macos_share/bin/` with `tools/build_macos_share.sh`. Both build scripts need Xcode's command-line tools, git, and Python 3; they reuse a pinned `godot-cpp` and SCons inside the ignored `builds/native/` directory.

Package a signed universal Mac `.dmg` with `tools/export_macos.sh` (requires the Godot `macos.zip` export template and a **Developer ID Application** certificate in Keychain). The script signs nested libraries (`libmacos_share`) and `Theseus.app` inside-out with Hardened Runtime (`tools/macos_entitlements.plist`) and signs `builds/macos/Theseus.dmg`. For public distribution without Gatekeeper warnings, store an App Store Connect app-specific password once and pass `--notarize`:

```sh
xcrun notarytool store-credentials "theseus-notary" \
  --apple-id "<your-apple-id>" --team-id KVW8V4B9WS --password "<app-specific-password>"
tools/export_macos.sh --notarize
```

Keep all platforms and releases in sync (`tools/check_release_versions.py` runs automatically during `tools/export_ios.sh` and `tools/export_macos.sh` to prevent drift across iOS, macOS, and Android). Pushing a `vX.Y.Z` Git tag triggers `.github/workflows/release.yml`, which verifies that `vX.Y.Z` matches `export_presets.cfg`, builds and notarizes `Theseus.dmg`, archives and cloud-signs the iOS release for App Store Connect / TestFlight (`tools/ios_export_options.plist`), and publishes the matching GitHub Release with `Theseus.dmg` once both jobs succeed. Configure these five GitHub Actions repository secrets once (no iOS certificates or provisioning profiles are needed in CI because Xcode uses App Store Connect Cloud Signing):

| Secret | Value |
| --- | --- |
| `ASC_KEY_P8` | App Store Connect API `.p8` private key (raw PEM or base64; **Admin** role required for Apple Cloud Signing and notarization) |
| `ASC_KEY_ID` | App Store Connect API Key ID |
| `ASC_ISSUER_ID` | App Store Connect API Issuer ID (UUID) |
| `MACOS_DEVELOPER_ID_P12_BASE64` | Base64-encoded `Developer ID Application` `.p12` certificate (`base64 -i cert.p12 \| pbcopy`) |
| `MACOS_DEVELOPER_ID_P12_PASSWORD` | Password used when exporting the `.p12` file |

You can also run `.github/workflows/release.yml` manually via **Actions → Release iOS and macOS → Run workflow** with `dry_run: true` to test both builds without uploading to App Store Connect or publishing a GitHub Release. For manual local releases, build the notarized macOS DMG and publish it to the matching GitHub Release tag (`gh release create vX.Y.Z builds/macos/Theseus.dmg --title "Theseus X.Y.Z"`) so the **Download for macOS** button on `https://theseus-adventure.web.app` always serves the same version as the App Store.

On this Intel Mac, profiling showed the iOS Simulator's OpenGL renderer rasterizing on the CPU. Detected simulators therefore use the separate 320×180 `preview` profile, including the UI, and scale it to the simulated display. This preview is visibly lower resolution and can still run below the game's target frame rate. Phone profiles use a fixed world budget with native-resolution UI. Use the desktop preview commands above for smoother quality comparisons, and test on a physical phone to assess mobile graphics performance.

## App Store release

Follow these screens in order. Values below match Theseus; text marked
**your value** depends on your account or published website. These are manual
instructions, not changes already made in App Store Connect.

### 1. Register the app identifier

1. Open [Apple Developer Account](https://developer.apple.com/account/) and sign in.
2. Select the team that matches `KVW8V4B9WS`. Accept a pending membership agreement if shown.
3. Open **Certificates, Identifiers & Profiles → Identifiers**.
4. Look for `com.theseus.adventure`. If an explicit App ID already exists, continue to step 2 below.
5. Otherwise click **+ → App IDs → Continue → App → Continue**.
6. Enter **Description:** `Theseus`; choose **Explicit** and enter **Bundle ID:** `com.theseus.adventure`.
7. Leave optional capabilities unchecked unless the game actually uses them. Click **Continue → Register**.

[Apple's App ID instructions](https://developer.apple.com/help/account/identifiers/register-an-app-id/).

### 2. Create the App Store Connect record

1. Open [App Store Connect](https://appstoreconnect.apple.com/) → **Apps**.
2. If Theseus is already listed, open it. Otherwise click **+ → New App**.
3. Fill in the dialog:

| Field | Enter/select |
| --- | --- |
| Platforms | iOS |
| Name | `Theseus`, if available; otherwise choose an available name you want to publish |
| Primary Language | English (U.S.), if that is your intended primary listing language |
| Bundle ID | `com.theseus.adventure` |
| SKU | `theseus-ios-001` — internal identifier, not the public app name |
| User Access | Your intended team access; Full Access is suitable if all your App Store Connect users should see it |

4. Click **Create**. The app opens in **Prepare for Submission**.
5. Open **General → App Information**. Set the primary category to **Games**;
   suggested game subcategories are **Action** and **Adventure**. Click **Save**.

[Apple's app-record instructions](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-a-new-app).

### 3. Enter the privacy-policy and website URLs

You need a published privacy page and support page first. Firebase Hosting can
serve them. A local file, localhost URL, or unpublished draft cannot fill these
fields. The actual public URLs are not established by this repository.

1. Open **Apps → Theseus → App Privacy**.
2. Beside **Privacy Policy**, click **Edit**.
3. Paste **your public HTTPS privacy-policy URL** into **Privacy Policy URL**.
4. Leave **User Privacy Choices URL** empty unless you have a corresponding public page. Click **Save**.
5. Select the iOS **1.0.0** version in the left sidebar.
6. Find **Support URL** and paste **your public support-page URL**.
7. Find **Marketing URL** and paste **your developer website's homepage URL**. This is also the website AdMob uses to locate `app-ads.txt`.
8. Click **Save** at the top right.

The app currently has conditional UMP Privacy Choices but no general policy
link. Before submission, add an accessible in-app link to the same published
policy. [Apple requires both the metadata URL and an in-app link](https://developer.apple.com/app-store/review/guidelines/#privacy).

### 4A. Fill in App Privacy

1. Return to **App Privacy** and click **Get Started**. If answers already exist, use **Edit** beside **Data Types**.
2. For this AdMob-enabled build, select **Yes, we collect data from this app**, then **Next**. Third-party SDK collection counts.
3. Use the following checklist when selecting data types, then click **Save**.

These types are declared by the Google Mobile Ads 13.9.0 and UMP 3.1.0
frameworks bundled in the inspected iPhone development build. They are a
concrete starting point for the release declaration, not a completed audit of
which optional SDK behaviors are active.

| Expand this category | Data types declared by the bundled SDKs |
| --- | --- |
| Location | Coarse Location |
| Identifiers | Device ID |
| Usage Data | Product Interaction; Advertising Data |
| Diagnostics | Crash Data; Performance Data; Other Diagnostic Data |

Do not add contact information or online gameplay scores just because the game
stores a local high-score table. Conversely, do not select “No data collected”
because the ads are non-personalized. [Google documents SDK data collection](https://developers.google.com/admob/ios/privacy/data-disclosure).

4. Under **Data Types**, click each selected type. Answer its purpose, linkage,
   and tracking questions, then click **Save**. The inspected manifests declare:

| Type | Declared purposes | Declared linked to identity? | Declared for tracking? |
| --- | --- | --- | --- |
| Coarse Location | Third-Party Advertising; Developer's Advertising or Marketing; Analytics; App Functionality | Yes in Ads; No in UMP | No |
| Device ID | Third-Party Advertising; Developer's Advertising or Marketing; Analytics | Yes | Yes in the generic Ads manifest — verify applicability before publishing |
| Product Interaction | Third-Party Advertising; Developer's Advertising or Marketing; Analytics; App Functionality | Yes in Ads; No in UMP | No |
| Advertising Data | Third-Party Advertising; Developer's Advertising or Marketing; Analytics | Yes | No |
| Crash Data | Analytics | No | No |
| Performance Data | Third-Party Advertising; Developer's Advertising or Marketing; Analytics; App Functionality | No | No |
| Other Diagnostic Data | Third-Party Advertising; Developer's Advertising or Marketing; Analytics | No | No |

**The table records SDK declarations, not instructions to copy every purpose
checkbox.** Determine which apply to the release configuration. In particular,
Theseus requests `npa=1`, `rdp=1`, disables publisher first-party ID, and makes no
ATT request. Those settings alone do not settle Apple's tracking question. The
SDK's generic Device ID tracking declaration is also not proof that this
configuration tracks. Resolve that specific field against SDK behavior before
publishing; do not guess either Yes or No or add an ATT prompt merely to match
the generic manifest.

To inspect the exact build in Xcode: **Window → Organizer → Archives**,
Control-click the release archive and choose **Generate Privacy Report**.
Save the report and open it in Preview. Compare it and the SDK declarations
with the actual configuration. See [Apple's report instructions](https://developer.apple.com/documentation/BundleResources/describing-data-use-in-privacy-manifests)
and [privacy definitions](https://developer.apple.com/app-store/app-privacy-details/).

5. Once the answers are verified, inspect **Product Page Preview**.
6. Click **Publish** at the top right, then **Publish** in the confirmation dialog.

Expected result: the privacy page shows your saved declarations instead of
**Get Started**. Publishing privacy answers does not publish the app itself.
[Apple's exact privacy-screen sequence](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/).

### 4B. Fill in Age Ratings

1. Open **General → App Information**.
2. Scroll to **Age Ratings** and click **Set Up Age Ratings**; use **Edit** if already set.
3. Use the current game's features to answer the controls/capabilities questions:

| Question/feature | Theseus answer |
| --- | --- |
| Parental Controls | No |
| Age Assurance | No — the game does not verify a player's age |
| Unrestricted Web Access | No — no freely browsable in-app web browser |
| User-Generated Content / Social Media | No |
| Messaging and Chat / Shared Location | No |
| Advertising | Yes — between-level AdMob ads |
| Medical or treatment information / health or wellness topics | None/No |
| Profanity / sexual content / nudity | None, based on the current game content |
| Gambling / simulated gambling / loot boxes | None/No |

4. Click **Next** between the content pages. The following require content judgments:

| Content field | Apply this to the actual game |
| --- | --- |
| Cartoon or Fantasy Violence | Repeated mythological combat is central; select the frequent category if classifying those fights as fantasy violence |
| Realistic Violence | Compare Apple's examples with the cinematic human-soldier sword fights; lack of blood alone does not establish None |
| Guns or Other Weapons | Present repeatedly: swords, javelins, spears and other weapons |
| Alcohol, Tobacco, or Drug Use or References | None — the pickup is a generic speed potion, with no alcohol content |
| Horror/Fear Themes | Review Hades and monster scenes against Apple's examples |
| Prolonged Graphic or Sadistic Realistic Violence | None for the current bloodless, non-gory presentation |
| Contests | Consider Apple's definition against the local top-five scores; there are no online tournaments |

These are project-specific observations; the violence/fear frequency choices
and final rating are not verified App Review decisions. Open the category
examples on the page for the borderline entries. [Apple's content definitions](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions).

5. On **Additional Information**, choose **Not Applicable** under **Age Categories and Override** for the intended general-audience release. Do not select **Made for Kids**.
6. Leave the optional age-suitability URL blank unless you have such a page.
7. Click **Save**. The calculated rating now appears under Age Ratings.

[Apple's age-rating screen sequence](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating).

### 4C. Set the download price to Free

1. Open **Monetization → Pricing and Availability**.
2. Under **Price Schedule**, click **Add Pricing**.
3. Select **United States (USD)** as the base storefront if using US pricing.
4. Select **Free / 0.00**, then **Next**.
5. Check the country/region price table still shows free pricing. Click **Next → Confirm**.
6. Confirm **Price Schedule** now shows Free. Click the page's **Save** button if displayed.

Do not enter $0.99: that is the proposed future Remove Ads purchase, not the
current download price. No in-app purchase is implemented.
[Apple's pricing controls](https://developer.apple.com/help/app-store-connect/manage-app-pricing/set-a-price).

### 4D. Select the release countries

1. Stay on **Pricing and Availability**; scroll to **App Availability**.
2. Click **Set Up Availability**.
3. Choose **All Countries or Regions** for worldwide distribution, or **Specific Countries or Regions** for a limited launch.
4. Click **Next**. For a limited launch, check your intended countries and click **Next** again.
5. Click **Confirm**.

Expected result: your selected territories are listed. This does not release
the game before approval. If a territory triggers an additional business or
regional declaration, fill it with your actual account information rather
than inventing an answer. [Apple's availability controls](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/manage-availability-for-your-app-on-the-app-store/).

### 5. Set the version and prepare the release

1. Open the project in Godot: **Project → Export → iOS**.
2. Check these export fields:

| Field | Value |
| --- | --- |
| App Store Team ID | `KVW8V4B9WS`, if this is your publishing team |
| Bundle Identifier | `com.theseus.adventure` |
| Short Version | `1.0.0` for this first public version |
| Version/build | `1` if never uploaded; otherwise the next unused higher build number |

3. Check `advertising/consent_test_device_id` is empty in `project.godot`.
4. Finish the ten-level phone playthrough, ads/consent checks and iPad layout review. Confirm music/art rights and credits; March on Olympos currently has only a bundled-track label in the README.

The last development build used Xcode 26.5 and the iOS 26.5 SDK. Recheck
[Apple's current SDK minimum](https://developer.apple.com/news/upcoming-requirements/)
when uploading. The known [texture-test discrepancy](performance.md#texture-memory-budget)
is separate from successful native compilation.

### 6. Generate the release Xcode project and set signing

1. In a terminal at the repository root, run:

```sh
godot --headless --path . --editor --import
tools/export_ios.sh --release
open builds/ios/Theseus.xcodeproj
```

2. In Xcode's left navigator, click the blue **Theseus** project icon.
3. Under **TARGETS**, select **Theseus**. Open **Signing & Capabilities**.
4. Check **Automatically manage signing**. Choose your publishing team in **Team**; verify **Bundle Identifier** is `com.theseus.adventure`.
5. If Xcode needs an account, use **Xcode → Settings → Accounts → + → Apple Account**, sign in, then return to the target.
6. Open the target's **Info** tab. The current export emits empty **Privacy - Camera Usage Description**, **Privacy - Microphone Usage Description**, and **Privacy - Photo Library Usage Description** values. Remove the unused keys for a release with no such access, or supply accurate purposes for genuinely used features. Theseus itself has no camera, recording, or photo-library gameplay feature. Check the SDK integration before removing a required key. Exports regenerate this file, so check it again after exporting.

The `--release` Godot export is required; changing only Xcode's configuration
on a Godot debug export does not replace the packed debug game.

### 7. Archive and upload the build

1. In Xcode's toolbar, select the **Theseus** scheme and **Any iOS Device (arm64)** or the equivalent generic iOS destination.
2. Choose **Product → Scheme → Edit Scheme**. Select **Archive** on the left.
3. Set **Build Configuration → Release** and click **Close**.
4. Choose **Product → Archive** and wait for it to finish.
5. In **Window → Organizer → Archives**, select the new Theseus archive. Confirm its version and build number.
6. Click **Validate App** when offered, follow the signing prompts, and fix reported errors.
7. Click **Distribute App → App Store Connect**. Choose **Upload** if Xcode offers a separate upload/export choice.
8. Continue through the signing screens, review the summary, and click **Upload**. Button groupings can differ between Xcode releases.
9. Wait for processing. Open **App Store Connect → Apps → Theseus → TestFlight → iOS** and confirm the uploaded version/build appears.

If it does not appear, check the processing email and Xcode's delivery log.
Do not repeatedly upload the same build number. [Apple's upload instructions](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/).

### 8. Fill in the version page and test the uploaded build

1. In **TestFlight → Internal Testing**, create/select an internal group, add your eligible App Store Connect user, select the processed build, and install it through TestFlight on your phone. Complete export-compliance prompts if shown. External testers are optional and require their own beta-review flow.
2. Return to the app's **iOS 1.0.0** version page in the left sidebar.
3. Fill the product-page fields. Suggested draft copy follows; replace the personal/contact/URL fields with your real values:

| Field | Value or draft |
| --- | --- |
| Subtitle | `An ancient-world adventure` |
| Description | `Guide Theseus through ten ancient-world levels, from Athens and Troy to Egypt, Atlantis, Knossos, and the Labyrinth. Run, jump, duck, and fight mythological enemies. Defeat the Minotaur to finish the journey.` |
| Keywords | `greek,mythology,action,adventure,platformer,theseus` |
| Support URL | Your published HTTPS support page |
| Marketing URL | Your developer website homepage |
| Copyright | `2026` followed by the actual rights holder's name |
| Promotional Text | Optional; leave blank for now if you have no copy |

4. In **App Previews and Screenshots**, upload real landscape screenshots to the required iPhone and iPad slots. Use a large iPhone simulator and a 13-inch iPad simulator if the connected iPhone's screenshots do not match the required sizes. App-preview video is optional.
5. Click **Save**. Follow [Apple's screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications), not the README's desktop image dimensions.

### 9. Attach the build and submit it

1. Stay on the **iOS 1.0.0** version page. Scroll to **Build** and click **+**.
2. Select the processed `1.0.0` build you intend to release. Click **Done → Save**.
3. If it shows **Missing Compliance**, click **Manage** and complete the encryption questions for the actual app/SDKs. The current export declares `ITSAppUsesNonExemptEncryption=false`; verify that remains accurate rather than answering based only on the field name. [Apple's build-selection instructions](https://developer.apple.com/help/app-store-connect/manage-builds/choose-a-build-to-submit).
4. Under **App Review Information**, uncheck **Sign-in required** because there is no player login. Enter your real review contact name, email and phone number.
5. In **Notes**, suggested factual text is:

> Theseus is a ten-level, single-player side-scrolling game. No player account is required. On iOS, a ready interstitial may appear after completing Levels 1–9, before results; unavailable ads are skipped. No interstitial appears on death or final victory. Privacy Choices appears when Google's UMP reports it is required. The Share button on the title screen opens the iOS share sheet with a link to the game's website. Sharing is optional and unlocks no rewards.

6. Under **App Store Version Release**, choose **Manually release this version** if you want to control launch after approval.
7. Click **Save**, then **Add for Review** at the top right. Resolve any red field errors and repeat.
8. Open **Draft Submissions** or **App Review**, review the draft, then click **Submit for Review**.

Expected result: **Waiting for Review**, then **In Review** when Apple starts.
**Add for Review** alone does not submit the app. [Apple's submission instructions](https://developer.apple.com/help/app-store-connect/manage-submissions-to-app-review/submit-an-app/).

### 10. Publish after approval and connect AdMob

1. If using manual release, open the version marked **Pending Developer Release** in App Store Connect. Click **Release This Version → Confirm**. Wait for the public listing to become downloadable.
2. In AdMob, open the existing **Theseus — iOS** app, choose **Add store**, find the public App Store listing, and link it. Do not create a duplicate AdMob app.
3. Copy the personalized `app-ads.txt` snippet from AdMob and publish it at your developer website's root. Confirm the App Store listing's **Marketing URL** points to that website.
4. Return to AdMob and check `app-ads.txt` verification and app-readiness status. Limited ad serving can continue until Google completes its separate review.

[Apple's manual-release controls](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/select-an-app-store-version-release-option/),
[Google's app-ads.txt instructions](https://support.google.com/admob/answer/9363762),
and [app readiness instructions](https://support.google.com/admob/answer/10564477).

## Ads

Levels 1–9 use this flow: **finish temple entry → 0.35-second transition → ready
ad → results → Continue → next level**. Results and Continue stay hidden until
the ad closes or fails to show. Gameplay and the countdown remain paused
throughout. If no ad is ready or consent status does not permit ads, results
appear immediately without waiting for a load; a late-loading ad cannot
interrupt them. Replay, Title, death, Hades, and the final Level 10 victory do
not show an ad. See [Google's placement guidance](https://support.google.com/admob/answer/6201350).

Theseus's iOS AdMob app ID is configured under `admob/general/ios/app_id` in `project.godot`: `ca-app-pub-9323307074562151~5989083331`. Its registered interstitial unit is `ca-app-pub-9323307074562151/2070019624` in `scenes/ui/level_ads.gd`. These identifiers are distinct from the Apple bundle identifier, `com.theseus.adventure`.

Android's AdMob app ID is configured under `admob/general/android/app_id`: `ca-app-pub-9323307074562151~4923413670`. Its registered between-level interstitial unit is `ca-app-pub-9323307074562151/3770627453` in `scenes/ui/level_ads.gd`. The Android package name remains `com.theseus.adventure`.

Debug mobile exports use Google's demo interstitial units, even with the registered app IDs. Desktop touch previews do not request ads. `advertising/production_enabled` is `true`, so release exports request the registered units. Setting it to `false` makes release builds skip SDK initialization and ad requests while results and Continue proceed normally.

### Consent

At launch, `LevelAds` asks Google's User Messaging Platform (UMP, bundled in the AdMob plugin's native libraries) for the player's consent status. When a published AdMob message applies, such as the European regulations message, UMP shows it before any ad is requested. The Mobile Ads SDK starts only when the status is `OBTAINED` or `NOT_REQUIRED`; while consent is required or unknown, results appear without an ad. A choice saved in an earlier session lets ads start immediately, and a failed refresh, for example offline, keeps that saved choice.

Where UMP reports that privacy options are required, the title menu shows **Privacy Choices**, which reopens Google's privacy options form. Elsewhere the button stays hidden.

The messages themselves are configured in AdMob under **Privacy & messaging**. To see the European message from outside Europe on a debug build, run once on the device and copy the hashed device ID that the UMP SDK prints to the Xcode console. Then add it temporarily to `project.godot` and export again:

```ini
[advertising]
consent_test_device_id="<hashed device id>"
```

Remove it before committing; `tests/level_ads.gd` fails while it is set. Debug builds with that setting force the European geography for that device only. Release builds ignore it.

Every interstitial request sets `npa=1` (non-personalized ads) and `rdp=1`
(restricted data processing), and SDK initialization disables publisher
first-party ID. These settings apply regardless of the form response. The
repository cannot verify which messages are published in the AdMob console:
UMP and that external configuration determine which forms appear, including
whether a US player sees privacy options. Do not describe the game as collecting
no data based solely on these flags. Non-personalized ads can still use
identifiers for frequency capping and reporting, with consent where required.
See [Google's consent setup](https://developers.google.com/admob/ios/privacy)
and [non-personalized ads guidance](https://support.google.com/admob/answer/7676680).

UMP privacy choices and Apple's App Tracking Transparency permission serve
different purposes. The game currently makes no ATT permission request. Check
the actual native SDK behavior and configuration when completing App Store
privacy disclosures; if the integration tracks under Apple's definition, ATT
permission is required. See [Apple's privacy and data-use guidance](https://developer.apple.com/app-store/user-privacy-and-data-use/).

Once the app is publicly listed, link the existing iOS entry to its App Store listing and complete `app-ads.txt` verification and AdMob's readiness review. Registration alone does not enable full ad serving.

The first iOS export adds the Google Mobile Ads package to the Xcode project. Xcode downloads it on the first build, which needs a network connection.

Check identifier selection, consent gating, non-personalized request parameters, ad-before-results ordering, paused gameplay, dismissal and failure recovery, late-loading ads, and direct continuation:

```sh
godot --headless --path . --script res://tests/level_ads.gd --fixed-fps 60
godot --headless --path . --script res://tests/level_ads.gd --fixed-fps 60 -- --mobile-controls
```

## Verification

The mobile interaction check sends actual Godot touch and drag events through the native touch buttons. It covers movement, simultaneous jump/sword input, crouching, downward thrust, canceled touches, sliding direction changes, pause/resume, focus loss, Android Back, safe-area bounds, scene changes, and menu button bounds.

```sh
godot --headless --path . --script res://tests/mobile_controls.gd --fixed-fps 60 -- --mobile-controls
godot --headless --path . --script res://tests/mobile_controls.gd --fixed-fps 60
godot --headless --path . --script res://tests/mobile_art.gd
godot --path . --script res://tests/mobile_rendering.gd --fixed-fps 60 -- --mobile-controls
godot --headless --path . --script res://tests/mobile_controls.gd --fixed-fps 60 -- --mobile-controls --mobile-render=720
godot --headless --path . --script res://tests/mobile_controls.gd --fixed-fps 60 -- --mobile-controls --mobile-render=540
```

The second command checks desktop controls and integer scaling. The combat,
animation, Hades, and all ten `tests/level_N_smoke.gd` suites also have desktop
coverage. Run a relevant smoke suite again with `-- --mobile-controls` when
checking touch interactions; no desktop test establishes native-device behavior.

The artwork check verifies mobile-safe texture dimensions, complete atlas regions,
and visible pixels for Theseus and every enemy type. The touch checks use
simulated display-inset fixtures for an iPhone, an Android phone, and a tablet;
those fixtures are not physical-device tests.

The rendering check reads back the actual world targets, verifies screen markers through the world and final composition for all ten levels, compares identical movement/jump/sword-frame histories across profiles, checks left/right safe-area layouts and display resizes, and sends a real mouse click through the presentation layer to a title button. [Performance measurements](performance.md#mobile-rendering-budget) separate hardware browser results from software-rendered simulators.

Before accepting a device build, play each level and check simultaneous touches, one-thumb Jump-then-Sword strikes against high birds, sword timing, ducking under birds, spike-pit recovery, temple entry, pause/resume, and countdown expiry and entrance retries. Check both landscape directions, notched screens, interruption by another app, frame rate, audio, and heat. Desktop simulation and package validation do not establish device performance or battery use.

Generated builds live in the ignored `builds/` directory. Export credentials and Godot's `.godot/` cache remain ignored.

Atlantis adds a repeating fill/drain tide. Water reduces Theseus's horizontal
speed by up to 30% and slows his walk cadence. Above half tide, all Merfolk pursue at double
speed and charge with a Spartoi-style lunge. At half tide or lower, they use
their normal attacks. Read the tide from the waterline. Theseus keeps the same jump height
and attack timing. The render
profile regression compares underwater physics and sword-frame histories at
native, simulator preview, 540p, and 720p budgets.
