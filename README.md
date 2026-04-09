# PealzwareUI

Multi-file extraction of the Pealzware `modern.lua` clickgui with the reusable UI pieces split into `core`, `controls`, `components`, and `addons`.

## Loader

```lua
local repo = "https://raw.githubusercontent.com/1AreYouMental110/PealzwareUI/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()(repo)
```

## Included

- Extracted Pealzware category/module/overlay GUI flow
- Modular controls: toggle, slider, dropdown, textbox, text list, color slider, key picker, targets, two slider, divider, button
- Search bar and legit window
- Config manager and theme manager addons
- Watermark, text GUI, notifications, popouts, modal-style helper, lock overlay, tool panel helpers

## Example

See [Example.lua](Example.lua) for a minimal setup using categories, modules, overlays, list panels, themes, and autoload configs.
