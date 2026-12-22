## Factory progress

Tasks run in order. PASS refers to the named check only. Hardware and player signoff are separate.

- T01 | PASS Target sheet in docs/Target.md, verified Godot 4.8 binary | Next T02
- T02 | PASS Read-through from parcel to credits, mystery isolated in assembly | Next T03
- T03 | PASS Mapped six loops, checkpoints, gates, cover and pickups. Trace in docs/maps | Next T04
- T04 | PASS Unique dial solution + clue order verified with tests/check.py | Next T05
- T05 | PASS All IDs traced in docs/Inventory.md | Next T06
- T06 | PASS Reset chart in docs/Reset.md | Next T07
- T07 | PASS Damage arithmetic in docs/Damage.md, tests/check.py | Next T08
- T08 | PASS Clean folder import and three-frame headless launch via build.sh | Next T09
- T09 | PASS One second at each stance and zero input, tests/run.gd | Next T10
- T10 | PASS Focus, wall occlusion, throw placement and swept movement | Next T11
- T11 | PASS Unique inventory, recipe rollback and candy cap | Next T12
- T12 | PASS Wrong lock attempts leave all gates closed, key spend and lift list verified | Next T13
- T13 | PASS Six third deaths, overlapping hits and fresh lives | Next T14
- T14 | PASS Atomic temp interruption and corrupt-primary recovery tests | Next T15
- T15 | PASS Transition log and timers in test_brain.shared_ai | Next T16
- T16 | PASS Grid routing around storage crate with continuous clearance | Next T17
- T17 | PASS Actual crate occlusion, view cone and blind hunter | Next T18
- T18 | PASS 24 vs 26 m and every hearing radius plus occluded half-distance | Next T19
- T19 | PASS Silent corner, search timeout and memory clear | Next T20
- T20 | PASS Hiding occupancy, movement and exit, actor-specific checks | Next T21
- T21 | PASS Mid-attack music cancels strike with no stale damage | Next T22
- T22 | PASS Basement generated with closed locks and all interaction anchors | Next T23
- T23 | PASS Drawing clues and correct box produce note and kitchen key | Next T24
- T24 | PASS Locked fridge, drawer and maintenance key | Next T25
- T25 | PASS Four dials, service key, fuse install and power restoration | Next T26
- T26 | PASS 5 m marked boundary, immediate pursuit and bait priority | Next T27
- T27 | PASS Full 12-second window from arrival, invalid throws can be refetched | Next T28
- T28 | PASS Playable prison, scripted interaction route to lift after long search in tests/play.gd | Next T29
- T29 | PASS Real workbench recipe, failure rollback and refill | Next T30
- T30 | PASS Oven lure and open/closed core, body and permanent defeat | Next T31
- T31 | PASS Bad wiring noise, vial gate and power carryover | Next T32
- T32 | PASS Toy storage to vat, blind patrol and silence during contact | Next T33
- T33 | PASS Reversible patch and rear-only elevator key | Next T34
- T34 | PASS Remote pairing, music, cooldown and interrupted chase and inspection | Next T35
- T35 | PASS Random four digits, joint lighter reward and passcode retry | Next T36
- T36 | PASS Cold drains 99 in 30 seconds, life loss and spawn recovery | Next T37
- T37 | PASS Locked aim 0.4 seconds before release, drain penalty expiration | Next T38
- T38 | PASS Three initial and four lightable candles with instant recovery | Next T39
- T39 | PASS Torch override during windup, ice after 8 seconds, one final pickup | Next T40
- T40 | PASS Assembly needs six fragments plus spell, locked after reveal | Next T41
- T41 | PASS All three air attacks, no repeats, invulnerable crash and both phase retries | Next T42
- T42 | PASS Three grounded hits and single defeat. Door and credits covered by full regression | Next T43
- T43 | PASS six floor scenes, lights, occluded tags, parcel symbols and candle states. Human visual review pending | Next T44
- T44 | PASS enemy poses and player tools, lift panels, cabinet hinges and optional recoil. Check animation timing on display | Next T45
- T45 | PASS 53 local streams, carol duration, mix controls and panning. Headphone localization needs a listener | Next T46
- T46 | PASS simulated controller and keyboard, panels, puzzle entry, captions, compass, shape clues. Human muted and grayscale playthroughs pending | Next T47
- T47 | PASS muted continuous bot route through credits. Corrected shot interception across 61 ranges and two Workshop patrol targets. Human sheet in docs/PLAYTEST.md | Next T48
- T48 | PASS all 13 automated scenarios and 108000 simulation ticks. See docs/QA.md for coverage and pending human checks | Next T49
- T49 | PASS arm64 Mac ZIP and Windows x64 ZIP, signature and format checks, full headless Mac and Windows pack routes, v1.0.0 source. Native Windows and display tests pending | Next hardware and human validation

## Handoff

The tagged source, local Mac app and two ZIP builds are the release candidates. See [QA](docs/QA.md) for the 13 scenarios, profile boundaries and package checks. Remaining human validation is tracked in [PLAYTEST](docs/PLAYTEST.md). In particular, a real Windows launch, desktop graphics, native audio and physical controllers are unverified. The 60 FPS figure is a target.
