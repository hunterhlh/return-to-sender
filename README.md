# Return to Sender
Fire a cardboard box from a warehouse cannon and bounce it all the way to the porch. Godot 4.6, iOS and Android.

![Home screen](docs/img/home.jpg)

| | |
|---|---|
| ![Downtown](docs/img/downtown.jpg) | ![Customs gate](docs/img/customs.jpg) |
| ![Cactus Highway](docs/img/desert.jpg) | ![Frostbite Pass](docs/img/snow.jpg) |
| ![Moon Base](docs/img/moon.jpg) | ![Delivered](docs/img/delivered.jpg) |


- Open the folder in Godot 4.6 and press Play. Mouse click = tap. Shift = wings, R = rocket.
- `docs/LAUNCH_GUIDE.md`: phone builds, ads, the subscription, and the store checklist.
- `docs/DESIGN.md`: why the game works the way it does, and the playtest numbers.

| Where | What |
|---|---|
| `scripts/data.gd` | Every number you would want to tune: prices, routes, goals, ad timing |
| `scripts/sim.gd` | The rules of a flight, with no graphics |
| `scripts/world.gd` | Drawing, particles, camera |
| `scripts/ui.gd` | Menus and the in-flight display |
| `scripts/game.gd` | Ties it together |
| `scripts/money.gd`, `money_native.gd` | Ads and subscription |
| `art_src/` | Scripts that sculpt and render all the art (needs `pip install bpy`, Python 3.13) |
| `tools/` | Test bots, touch tests, screenshots |

Tests: `godot --headless --path . -s tools/touch.gd` (controls), `tools/soak.gd` (long random play), `tools/bots.gd` (balance), `tools/worlds.gd` (each world's special mechanics).

Fonts: Lilita One and Nunito, both under the SIL Open Font License (licenses in `fonts/`). All art, music and sound were generated for this project.

## Status
Early build (0.2). Phone builds need your own Apple signing secrets, and ads and purchases use test stand-ins until the plugins are installed.

## Rights
Copyright 2026. All rights reserved. The code is public to look at and learn from; please don't republish the game or its art. The two fonts keep their own open licenses.
