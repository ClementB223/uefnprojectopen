# cinematic_freeze_device

Plays a Cinematic Sequence for a player while their character is frozen (stasis) and hidden, then releases them when
the sequence stops. Works for several players at once.

## Setup

1. Copy `cinematic_freeze_device.verse` into your Verse folder and build.
2. Place a **Cinematic Sequence** device with your sequence.
3. Place `cinematic_freeze_device`, assign the sequence, and optionally a **Trigger** (`StartTrigger`).
   From Verse: `PlayFor(Agent)`.

| Property | Default | Description |
|---|---|---|
| `Sequence` | none | The Cinematic Sequence device |
| `StartTrigger` | none | Starts the cinematic for the instigator |
| `HideCharacter` | true | Hide the character during the cinematic |
