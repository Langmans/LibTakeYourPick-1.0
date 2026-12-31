-- LibTakeYourPick-1.0: dropdowns for AceGUI-3.0 to pick a sound, a font or a bar texture of LibSharedMedia-3.0
-- from, that stay quick with hundreds of them: there are only as many rows as you see, used again as you scroll.
--
-- The box is AceGUI's own Dropdown, so whatever gives that its look (ElvUI) gives it to these. The list is one
-- frame for all dropdowns, as only one is open at a time.

local MAJOR, MINOR = "LibTakeYourPick-1.0", 5
---@type LibTakeYourPick
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then return end

local AceGUI = LibStub("AceGUI-3.0") --[[@as LibTakeYourPickAceGUI]]
local media = LibStub("LibSharedMedia-3.0") --[[@as LibSharedMedia-3.0]]

lib.widgets = { sound = "TakeYourPick-Sound", font = "TakeYourPick-Font", statusbar = "TakeYourPick-Statusbar" }
lib.maxRows = lib.maxRows or 30 -- in sight at once, on a screen that has the room

local ROW_HEIGHT, EDGE, BAR_WIDTH = 18, 6, 10
local WHEEL = 3 -- rows for a notch
local MIN_WIDTH, MIN_WIDTH_BARS = 180, 380
local BAR = 130 -- how much of a row a texture has, beside its name
local SCREEN = 0.5 -- how much of its height a list may take
local SILENCE = "None" -- LibSharedMedia's own sound that is none
local BACKDROP = {
    bgFile = "Interface\\ChatFrame\\ChatFrameBackground",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 2, right = 2, top = 2, bottom = 2 },
}

---The file of a sound, font or texture, nil when there is none.
---@param widget LibTakeYourPickWidget
---@param key string?
---@return (string|number)?
local function File(widget, key)
    if not key or widget.kind == "sound" and key == SILENCE then return end
    local listed = widget.filesByName and widget.list[key]
    if listed and listed ~= key then return listed end
    return media:Fetch(widget.kind, key, true) --[[@as (string|number)?]]
end

---What the player reads for a key.
---@param widget LibTakeYourPickWidget
---@param key string
---@return string
local function Title(widget, key)
    return widget.filesByName and key or widget.list[key]
end

---@param speaker LibTakeYourPickSpeaker
local function Play(speaker)
    PlaySoundFile(speaker.file --[[@as string|number]], "Master")
end

---@param parent Frame
---@return LibTakeYourPickSpeaker
local function NewSpeaker(parent)
    local speaker = CreateFrame("Button", nil, parent) --[[@as LibTakeYourPickSpeaker]]
    speaker:SetSize(16, 16)
    speaker:SetNormalTexture("Interface\\Common\\VoiceChat-Speaker")
    speaker:SetHighlightTexture("Interface\\Common\\VoiceChat-On")
    speaker:SetScript("OnClick", Play)
    return speaker
end

---Gives a text the ordinary font. By SetFont, as a font object does not take back what an earlier SetFont set.
---@param text FontString
---@return number size
---@return string flags
local function SetPlainFont(text)
    local file, size, flags = GameFontHighlightSmall:GetFont()
    text:SetFont(file, size, flags)
    return size, flags
end

---Shows a sound, font or texture on what a row and a box both have for it.
---@param on LibTakeYourPickShown
---@param widget LibTakeYourPickWidget
---@param key string?
---@return boolean isBar whether that is a texture
local function Show(on, widget, key)
    local file, text, kind = File(widget, key), on.text, widget.kind
    if kind == "font" then
        -- First, as a font whose file is gone leaves the one that is there.
        local size, flags = SetPlainFont(text)
        if file then
            text:SetFont(file --[[@as string]], size, flags)
        end
    end
    if on.speaker then
        on.speaker.file = file
        on.speaker:SetShown(kind == "sound" and file ~= nil)
    end
    if on.bar then
        local isBar = kind == "statusbar" and file ~= nil
        if isBar then on.bar:SetTexture(file) end
        on.bar:SetShown(isBar)
        return isBar
    end
    return false
end

-- Made when first opened.
---@type LibTakeYourPickPopup?
local popup
-- Of the open dropdown, in order.
---@type string[]
local keys = {}

---Puts the keys that are in sight on the rows.
---@param list LibTakeYourPickPopup
local function Paint(list)
    local owner = list.owner
    if not owner then return end
    for index, row in ipairs(list.rows) do
        local key = index <= list.inSight and keys[list.offset + index] or nil
        if key then
            SetPlainFont(row.text) -- the last list may have been of fonts
            local isBar = Show(row, owner, key)
            row.text:SetPoint("RIGHT", isBar and -BAR - 8 or -20, 0)
            row.text:SetText(Title(owner, key))
            row.check:SetShown(key == owner.value)
        end
        row.key = key
        row:SetShown(key ~= nil)
    end
end

