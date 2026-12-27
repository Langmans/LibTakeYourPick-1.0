-- Loaded once by busted before the spec files (see .busted), from the repository root: as much of the client as
-- AceGUI's own dropdown, LibSharedMedia and the library need. The libraries are the real ones, from Libs/.

local made ---@type table[] every frame and region since the last NewClient

local Region = {}
Region.__index = function(_, key)
    if key == "SetTemplate" and not Region.SetTemplate then return nil end -- only with ElvUI
    -- What only draws does nothing here.
    return Region[key] or (type(key) == "string" and key:match("^[A-Z]") and function() end or nil)
end

local function NewRegion(kind, name, parent)
    local region = setmetatable({
        kind = kind,
        name = name,
        parent = parent,
        shown = true,
        enabled = true,
        scripts = {},
        points = {},
        w = 0,
        h = 0,
    }, Region)
    made[#made + 1] = region
    if name then _G[name] = region end
    return region
end

function Region:GetName()
    return self.name
end
function Region:GetParent()
    return self.parent
end
function Region:GetChildren() end
function Region:SetScript(script, handler)
    self.scripts[script] = handler
end
function Region:GetFrameLevel()
    return self.level or 1
end
function Region:SetFrameLevel(level)
    self.level = level
end
function Region:SetPoint(point, ...)
    self.points[point] = { ... }
end
function Region:ClearAllPoints()
    self.points = {}
end
function Region:SetWidth(width)
    self.w = width
end
function Region:GetWidth()
    return self.w
end
function Region:SetHeight(height)
    self.h = height
end
function Region:GetHeight()
    return self.h
end
function Region:SetSize(width, height)
    self.w, self.h = width, height
end
function Region:Show()
    self.shown = true
end
function Region:Hide()
    local was = self.shown
    self.shown = false
    if was and self.scripts.OnHide then self.scripts.OnHide(self) end
end
function Region:SetShown(on)
    if on then
        self:Show()
    else
        self:Hide()
    end
end
function Region:IsShown()
    return self.shown
end
function Region:Enable()
    self.enabled = true
end
function Region:Disable()
    self.enabled = false
end
function Region:SetEnabled(on)
    self.enabled = on
end
function Region:Click()
    if self.enabled then self.scripts.OnClick(self, "LeftButton") end
end
function Region:SetText(text)
    self.text = text
end
function Region:GetText()
    return self.text
end
-- A font set with SetFont wins from every font object after it.
function Region:SetFontObject(object)
    self.fontObject = object
end
function Region:SetFont(file, size, flags)
    self.font, self.size, self.flags = file, size, flags
    return true
end
function Region:GetFont()
    return self.font or "default.ttf", self.size or 10, self.flags or ""
end
function Region:SetTexture(file)
    self.texture = file
end
function Region:SetMinMaxValues(low, high)
    self.low, self.high = low, high
end
function Region:SetValue(value)
    value = math.max(self.low or 0, math.min(self.high or 0, value))
    if value == self.value then return end
    self.value = value
    if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, value) end
end
function Region:GetValue()
    return self.value or 0
end
function Region:CreateTexture()
    return NewRegion("Texture", nil, self)
end
function Region:CreateFontString()
    return NewRegion("FontString", nil, self)
end

-- The client's xpcall hands the arguments on; that of Lua 5.1 does not.
local luaXpcall = xpcall
function xpcall(run, handler, ...)
    local arguments, count = { ... }, select("#", ...)
    return luaXpcall(function()
        return run(unpack(arguments, 1, count))
    end, handler)
end

---A fresh client with the libraries in it. `elv`: with ElvUI, which gives every frame a SetTemplate.
---@param elv boolean?
---@return table client
function NewClient(elv)
    made = {}
    LibStub, UIParent = nil, nil
    Region.SetTemplate = elv and function(self, template)
        self.template = template
    end or false
    local client = { played = {}, errors = {}, made = made }
    function CreateFrame(kind, name, parent, template)
        local frame = NewRegion(kind, name, parent)
        if template == "UIDropDownMenuTemplate" then
            for _, part in ipairs({ "Left", "Middle", "Right", "Button", "Text" }) do
                NewRegion(part, name .. part, frame)
            end
        end
        return frame
    end
    function PlaySoundFile(file, channel)
        client.played[#client.played + 1] = { file, channel }
        return true
    end
    function geterrorhandler()
        return function(problem)
            client.errors[#client.errors + 1] = problem
        end
    end
    function GetLocale()
        return "enUS"
    end
    function wipe(list)
        for key in pairs(list) do
            list[key] = nil
        end
        return list
    end
    C_UIFileAsset = {
        IsKnownFile = function()
            return true
        end,
    }
    BackdropTemplateMixin = {}
    GameFontHighlightSmall = NewRegion("Font", "GameFontHighlightSmall")
    debugstack = debug.traceback
    strmatch, tinsert, tremove = string.match, table.insert, table.remove
    CLOSE = "Close"
    bit = {
        band = function()
            return 1
        end,
    }
    UIParent = CreateFrame("Frame", "UIParent")
    UIParent.h = 768
    for _, file in ipairs({
        "Libs/LibStub/LibStub.lua",
        "Libs/CallbackHandler-1.0/CallbackHandler-1.0.lua",
        "Libs/AceGUI-3.0/AceGUI-3.0.lua",
        "Libs/AceGUI-3.0/widgets/AceGUIWidget-DropDown-Items.lua",
        "Libs/AceGUI-3.0/widgets/AceGUIWidget-DropDown.lua",
        "Libs/LibSharedMedia-3.0/LibSharedMedia-3.0.lua",
        "LibTakeYourPick-1.0.lua",
    }) do
        assert(loadfile(file))()
    end
    client.gui, client.media = LibStub("AceGUI-3.0"), LibStub("LibSharedMedia-3.0")
    client.lib = LibStub("LibTakeYourPick-1.0")
    return client
end
