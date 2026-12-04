# outlined_text

Text with a solid outline, no material or font asset needed: the text is drawn 8 times in the outline color around the
center, then once on top. Readable on any background.

```verse
Score := MakeOutlinedText(28.0, White, NavyBlue, 2.0)
Score.SetText(ScoreMessage(42))
# add Score.Widget to a canvas, stack box or overlay
```

No device: copy `outlined_text.verse` into your project. Method: [per-player UI](../../../docs/05-ui-and-hud/per-player-ui.md).