local function Close()
    local owner = popup and popup.owner
    if not popup or not owner then return end
    popup.owner, owner.open = nil, nil
    popup.frame:Hide()
    owner:Fire("OnClosed")
end

---@param row LibTakeYourPickRow
local function Pick(row)
    local owner, key = row.list.owner, row.key
    if not owner then return end
    Close()
    owner:SetValue(key)
    -- Last: the options may be drawn anew for it, and this dropdown used for another.
    owner:Fire("OnValueChanged", key)
end

---@param list LibTakeYourPickPopup
---@param index number
---@return LibTakeYourPickRow
local function NewRow(list, index)
    local row = CreateFrame("Button", nil, list.frame) --[[@as LibTakeYourPickRow]]
    row.list = list
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint("TOPLEFT", EDGE, -EDGE - (index - 1) * ROW_HEIGHT)
    row:SetPoint("RIGHT", -EDGE - BAR_WIDTH, 0)
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row:SetScript("OnClick", Pick)
    row.check = row:CreateTexture(nil, "OVERLAY")
    row.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
    row.check:SetSize(16, 16)
    row.check:SetPoint("LEFT")
    row.speaker = NewSpeaker(row)
    row.speaker:SetPoint("RIGHT", -2, 0)
    row.bar = row:CreateTexture(nil, "BORDER")
    row.bar:SetPoint("TOPRIGHT", -2, -1)
    row.bar:SetPoint("BOTTOMRIGHT", -2, 1)
    row.bar:SetWidth(BAR)
    row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.text:SetPoint("LEFT", 20, 0)
    row.text:SetJustifyH("LEFT")
    row.text:SetWordWrap(false)
    return row
end

---@return LibTakeYourPickPopup
local function NewPopup()
    local frame = CreateFrame("Frame", nil, UIParent, BackdropTemplateMixin and "BackdropTemplate")
    frame:SetFrameStrata("TOOLTIP")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    if frame.SetTemplate then -- ElvUI gives every frame its look
        frame:SetTemplate("Default")
    else
        frame:SetBackdrop(BACKDROP)
        frame:SetBackdropColor(0.05, 0.05, 0.05, 1)
        frame:SetBackdropBorderColor(0.5, 0.5, 0.5)
    end
    local slider = CreateFrame("Slider", nil, frame)
    slider:SetOrientation("VERTICAL")
    slider:SetWidth(BAR_WIDTH)
    slider:SetPoint("TOPRIGHT", -EDGE + 2, -EDGE)
    slider:SetPoint("BOTTOMRIGHT", -EDGE + 2, EDGE)
    slider:SetValueStep(1)
    slider:SetObeyStepOnDrag(true)
    local thumb = slider:CreateTexture(nil, "ARTWORK")
    thumb:SetColorTexture(0.6, 0.6, 0.6, 0.8)
    thumb:SetSize(BAR_WIDTH - 4, 28)
    slider:SetThumbTexture(thumb)
    ---@type LibTakeYourPickPopup
    local list = { frame = frame, slider = slider, rows = {}, inSight = 0, offset = 0 }
    ---@param _ Slider
    ---@param value number
    slider:SetScript("OnValueChanged", function(_, value)
        local offset = math.floor(value + 0.5)
        if offset == list.offset then return end
        list.offset = offset
        Paint(list)
    end)
    frame:EnableMouseWheel(true)
    ---@param _ Frame
    ---@param notches number up is positive
    frame:SetScript("OnMouseWheel", function(_, notches)
        slider:SetValue(list.offset - notches * WHEEL)
    end)
    return list
end

