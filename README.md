# Retro Race

A fast, endless 3D traffic racer for Android, made with Godot 4 and GDScript.
Dodge traffic, chain close calls, collect Retros and unlock new cars and maps.

<p>
  <img src="screenshots/menu.png" width="240" alt="Main menu">
  <img src="screenshots/neon-city.png" width="240" alt="Racing through Neon City">
  <img src="screenshots/green-pass.png" width="240" alt="Driving through Green Pass">
</p>

## Download

**[Download Retro Race for Android (APK)](https://github.com/sahilmurhekar/retrorace/releases/latest/download/RetroRace.apk)**

1. Open the link on your Android phone and tap the downloaded file.
2. If Android asks, allow your browser to install apps.
3. Tap **Install**.

Needs a 64-bit Android phone. Your progress is saved on your device.
In-app purchases are not available in this version.

## Features

- **20 vehicles**, each with its own top speed, handling and nitro
- **10 maps**, from Neon City and Green Pass to Volcano Ridge and Moon Base,
  each with four times of day
- **Rising difficulty:** speed and traffic both build up during a run, and
  every row of traffic leaves at least one lane open
- **Close calls** that build a combo of up to x5 and refill nitro
- **Pickups:** Retros, nitro and one-hit shields
- **Missions** with growing targets and rewards
- **Settings** for music, sound effects, vibration, steering sensitivity,
  graphics quality and an FPS display
- **Automatic resolution scaling** to help slower phones stay near 60 fps

Almost everything is generated in code: the cars, scenery, skies, sound effects
and soundtrack. There are no imported 3D models, textures or audio files.

## Controls

| Action | Phone | Keyboard |
|---|---|---|
| Steer | Drag left or right | Left / Right or A / D |
| Nitro | Double-tap and hold, or hold a second finger | Up, W or Space |
| Pause | Pause button | P or Esc |

Hitting traffic without a shield ends the run. Touching the barrier always does.

## Run the project

1. Install [Godot 4.3 or newer](https://godotengine.org/download) (standard version).
2. Clone or download this repository.
3. In Godot, choose **Import** and select `project.godot`.
4. Press **F5**.

In the editor, the Retros packs in the Store are free, for testing.

## Build for Android

1. Install OpenJDK 17 and the Android SDK, and set both paths in
   **Editor Settings > Export > Android**.
2. Install the export templates from **Editor > Manage Export Templates**.
3. Open **Project > Export > Android** and click **Export Project**.

## Project structure

| File | Purpose |
|---|---|
| `main.gd` | Game flow, input, traffic, crashes, scoring and missions |
| `race_world.gd` | Road, scenery, sky, lighting and road bends |
| `map_themes.gd` | Colours, terrain and landmarks for each landscape |
| `map_catalog.gd` | Map names and prices |
| `car_factory.gd` | Builds the car, traffic and pickup models |
| `car_catalog.gd` | Car names, prices and stats |
| `game_hud.gd` | Menus, store, settings and the driving display |
| `game_audio.gd` | Generated sound effects and music |
| `store_billing.gd` | Google Play purchases (work in progress) |
| `save_store.gd` | Saving and loading progress |

Saves store cars and maps by row number, so always add new entries at the end
of the two catalogues. Never reorder or delete rows.

## Roadmap

- [ ] Finish and test Google Play purchases
- [ ] Publish on Google Play

## Credits

- Engine: [Godot Engine](https://godotengine.org)
- Fonts: Russo One, Racing Sans One and Mr Dafoe, from Google Fonts

## License

Copyright (c) 2026. All rights reserved.
You may view this code, but you may not reuse, republish or sell it without
permission.
