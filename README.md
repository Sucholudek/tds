# Arena Survivors

Top-down (3D) survivor-roguelike shooter built in Godot 4.7. Survive a single 5-minute round in an arena — enemies spawn continuously and get tougher as the clock runs down, killing them drops XP that levels you up with a choice of upgrades.

**Play in browser:** https://sucholudek.github.io/tds/

## Controls
- Move: `WASD` / arrow keys
- Combat is automatic — you fire at the nearest enemy

## Running locally
Open the project folder in Godot 4.7 (or newer 4.x) and run the main scene (`scenes/world/Arena.tscn`).

## Web build
Pushing to `main` runs [.github/workflows/deploy-pages.yml](.github/workflows/deploy-pages.yml), which exports the project for Web via the Godot CLI and publishes it to GitHub Pages automatically.
