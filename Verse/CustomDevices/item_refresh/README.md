# item_refresh_device

Keeps an item "infinite" by swapping it for a fresh copy at a fixed interval (Item Remover + Item Granter).
Useful for items whose charges cannot be refilled from Verse.

## Setup

1. Copy `item_refresh_device.verse` into your Verse folder and build.
2. Place an **Item Remover** set to remove only the item, and an **Item Granter** that grants only that item.
3. Place `item_refresh_device` and assign both devices.

| Property | Default | Description |
|---|---|---|
| `ItemRemover` | none | Removes the old item |
| `ItemGranter` | none | Grants a fresh one |
| `RefreshInterval` | 30 | Seconds between refreshes |
| `RegrantDelay` | 0.05 | Delay between remove and grant |
