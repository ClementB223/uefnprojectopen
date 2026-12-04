# number_format

`ShortNumber(Value)` turns `1250` into `"1.2K"`, `3400000` into `"3.4M"`, for tycoon / simulator HUDs.

```verse
Coins<localizes>(Value:string):message = "{Value}"
Text.SetText(Coins(ShortNumber(1250)))   # 1.2K
```

No device: copy `number_format.verse` into your project.
