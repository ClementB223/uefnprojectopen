# Performance lessons from live islands

Server hitches and client frame drops are what players notice first ("laggy map" reviews). What fixed them for me:

## Verse (server)

- **Duplicated subscriptions** were my worst bug: subscribing to `EliminatedEvent` again on every respawn made one kill
  run the handlers dozens of times and froze the server. Subscribe once per agent (guard map).
- **Spread the work of an event** over a few frames (`spawn` + short `Sleep`) instead of everything in the frame of an
  elimination.
- **Cache leaderboards**: recompute a sorted leaderboard only when a score changes, and only send UI updates to the
  players whose display actually changed. Updating every widget of every player each second spams the network.
- **Batch saves**: write persistent data at meaningful moments, not on every point.
- **Stop per-player loops** when the player leaves.

## World (client)

- **Animate only what is seen**: creatures or props in a player's base animate only when the owner (or someone) is
  close (e.g. under 35 m). Far away = static.
- **Labels above objects**: show them only under a distance (15 m); hundreds of floating texts cost a lot.
- **Ambient effects** (particles) only in zones where players are.
- **Imported meshes**: keep triangle budgets per object (a few thousand for a creature), one shared texture atlas /
  palette for many meshes instead of one texture each.
- **Niagara**: few emitters per system (I stay at 5 max).

## Z-fighting and flicker

- Two copies of the same mesh at the same place flicker: check scripts that place things for duplicate passes.
- Modular walls: overlap blocks slightly (a few cm) **without** coplanar faces; a gap of a few cm between overlapping
  faces still flickers from far away.

## Measure

- `Print` timings with `GetSimulationElapsedTime()` around suspicious code.
- Test with the maximum player count you allow: many bugs only appear with 10+ players.
