# Lua-Studio

With [Lua-Studio](https://github.com/Raffi1202/lua-studio) you arrange the FLIGHT page on your PC (values, layout, limits) and transfer it to the radio. Without a studio file DLG shows its own FLIGHT page. The ELECTRICS, LAUNCHES and F3K pages are not changed by the studio; the buttons at the bottom and the header bar always stay.

## One layout for all models

In Lua-Studio choose «For all models (default)» when transferring. The file is then called `Standard.dlg.lua` and applies to every model without its own file. Order: 1. choice in the menu «Studio layout», 2. the model's file (model name.dlg.lua, e.g. `Segler_A.dlg.lua`), 3. `Standard.dlg.lua`, 4. built-in page. The menu shows the entry «Default (all models)»; «automatic» shows «(default)» when `Standard.dlg.lua` applies. Changes in the menu on the radio apply to the current model only. If a model itself is named «Standard», the file counts as its model file.

## Colours in the light theme

Colours from a Lua-Studio file are made readable in the light theme: white and light grey become dark, other light colours become darker in the same hue. Places with their own background colour keep their colours; on a dark own background, title and secondary text are drawn as in the dark theme.
