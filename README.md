# The Haunted Christmas Factory

**v1.0.0 · Single player · First-person survival horror and puzzles**

Alex’s last delivery of Christmas Eve takes them into the closed Vale Toy Factory. Find out who left the drawings, learn each guard’s rules and get to the tree on the roof.

[Walkthrough with maps and puzzle answers](docs/Factory-Walkthrough.pdf) · [Installation](docs/INSTALL.txt) · [Test results](docs/QA.md)

## Start playing

Open **Releases** on GitHub and choose the v1.0.0 ZIP for your platform. Extract the whole archive into a new folder. Neither the editor nor an internet connection is needed.

- **Apple Silicon Mac** — Open `HauntedChristmasFactory.app`. The app is ad hoc signed and has no Apple notarization.
- **Windows x86-64** — Open `HauntedChristmasFactory.exe`. Keep `HauntedChristmasFactory.pck` beside it. The executable is unsigned.
- If the operating system blocks an unverified package, you can run the source project in the pinned Godot editor. See [installation notes](docs/INSTALL.txt).

Select **New game**. On the first floor, turn toward the west cells and read all four drawings. The small compass shows your heading. Aim at a nearby object for its prompt. Use the journal to review clues. The elevator lists any missing requirements.

|Action|Keyboard and mouse|Xbox-style gamepad|
|---|---|---|
|Move and look|WASD and mouse|Left and right sticks|
|Run or crouch|Hold Shift or Ctrl|Hold LB or RB|
|Interact, read, hide or exit hiding|E|A|
|Use held tool or fire|Left mouse|RT|
|Throw|G|X|
|Inventory, notes and book|Tab|Y|
|Pause|Esc|Start|
|Navigate menus|Arrow keys, Enter, Esc or mouse|D-pad or stick, A, B|
|Change a dial|Left/right select, up/down adjust|D-pad left/right select, up/down adjust|
|Submit a puzzle|Enter|Start|
|Skip a cinematic when offered|Space|A|

Tools equip automatically. Throwing uses a carried bait item first. Otherwise, the environment supplies loose props. You can type numbers directly on numeric locks. Change bindings, caption display, sensitivity, field of view, brightness, flashing, camera shake or the three audio levels in Settings. A conflicting binding swaps with the previous one.

## Progress

A new floor gives three lives. An ordinary loss keeps solved puzzles and items. The third loss on the same floor deletes the run, including the backup. Choose **Start again** to begin at the Basement. **Continue** loads at the current floor entrance. Lift travel is one way. The game autosaves locally and clears the run after escape.

Godot stores `vale_run.json`, its `.bak` and `factory_preferences.json` in the game’s user-data folder. To locate it, use **Project → Open User Data Folder** in the editor. Quit before copying a save. Configuration is independent of the current run.

## Source and builds

Use **Godot 4.8 stable standard, 4.8.stable.official.6b1d9928d**. This project uses GDScript, the Compatibility renderer and one metre per world unit. The target is a resizable 1920 × 1080 window at 60 FPS.

1. Extract the source ZIP. Import `Factory/project.godot` in the editor and run the project with F5. Allow the initial audio import to finish. In a debug build only, F3 toggles the enemy overlay. With the overlay visible, 1 through 6 load a floor for testing. Use a test profile for debugging.
2. For command-line builds on Apple Silicon, install the [Godot 4.8 standard editor and matching export templates](https://godotengine.org/download/archive/4.8-stable/). Use the editor’s export template manager. The release script uses the macOS command-line tools, `file`, `zip` and `unzip`. Python 3 is used by the checks.
3. From the directory containing `project.godot`, set `GODOT` to the executable and run the following commands.

```sh
export GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
./build.sh
./tests/verify.sh
./release.sh exports
```

The build script imports assets and launches a headless smoke test. The verifier exercises the gameplay rules, AI, UI, audio data, retry scenarios, CPU soak and a complete route. The release script exports Mac and Windows packages, validates the Mac signature and Windows binary format, then requires both the Mac executable and Windows data pack to reach the credits on the Mac host. The Windows executable requires a separate Windows machine for native verification.

For just the full route after import, run `"$GODOT" --headless --path . --quit-after 300 -- --factory-test`. The test flag is active only in headless mode and uses an isolated run slot. An optional graphics capture test, `"$GODOT" --path . --script tests/renders.gd`, requires a working display. Set FACTORY_CAPTURES to a writable directory or look in the user-data captures folder.

The source includes all WAVs and maps. Running `python3 tests/layout.py` regenerates the plans and six SVGs. Running `python3 tools/generate_audio.py` regenerates the sound files and requires NumPy. Neither step is necessary for an ordinary build.

## Repository guide

|Folder|What it contains|
|---|---|
|[scenes](scenes) and [scripts](scripts)|The [entry scene](scenes/factory.tscn), [main game loop](scripts/game.gd), [enemy AI](scripts/brain.gd), [puzzles](scripts/quests.gd), saves and interface|
|[data](data)|Floor layouts, enemy behaviour, tuning values and story text|
|[assets](assets)|The game icon and 53 original audio files. The scripts generate 3D models during play.|
|[tests](tests) and [tools](tools)|Regression tests, performance checks, map generator and audio synthesis|
|[docs](docs)|Player walkthrough, floor maps, design notes, test results and engine notices|

The playable builds belong in GitHub Releases. The [v1.0.0 checksums](docs/SHA256SUMS.txt) cover the Windows and Mac packages, the original source ZIP and the walkthrough. GitHub’s automatically generated source archives can have different checksums.

## Project records

- [Progress by task](PROGRESS.md) and [implementation decisions](DECISIONS.md)
- [QA results and limitations](docs/QA.md) and [human playtest sheet](docs/PLAYTEST.md)
- [Asset register](docs/ASSETS.md) and [engine notices](docs/ENGINE-NOTICES.txt)
- [Story and scene direction](docs/Direction.md), [maps](docs/maps), [puzzle solutions](docs/Puzzles.md), [inventory rules](docs/Inventory.md), [damage cases](docs/Damage.md) and [checkpoint chart](docs/Reset.md) contain spoilers.

Story and game design by Shan. Development with Codex. Made with Godot Engine.
