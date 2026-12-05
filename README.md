# Rustaccordion

2026-27 LTS project

## Home screen

The game now boots into a black-and-white snow cave home screen.

- **START** — fades out and loads the first level (`res://scenes/game.tscn`).
- **SETTINGS** — volume slider and fullscreen toggle (saved to `user://rustaccordion_settings.cfg`).
- **LANGUAGE** — cycles English → French → Spanish and updates the whole menu.
- Animated snow falls in front of the cave and slowly collects into drifts on the ground.
- Keyboard and gamepad friendly: focus starts on START, `Esc` closes Settings.

## Run it

1. Open this folder as a project in **Godot 4.7** (or newer).
2. Press **F5**. The main scene is set to `scenes/home_screen.tscn`.

To open the first level directly, run `scenes/game.tscn` (F6).

## Files added for the home screen

- `scenes/home_screen.tscn`
- `scripts/home_screen.gd`
- `scripts/snow_field.gd`
- `assets/cave_home.svg` (scalable black-and-white cave background)
