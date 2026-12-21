# Snapshot boundaries
|Event|Kept|Reset|
|---|---|---|
|New or third loss|Preferences|Run and backup deleted, fresh empty Basement on restart|
|Other loss|Items, permanent encounters, traps, solves, candles, current boss phase|Entrance, invulnerability 2 s, no pending attacks, no bait or music, current phase at full starting HP|
|Lift|Quest ledger, notes, life-independent flags|Three lives and new patrol, no active distraction|
|Quit or continue|Latest valid committed run, earned rewards and spent lives|Resume like a checkpoint, replenishable goods remain available at sources|
|Victory|Settings and credits|Run cleared when crossing the tree|
The snapshot includes active puzzle rewards together. Timed distractions are never serialized. The backup carries the same life count after the commit completes.
