# player_maps

Generic helpers for per-player maps: `WithoutPlayer`, `GetOr`, `AddTo`, `SortedByValue` (leaderboards).

```verse
set ScoreByPlayer = AddTo(ScoreByPlayer, P, 10)
Top := SortedByValue(ScoreByPlayer)
set ScoreByPlayer = WithoutPlayer(ScoreByPlayer, LeavingPlayer)
```

No device: copy `player_maps.verse` into your project.
