# Test record · v1.0.0

The suite runs on Godot 4.8 stable in headless mode. Run `tests/verify.sh` from the project root. It checks for script errors as well as exit status. The build host logs one macOS certificate-store diagnostic at engine startup, including for empty programs. The runner filters only the known `ret != noErr` condition. Gameplay is local.

## Mandatory cases

|#|Automated evidence|Result|
|---|---|---|
|1|regression.gd · Lose three lives on each actual floor. Reload after losing lives. Check deletion and a clean Basement. Restart directly from the last fight.|Pass|
|2|test_brain.gd · Break sight behind a wall. Move without making noise. Verify search memory and expiry.|Pass|
|3|test_brain.gd · Compare a thrown toy at 24 and 26 m, each sound threshold and wall attenuation.|Pass|
|4|test_brain.gd and regression.gd · Stand still at contact, throw past the patch, reload, reject a front approach and take the key from behind.|Pass|
|5|test_brain.gd · Occupy the same cover during two searches. Only the Elf inspects and finds the player.|Pass|
|6|test_brain.gd · Interrupt pursuit, a pending attack and an inspection with the carol. Leave a check unseen.|Pass|
|7|run.gd · Check body, closed and open core. Sweep 61 firing distances from 2 to 8 m at two heights. The route bot hits the open core during active gameplay.|Pass|
|8|test_brain.gd and rehearsal.gd · Check 12 seconds from arrival. Stay in the chamber an extra 15 seconds and leave by the shortcut.|Pass|
|9|regression.gd · Move 5 cm across the candle boundary with one physics tick left before impact. Compare an unprotected hit.|Pass|
|10|run.gd and regression.gd · Ignite during wind-up, discard active shots, save during the thaw and collect exactly one relic.|Pass|
|11|test_brain.gd, regression.gd and rehearsal.gd · Verify both retries and a single 120 → 60 → 30 → 0 sequence. Reload the crash and the open door.|Pass|
|12|check.py and regression.gd · Scan early story, labels, menus and quest text. Check the assembly trigger, held model and reset on a new run.|Pass for text and state. Human check for visual spoilers.|
|13|regression.gd · Miss bait repeatedly, fire all five candies, recover glue repeatedly, enter wrong codes, reload and recover.|Pass|

## Full journey

The automated player uses the room grid, follows a continuous route with movement input and turns the camera programmatically. It knows positions and puzzle answers. It reads the passcode, uses normal interaction and projectile handlers, and advances cinematics in large time steps. It aims using the enemy’s position and velocity. No floor skip, position teleport, granted item, direct damage or paused enemy is used in this route. The run uses an isolated save, mutes the mix and disables flashing and shake. It reaches the actual credits panel by crossing the exit. Separate tests inject keyboard and controller events. The route exercises game logic and cannot establish clue discoverability.

The source run reported 61 interactions, 622.8 metres and 137.3 seconds of simulation excluding cinematics. Recorded boss HP was 120, 108, 96, 84, 72, 60, 30, 20, 10 and 0. The ZIP build script requires this same success marker from the exported arm64 Mac executable and from the exported Windows data pack loaded on macOS. A native Windows launch remains a separate check.

## CPU profile

The headless soak on the build host ran 18,000 fixed ticks per floor, totalling 108,000 ticks or 30 simulated minutes. It measures AI, navigation, movement, climate and shots. It excludes loading, rendering, menus, audio playback, disk writes and the OS event loop. It deliberately repeats each floor after losses, and splits roof time evenly between phases.

|Area|Mean ms|99th percentile ms|Slowest ms|
|---|---:|---:|---:|
|Prison|0.0205|0.021|5.029|
|Candy|0.0191|0.025|3.262|
|Toys|0.0162|0.019|3.273|
|Wrapping|0.0225|0.025|3.246|
|Workshop|0.0207|0.036|3.635|
|Terrace|0.0061|0.030|2.526|

The longest steps included navigation grid creation. No measured step exceeded 16.67 ms in this run. The 60 FPS display target is unverified. The build environment could not launch a graphical Godot window. See PLAYTEST.md for real screens, input devices, audible localization, accessibility, difficulty, comfort, stability and enjoyment. Save interruption is simulated with truncated files. A real process interruption during a write and OS-level power loss still need device testing.

## Package checks

After export, both ZIPs passed decompression checks. A second extraction outside the project loaded the arm64 app and its ad hoc signature passed strict verification. Its executable completed the headless New Game to credits journey. The x86-64 Windows GUI binary was identified and its sibling data pack completed that journey on the Mac host. Both reported the same 61 interactions and 622.8 metres. No Windows executable was run.
