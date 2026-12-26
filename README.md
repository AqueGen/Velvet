# Velvet

The shared look of the settings windows in AqueGen's World of Warcraft addons: colour tokens and a few flat controls, shipped as an embedded LibStub library (`LibVelvet-1.0`).

All rights reserved - see LICENSE.

## Embedding

1. Copy the library into the addon: `pwsh tools/sync.ps1 -Target <addon root>` replaces `<addon root>/Libs/LibVelvet-1.0`.
2. List `Libs\LibVelvet-1.0\lib.xml` in the TOC before the addon's own UI files.
3. `local UI = LibStub("LibVelvet-1.0")`.

Several addons can embed it; LibStub keeps the newest copy, so an addon with an older copy runs on the newest code. Changes are additive only, and every release bumps `MINOR` in `Core.lua`.

## API

- `UI.T` - colour tokens `{ r, g, b[, a] }`: bg, panel, border, control, divider, segfill, selected, navSelected, selLabel, underline, title, gold, text, muted, hover, track, trackFill, thumb, well, wellOn, tick, scrollThumb. `UI.HEADER` = menu header colour. `UI.FLAT` = flat backdrop. `UI.GAP`, `UI.PAD` = row gap and group padding.
- `UI.Button(parent, text, width, primary)` - flat 22-high button; `button.label`. `UI.SetPrimary(button, on)`.
- `UI.PaintGroup(box, title)` - paints a group box and its title; returns the fading rule under the title.
- `UI.NavEntry(parent, text, width, height)` and `UI.PaintNav(entry, "selected" | "normal" | "muted")` - side menu entries.
- `UI.Segments(parent, options, width, height, onSelect)` - `options = { { text, value }, ... }`; `set:Select(value)` paints without calling `onSelect`; `set:SetOff(off)`; `set.buttons`.
- `UI.Slider(parent, width)` - `slider:Setup(min, max, step)`, `slider:SetValue(value, silent)` (clamps and snaps), `slider:GetValue()`, `slider:SetEnabled(on)`, `slider.onChange = function(value) end`.
- `UI.Checkbox(parent, size)` - a CheckButton with the native API; it repaints from `PostClick`, so callers keep `OnClick` and leave `PostClick` alone.
- `UI.Input(parent, width, height)` - a flat EditBox (well fill, control edge, gold edge while focused); Enter and Escape drop focus; `SetEnabled(false)` dims it.
- `UI.Dropdown(parent, options, width, height, onSelect)` - `options` is a list or a function that returns one: `{ { text, value }, { text, header = true }, ... }`, with `text` and `value` as named keys. `onSelect(value)` runs after a pick; returning `false` puts the old choice back. `drop:Select(value, text)` paints without calling `onSelect` (with `text` the options are not read), `drop:SetOptions(options)`, `drop:SetPlaceholder(text)`, `drop:SetEnabled(on)`, `drop.onPreview = function(value) end` adds a speaker button to every row. Values are compared with `==`, so use strings, numbers or tables that stay the same. The library owns `OnClick` and `OnHide`: use `HookScript`.
- `UI.CloseDropdown(within)` - closes the open list; with `within`, only when its dropdown sits inside that frame.
- `UI.ScrollFrame(parent)` - a ScrollFrame with `scroll.bar` in the 14 px to the right of it; the bar hides when everything fits. The library owns `OnMouseWheel`, `OnScrollRangeChanged` and `OnVerticalScroll`; `OnSizeChanged` is free. Call `scroll:UpdateScrollChildRect()` after changing the content height if you read `GetVerticalScrollRange()` in the same frame. Only for the addon's own content.
- `UI.ScrollBar(parent, onScroll)` - the bar alone: `bar:Setup(visible, total, offset)` paints without calling `onScroll(offset)`.
- `UI.PreviewLayout(contentW, columnMin, zoneMin, zoneMax, wanted)` - `{ mode = "side" | "band", columnW, zoneW }`: the preview zone sits beside the settings column when both fit, otherwise it becomes a band above the column. `wanted` (a width the player dragged) replaces the `zoneMax` cap, kept between `zoneMin` and what leaves the column its minimum.
- `UI.Splitter(parent, onMove, onDone)` - an 8-wide drag handle with a 1px line that lights on hover; `onMove(dx)` gets the cursor distance from the press, `onDone()` fires on release.
- `UI.FitScale(w, h, availW, availH)` - the scale that fits `w` x `h` into the space, never above 1.
- `UI.PreviewPane(parent)` - a pane with `.caption`, a clipped `.stage` over a fake game-world strip, and `.offLine`; `pane:SetCaption(text)`, `pane:SetOff(text)` (nil turns it back on), `pane:Fit(content, w, h)`.

## Tests

`busted` from `lua/` (Lua 5.1). On this machine: `MSYS_NO_PATHCONV=1 wsl bash -lc 'bash /mnt/g/Games/Velvet/tools/busted.sh'`.
