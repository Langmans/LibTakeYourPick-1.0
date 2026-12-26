# LibTakeYourPick-1.0

[![CI](https://github.com/Langmans/LibTakeYourPick-1.0/actions/workflows/ci.yml/badge.svg)](https://github.com/Langmans/LibTakeYourPick-1.0/actions/workflows/ci.yml)
![Coverage](https://img.shields.io/badge/coverage-100%25-brightgreen)
![WoW: Forever](https://img.shields.io/badge/WoW-Forever%20%2816001%29-c79c6e)
![WoW: Classic Era](https://img.shields.io/badge/WoW-Classic%20Era%20%2811509%29-c79c6e)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow)](https://github.com/Langmans/LibTakeYourPick-1.0/blob/main/LICENSE)

Dropdowns for [AceGUI-3.0](https://www.wowace.com/projects/ace3) to pick a **sound, a font or a bar texture** of
[LibSharedMedia-3.0](https://www.curseforge.com/wow/addons/libsharedmedia-3-0) from, that stay **quick with hundreds
of them**.

| Kind | Each row, and the box itself |
|---|---|
| Sound | has a speaker to hear it, without picking it |
| Font | is written in that font |
| Bar texture | has that texture behind its name |

> [!NOTE]
> **Inspiration:** opening ElvUI's list of sounds with a lot of sound addons on, and waiting.

## In ElvUI and other addons too

Many addons, ElvUI among them, have their lists from AceGUI-3.0-SharedMediaWidgets. **Install this library as an addon**
and those of sounds, fonts and bar textures are quick as well, in every addon, with nothing to set. Take it out and they
have their own back.

An addon that only embeds the library changes nothing about others.

## Why it is quick

There are only as many rows as you see, however long the list is, and scrolling uses them again. Nothing is made before you open one, and
all dropdowns share one list. The frames and textures made for a dropdown with so many sounds, counted on a test client:

| Sounds | AceGUI's own, when the page opens | AceGUI-3.0-SharedMediaWidgets, on first opening | This, on first opening |
|---:|---:|---:|---:|
| 100 | 513 | 605 | 103 |
| 500 | 2513 | 3005 | 103 |
| 2000 | 10013 | 12005 | 103 |

Of fonts it loads only those on the rows you see.

## Using it

In AceConfig options:

```lua
font = {
    type = "select",
    name = "Font",
    dialogControl = "TakeYourPick-Font", -- or -Sound, or -Statusbar
    values = function()
        return names -- by LibSharedMedia's name: { ["Friz Quadrata TT"] = "Friz Quadrata TT", ... }
    end,
    get = ...,
    set = ...,
},
```

Or by hand: `AceGUI:Create("TakeYourPick-Font")`, with `SetList(titles, order)`, `SetValue(key)` and the callback
`OnValueChanged`, as AceGUI's Dropdown.

- **Entries of your own**, such as "As the others", can be in the list: a key LibSharedMedia does not know is only a
  title.
- **The order** is by title, or the one you give as `sorting`.
- **The look** is that of AceGUI's own dropdown, so ElvUI gives it its own.
- **How many rows:** as many as go in half the height of the screen, up to 30. A higher screen, or a smaller interface,
  shows more after `LibStub("LibTakeYourPick-1.0").maxRows = 50`, which is for all addons.
- One is picked at a time: there is no `multiselect`.

## Embedding

In `.pkgmeta`:

```yaml
externals:
  Libs/LibTakeYourPick-1.0:
    url: https://github.com/Langmans/LibTakeYourPick-1.0.git
    tag: 3
```

and include `Libs\LibTakeYourPick-1.0\lib.xml` after LibStub, AceGUI-3.0 and LibSharedMedia-3.0. The
`.toc` also lets it load on its own, from the AddOns folder.

## Versions

The major version is in the name: a change that breaks the API becomes
`LibTakeYourPick-2.0`. Within it, `MINOR` (in `LibTakeYourPick-1.0.lua`) goes up by one
with every new feature, and a release's tag is the MINOR it ships; CI fails on
another.

## Development

busted and luacov on Lua 5.1, StyLua, WoW Lua LS, all through
`lua tests/check.lua` (`tests\setup-lua.ps1` builds the tools on Windows). Line
and type coverage are held at 100%.

## License

MIT, see [LICENSE](https://github.com/Langmans/LibTakeYourPick-1.0/blob/main/LICENSE).