---@param owner LibTakeYourPickWidget
local function FillKeys(owner)
    wipe(keys)
    if owner.order then
        for index, key in ipairs(owner.order) do
            keys[index] = key
        end
        return
    end
    for key in pairs(owner.list) do
        keys[#keys + 1] = key
    end
    ---@param one string
    ---@param other string
    ---@return boolean
    table.sort(keys, function(one, other)
        return Title(owner, one):lower() < Title(owner, other):lower()
    end)
end

---Sets how many rows there are, by the height of the screen in the size of the interface, and makes those missing.
---@param list LibTakeYourPickPopup
local function FitRows(list)
    local fit = math.floor((UIParent:GetHeight() * SCREEN - 2 * EDGE) / ROW_HEIGHT)
    list.inSight = math.max(1, math.min(lib.maxRows, fit, #keys))
    for index = #list.rows + 1, list.inSight do
        list.rows[index] = NewRow(list, index)
    end
end

---@param owner LibTakeYourPickWidget
local function Open(owner)
    AceGUI:SetFocus(owner --[[@as AceGUIWidget]]) -- closes the one that was open
    popup = popup or NewPopup()
    lib.popup, popup.owner, owner.open = popup, owner, true
    FillKeys(owner)
    FitRows(popup)
    local at = 0
    for index, key in ipairs(keys) do
        if key == owner.value then at = index end
    end
    -- What is chosen in the middle, as far as there are rows for it.
    local last = math.max(0, #keys - popup.inSight)
    popup.offset = math.min(last, math.max(0, at - math.floor(popup.inSight / 2)))
    popup.slider:SetMinMaxValues(0, last)
    popup.slider:SetValue(popup.offset)
    popup.slider:SetShown(last > 0)
    local frame = popup.frame
    frame:ClearAllPoints()
    frame:SetPoint("TOPLEFT", owner.frame, "BOTTOMLEFT", 0, -2)
    local width = owner.kind == "statusbar" and MIN_WIDTH_BARS or MIN_WIDTH
    frame:SetSize(math.max(width, owner.frame:GetWidth()), popup.inSight * ROW_HEIGHT + 2 * EDGE)
    Paint(popup)
    frame:Show()
    owner:Fire("OnOpened")
end

---@param button LibTakeYourPickButton
local function Toggle(button)
    if button.obj.open then
        AceGUI:ClearFocus()
    else
        Open(button.obj)
    end
end

---What these dropdowns do otherwise than AceGUI's own.
---@class LibTakeYourPickWidget
local Widget = {}

---AceGUI hands it out.
function Widget:OnAcquire()
    self:SetHeight(44)
    self:SetWidth(200)
    self:SetLabel()
    self:SetList()
    self:SetValue()
end

---AceGUI takes it back.
function Widget:OnRelease()
    if self.open then Close() end
    self:SetValue()
    self:SetDisabled(false)
    self:SetList()
    self.frame:ClearAllPoints()
    self.frame:Hide()
end

---@param list table<string, string>? the title of each
---@param order string[]? by title without
function Widget:SetList(list, order)
    self.list = list or self.filesByName and media:HashTable(self.kind) or {}
    self.order = order
end

---@param key string
---@param title string
function Widget:AddItem(key, title)
    self.list[key] = title
end

---Not for these: one is picked at a time, and any.
function Widget:SetMultiselect() end
Widget.SetItemValue, Widget.SetItemDisabled = Widget.SetMultiselect, Widget.SetMultiselect

---@param key string?
function Widget:SetValue(key)
    self.value = key
    self:SetText(key and Title(self, key) or "")
    Show(self, self, key)
end

---Makes the constructor of a kind of dropdown.
---@param kind LibTakeYourPickKind
---@param name string the widget's, for AceGUI
---@param filesByName boolean? its list has files by name, and not titles by key
---@return fun(): LibTakeYourPickWidget
local function Constructor(kind, name, filesByName)
    return function()
        local widget = AceGUI.WidgetRegistry.Dropdown() --[[@as LibTakeYourPickWidget]]
        widget.type, widget.kind, widget.filesByName = name, kind, filesByName
        -- What AceGUI's own code closes when the box hides or loses the focus.
        widget.pullout = { Close = Close }
        for key, method in pairs(Widget) do
            widget[key] = method
        end
        widget.button:SetScript("OnClick", Toggle)
        widget.button_cover:SetScript("OnClick", Toggle)
        if kind == "sound" then
            local speaker, SetDisabled = NewSpeaker(widget.button_cover), widget.SetDisabled
            widget.speaker = speaker
            speaker:SetPoint("LEFT", 5, 0)
            widget.text:SetPoint("LEFT", speaker, "RIGHT", 3, 0)
            ---@param self LibTakeYourPickWidget
            ---@param disabled boolean
            widget.SetDisabled = function(self, disabled)
                SetDisabled(self, disabled)
                speaker:SetEnabled(not disabled)
            end
        elseif kind == "statusbar" then
            widget.bar = widget.text:GetParent():CreateTexture(nil, "ARTWORK", nil, 1)
            widget.bar:SetPoint("TOPLEFT", widget.text, "TOPLEFT", -2, 3)
            widget.bar:SetPoint("BOTTOMRIGHT", widget.text, "BOTTOMRIGHT", 2, -3)
            widget.bar:SetVertexColor(0.6, 0.6, 0.6) -- the name over it is white
        end
        return widget
    end
end

for kind, name in pairs(lib.widgets) do
    AceGUI:RegisterWidgetType(name, Constructor(kind, name), MINOR)
end

-- Those of AceGUI-3.0-SharedMediaWidgets, and more than their version will ever be.
local SHARED = { sound = "LSM30_Sound", font = "LSM30_Font", statusbar = "LSM30_Statusbar" }
local ABOVE_SHARED = 1000

---Has these stand in for the dropdowns of AceGUI-3.0-SharedMediaWidgets, in every addon that uses those. For the
---player to choose, so an addon that embeds the library leaves it.
function lib:Everywhere()
    for kind, name in pairs(SHARED) do
        AceGUI:RegisterWidgetType(name, Constructor(kind, name, true), ABOVE_SHARED + MINOR)
    end
end
