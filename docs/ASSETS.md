# The Haunted Christmas Factory · Asset register

The original project artwork, models, text, music and sound effects were created for Shan’s game. They include no sourced recordings, external character models, stock art or licensed carol arrangements. No separate third-party licence applies to this original material. The archive does not grant a new open-source licence to the game.

|Asset or group|Source in the project|Origin and licence|
|---|---|---|
|Factory seal, app and executable icons|assets/FactorySeal.svg|Original vector art, rendered by the exporter|
|Exterior, entrance gates, parcel, lamps, trees and street|scripts/exterior.gd|Original procedural geometry|
|Architecture, signage, room lights, doors, safe rings, portal, seal, tree, snow and glue lane|scripts/stage.gd|Original procedural geometry and engine primitives|
|Room dressing, cover, skyline, bunks, conveyors, miniature toys and machinery|scripts/Furnish.gd|Original procedural geometry|
|Drawings, puzzle devices, pickups, cabinets, desks, gifts, key and locks|scripts/Props.gd|Original procedural geometry|
|Six enemy rigs, faces, costumes, moving joints, sleigh and breakaway pieces|scripts/EnemyModel.gd|Original procedural geometry and poses|
|Courier gloves, first-person equipment and actions|scripts/Hands.gd|Original procedural geometry and poses|
|Flat facets, solid forms, cables, rings and emissive trim|scripts/Facets.gd|Original mesh generation|
|Thrown props and projectile meshes|scripts/game.gd|Original materials on engine primitives|
|Menus, journal, cursor, symbols, life icons, snowflake and HUD|scripts/interface.gd|Original vector drawing code|
|Narrative, notes, clues and layout plans|data/story.json, data/plans.json and scripts/quests.gd|Original project text and layout based on Shan’s brief|
|Six overhead maps|docs/maps/0.svg through 5.svg from tests/layout.py|Original plan drawings|
|System typefaces|scripts/interface.gd requests local families and fallbacks|Provided by the OS under its own terms. No system font files are distributed.|
|Godot 4.8 stable, stock resources, font fallback, export template and bundled dependencies|ENGINE-NOTICES.txt|Godot is MIT licensed. The bundled notices list component-specific terms.|

## Sound register

Every WAV below is an original synthesized project asset. The same project rights apply to all 53. The offline generator in tools/generate_audio.py uses Python and NumPy for synthesis. Neither tool is shipped inside the playable game. The game reads local Godot imports of the WAVs. Audio import sidecars contain settings, with no extra sampled material.

|File in assets/audio|Seconds|Sample rate in Hz|Channels|
|---|---:|---:|---:|
|bang.wav|1.350|22050|1|
|bell.wav|1.570|22050|1|
|cannon.wav|1.620|22050|1|
|carol.wav|30.000|22050|1|
|cells.wav|16.000|22050|1|
|chain.wav|1.720|22050|1|
|chime.wav|1.940|22050|1|
|clink.wav|0.570|22050|1|
|cold.wav|1.500|22050|1|
|crackle.wav|1.160|22050|1|
|crash.wav|2.450|22050|1|
|dive.wav|1.910|22050|1|
|door.wav|1.650|22050|1|
|eat.wav|1.270|22050|1|
|embers.wav|16.000|22050|1|
|flame.wav|1.320|22050|1|
|frost.wav|24.000|22050|1|
|glue.wav|1.000|22050|1|
|growl.wav|1.520|22050|1|
|heavy.wav|1.500|22050|1|
|hum.wav|1.250|22050|1|
|hurt.wav|1.400|22050|1|
|hush.wav|16.000|22050|1|
|impact.wav|0.880|22050|1|
|laugh.wav|3.000|22050|1|
|lift.wav|2.250|22050|1|
|light.wav|1.120|22050|1|
|machinery.wav|16.000|22050|1|
|march.wav|24.000|22050|1|
|melt.wav|1.720|22050|1|
|music.wav|1.210|22050|1|
|paper.wav|0.940|22050|1|
|peace.wav|24.000|22050|1|
|pickup.wav|0.650|22050|1|
|ribbon.wav|24.000|22050|1|
|shot.wav|0.520|22050|1|
|sleigh.wav|1.540|22050|1|
|snow.wav|0.970|22050|1|
|step.wav|0.310|22050|1|
|storm.wav|24.000|22050|1|
|sugar.wav|24.000|22050|1|
|theme.wav|24.000|22050|1|
|throw.wav|0.470|22050|1|
|toy.wav|0.940|22050|1|
|unlock.wav|1.100|22050|1|
|voice.wav|1.400|22050|1|
|warden.wav|24.000|22050|1|
|warm.wav|3.000|22050|1|
|wind.wav|1.910|22050|1|
|windbed.wav|16.000|22050|1|
|wood.wav|0.730|22050|1|
|wrap.wav|16.000|22050|1|
|wrong.wav|0.600|22050|1|
