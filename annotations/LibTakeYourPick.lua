---@meta
-- Editor-only types for the library. Not listed in the .toc, not in releases.

---@alias LibTakeYourPickKind "sound"|"font"|"statusbar"

---@class LibTakeYourPick
---@field widgets table<LibTakeYourPickKind, string> the names for AceGUI:Create, and for `dialogControl` in options
---@field maxRows number for all dropdowns; the screen may have room for fewer
---@field popup? LibTakeYourPickPopup
---@field Everywhere fun(self: LibTakeYourPick)

---@class LibTakeYourPickAceGUI: AceGUI-3.0
---@field WidgetRegistry table<string, fun(): table> the constructors

---@class LibTakeYourPickSpeaker: Button
---@field file? string|number

---What a row and a box both have.
---@class LibTakeYourPickShown
---@field text FontString
---@field speaker? LibTakeYourPickSpeaker
---@field bar? Texture

---@class LibTakeYourPickRow: Button, LibTakeYourPickShown
---@field list LibTakeYourPickPopup
---@field key? string
---@field check Texture

---@class LibTakeYourPickPopup
---@field frame Frame
---@field slider Slider
---@field rows LibTakeYourPickRow[]
---@field inSight number how many rows this list has
---@field offset number how many keys are above the first row
---@field owner? LibTakeYourPickWidget the dropdown that is open

---@class LibTakeYourPickButton: Button
---@field obj LibTakeYourPickWidget

---An AceGUI Dropdown with a list of its own.
---@class LibTakeYourPickWidget: LibTakeYourPickShown
---@field type string
---@field kind LibTakeYourPickKind
---@field filesByName? boolean its list has files by name, and not titles by key
---@field frame Frame
---@field button Button
---@field button_cover Button
---@field pullout { Close: fun() }
---@field list table<string, string> titles, or files, by key
---@field order? string[]
---@field value? string
---@field open? boolean
---@field SetText fun(self: LibTakeYourPickWidget, text: string)
---@field SetLabel fun(self: LibTakeYourPickWidget, text: string?)
---@field SetDisabled fun(self: LibTakeYourPickWidget, disabled: boolean)
---@field SetWidth fun(self: LibTakeYourPickWidget, width: number)
---@field SetHeight fun(self: LibTakeYourPickWidget, height: number)
---@field Fire fun(self: LibTakeYourPickWidget, event: string, ...: any)
