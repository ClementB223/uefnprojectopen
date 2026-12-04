# Building UI that survives automatic translation

Fortnite translates `<localizes>` messages automatically. French, German, Portuguese... are often **30 to 60 % longer**
than English. My first menus looked fine in English and broke everywhere else: text overflowing boxes, prices cut,
tabs on two lines.

## Rules

1. **No fixed widths behind text.** A background (pill, card, button) must size itself to its text
   (`SizeToContent`, overlay / stack box around the text). Never a fixed-size image with text on top.
2. **Short labels in small boxes stay untranslated.** Tabs, price tags, stat names in a grid: pass the English string
   through an interpolated message, which the translator leaves alone:

   ```verse
   Label<localizes>(S:string):message = "{S}"
   Tab.SetText(Label("SHOP"))
   ```

   Use the same trick for **proper names** (item names, the game's name) that must never be translated.
3. **Keep `<localizes>` for sentences in wide areas** (descriptions, banners, tutorials), where a longer text still fits.
4. **Prefer icons + numbers** over words in the HUD: a coin icon + `1.2K` reads in every language.
5. **Check the longest language** before adding text to a box.
6. **Text drawn into images is never translated.** Titles baked in textures are fine for logos, not for instructions.

## Readability

- Text in the HUD: icon + number with an outline, no background (see the `outlined_text` module).
- Windows: translucent background so the game stays visible behind; only title bars and buttons opaque.
- Every information text needs **a support** (outline, shadow, plate): plain white text disappears on snow or sky.

## Platforms

Most players are on **controllers**. Show controller buttons in hints (and detect the input method, see
[UI input](umg-menus-and-input.md)), make every menu usable without a mouse, and test touch on mobile.
