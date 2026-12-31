-- The dropdowns of LibTakeYourPick, on AceGUI's own and LibSharedMedia.

---An option as AceConfigDialog makes its control.
local function control(client, kind, option)
    local widget = client.gui:Create(client.lib.widgets[kind])
    widget:SetLabel("Pick")
    widget:SetList(option.values, option.sorting)
    widget:SetValue(option.value)
    widget:SetCallback("OnValueChanged", function(_, _, key)
        widget.picked = key
    end)
    return widget
end

local function many(count)
    local values = {}
    for index = 1, count do
        values[("s%04d"):format(index)] = ("Sound %04d"):format(index)
    end
    return values
end

local function shown(popup)
    local titles = {}
    for _, row in ipairs(popup.rows) do
        if row.shown then titles[#titles + 1] = row.text.text end
    end
    return titles
end

local client ---@type table
local ROWS = 20 -- what goes in half of 768, the height of a screen at scale 1

after_each(function()
    assert.are.same({}, client.errors)
end)

describe("a dropdown", function()
    it("shows the title of what is chosen, in the look of Ace's own", function()
        client = NewClient()
        local widget = control(client, "sound", { values = { a = "Alpha", b = "Beta" }, value = "b" })
        assert.are.equal("Beta", widget.text.text)
        assert.are.equal("b", widget:GetValue())
        assert.is_truthy(widget.dropdown.name:find("^AceGUI30DropDown"))
        widget:SetValue(nil)
        assert.are.equal("", widget.text.text)
        widget:SetList(nil)
    end)

    it("makes nothing for its list before it opens, and then only the rows you see", function()
        client = NewClient()
        local before = #client.made
        control(client, "sound", { values = {} })
        local one = #client.made - before
        before = #client.made
        local widget = control(client, "sound", { values = many(2000), value = "s1000" })
        assert.are.equal(one, #client.made - before, "as much for 2000 as for none")
        widget.button:Click()
        local popup = client.lib.popup
        assert.is_true(popup.frame.shown)
        assert.are.equal(ROWS, #popup.rows)
        before = #client.made
        popup.slider:SetValue(1500)
        popup.frame.scripts.OnMouseWheel(popup.frame, -1)
        widget.button:Click()
        assert.is_false(popup.frame.shown)
        widget.button_cover:Click()
        assert.is_true(popup.frame.shown)
        assert.are.equal(before, #client.made, "used again")
    end)

    it("opens at what is chosen, by title, and scrolls", function()
        client = NewClient()
        local widget = control(client, "sound", { values = many(100), value = "s0050" })
        widget.button:Click()
        local popup = client.lib.popup
        local titles, marked = shown(popup), nil
        for _, row in ipairs(popup.rows) do
            if row.check.shown then
                assert.is_nil(marked)
                marked = row.text.text
            end
        end
        assert.are.equal("Sound 0050", marked)
        local first = tonumber(titles[1]:match("%d+"))
        popup.frame.scripts.OnMouseWheel(popup.frame, 1)
        assert.are.equal(("Sound %04d"):format(first - 3), shown(popup)[1])
        popup.slider:SetValue(1000)
        titles = shown(popup)
        assert.are.equal("Sound 0100", titles[#titles])
        assert.are.equal(ROWS, #titles)
    end)

    it("has as many rows as go in half the screen, up to a most you can set", function()
        client = NewClient()
        UIParent.h = 400
        local widget = control(client, "sound", { values = many(200), value = "s0200" })
        local function rows()
            widget.button:Click()
            local titles = shown(client.lib.popup)
            assert.are.equal("Sound 0200", titles[#titles])
            assert.are.equal(#titles * 18 + 12, client.lib.popup.frame.h)
            widget.button:Click()
            return #titles
        end
        assert.are.equal(10, rows())
        UIParent.h = 4320
        assert.are.equal(30, rows())
        client.lib.maxRows = 50
        assert.are.equal(50, rows())
        UIParent.h = 400
        assert.are.equal(10, rows(), "the rows there are too many of are hidden")
    end)

    it("sorts by title whatever the case, or takes the order it gets", function()
        client = NewClient()
        local values = { x = "beta", y = "Alpha", z = "Gamma" }
        control(client, "sound", { values = values }).button:Click()
        local popup = client.lib.popup
        assert.are.same({ "Alpha", "beta", "Gamma" }, shown(popup))
        assert.is_false(popup.slider.shown)
        control(client, "sound", { values = values, sorting = { "z", "x", "y" } }).button:Click()
        assert.are.same({ "Gamma", "beta", "Alpha" }, shown(popup))
    end)

    it("says what you pick and closes", function()
        client = NewClient()
        local widget = control(client, "sound", { values = { a = "Alpha", b = "Beta" }, value = "a" })
        widget.button:Click()
        client.lib.popup.rows[2]:Click()
        assert.are.equal("b", widget.picked)
        assert.are.equal("b", widget:GetValue())
        assert.are.equal("Beta", widget.text.text)
        assert.is_false(client.lib.popup.frame.shown)
    end)

    it("closes when another opens, the focus goes, the page goes or it is released", function()
        client = NewClient()
        local option = { values = { a = "Alpha" } }
        local one, two = control(client, "sound", option), control(client, "font", option)
        local frame
        one.button:Click()
        frame = client.lib.popup.frame
        two.button:Click()
        assert.is_true(frame.shown)
        assert.are.equal(two, client.lib.popup.owner)
        one.frame:Hide()
        assert.is_true(frame.shown, "not its own")
        two.frame:Hide()
        assert.is_false(frame.shown)
        one.button:Click()
        client.gui:ClearFocus()
        assert.is_false(frame.shown)
        one.button:Click()
        client.gui:Release(one)
        assert.is_false(frame.shown)
        assert.are.equal(one, control(client, "sound", option), "from the pool")
        assert.are.equal("", one.text.text)
    end)

    it("can be off", function()
        client = NewClient()
        local widget = control(client, "sound", { values = { None = "None" }, value = "None" })
        widget:SetDisabled(true)
        widget.button:Click()
        assert.is_nil(client.lib.popup)
        assert.is_false(widget.speaker.enabled)
        widget:SetDisabled(false)
        widget.button:Click()
        assert.is_true(client.lib.popup.frame.shown)
    end)

    it("has ElvUI's look with ElvUI", function()
        client = NewClient(true)
        control(client, "sound", { values = {} }).button:Click()
        assert.are.equal("Default", client.lib.popup.frame.template)
    end)
end)

describe("a dropdown of sounds", function()
    it("plays each from its row, and the chosen one from the box, without choosing or closing", function()
        client = NewClient()
        client.media:Register("sound", "Bell", "Interface\\Bell.ogg")
        client.media:Register("sound", "Gong", 567)
        local widget = control(client, "sound", { values = { Bell = "Bell", Gong = "Gong" }, value = "Gong" })
        widget.speaker:Click()
        widget.button:Click()
        client.lib.popup.rows[1].speaker:Click()
        assert.are.same({ { 567, "Master" }, { "Interface\\Bell.ogg", "Master" } }, client.played)
        assert.is_nil(widget.picked)
        assert.is_true(client.lib.popup.frame.shown)
    end)

    it("has no speaker where there is nothing to hear", function()
        client = NewClient()
        client.media:Register("sound", "Bell", "Interface\\Bell.ogg")
        local widget =
            control(client, "sound", { values = { Bell = "Bell", gone = "Gone", None = "None" }, value = "gone" })
        assert.is_false(widget.speaker.shown)
        widget.button:Click()
        local rows = client.lib.popup.rows
        assert.is_true(rows[1].speaker.shown)
        assert.is_false(rows[2].speaker.shown)
        assert.is_false(rows[3].speaker.shown, "LibSharedMedia's own silence")
        widget:SetValue("Bell")
        assert.is_true(widget.speaker.shown)
    end)
end)

describe("a dropdown of fonts", function()
    it("writes each name in its font, and the chosen one too", function()
        client = NewClient()
        client.media:Register("font", "Serif", "Interface\\Serif.ttf", 255)
        client.media:Register("font", "Slab", "Interface\\Slab.ttf", 255)
        local option = { values = { Serif = "Serif", Slab = "Slab" }, value = "Slab" }
        local widget = control(client, "font", option)
        assert.are.equal("Interface\\Slab.ttf", widget.text.font)
        assert.is_nil(widget.speaker)
        widget.button:Click()
        local rows = client.lib.popup.rows
        assert.are.equal("Interface\\Serif.ttf", rows[1].text.font)
        assert.are.equal("Interface\\Slab.ttf", rows[2].text.font)
        assert.is_false(rows[1].speaker.shown)
        control(client, "sound", { values = { a = "Alpha" } }).button:Click()
        assert.are.equal("default.ttf", rows[1].text.font, "the rows are shared")
        client.gui:Release(widget)
        assert.are.equal("default.ttf", widget.text.font)
    end)
end)

describe("a dropdown of bar textures", function()
    it("shows each beside its name, and the chosen one behind it", function()
        client = NewClient()
        client.media:Register("statusbar", "Smooth", "Interface\\Smooth.tga")
        local widget = control(client, "statusbar", { values = { Smooth = "Smooth", gone = "Gone" }, value = "Smooth" })
        assert.are.equal("Interface\\Smooth.tga", widget.bar.texture)
        assert.is_true(widget.bar.shown)
        widget.button:Click()
        local rows = client.lib.popup.rows
        assert.is_false(rows[1].bar.shown)
        assert.are.equal("Interface\\Smooth.tga", rows[2].bar.texture)
        assert.is_true(rows[2].bar.shown)
        -- The name stops before the bar, which has its own colours; the list has the room for both.
        assert.are.equal(-138, rows[2].text.points.RIGHT[1])
        assert.are.equal(-20, rows[1].text.points.RIGHT[1])
        assert.are.equal(130, rows[2].bar.w)
        assert.is_nil(rawget(rows[2].bar, "vertexColor"))
        assert.are.equal(380, client.lib.popup.frame.w)
        widget:SetValue("gone")
        assert.is_false(widget.bar.shown)
    end)
end)

describe("on its own in the AddOns folder", function()
    local function ofShared(kind, list, value)
        assert(loadfile("Everywhere.lua"))()
        local widget = client.gui:Create(kind)
        widget:SetList(list)
        widget:SetValue(value)
        widget:SetCallback("OnValueChanged", function(_, _, key)
            widget.picked = key
        end)
        return widget
    end

    it("leaves the lists of other addons alone when it is embedded", function()
        client = NewClient()
        assert.is_nil(client.gui:GetWidgetVersion("LSM30_Sound"))
    end)

    it("takes over those of AceGUI-3.0-SharedMediaWidgets, which list files by name", function()
        client = NewClient()
        client.gui:RegisterWidgetType("LSM30_Sound", error, 13)
        local list = { Bell = "Interface\\Bell.ogg", Gong = 567, None = 1 }
        local widget = ofShared("LSM30_Sound", list, "Gong")
        client.gui:RegisterWidgetType("LSM30_Sound", error, 14)
        assert.are.equal("Gong", widget.text.text)
        widget:SetMultiselect(false)
        widget:SetItemDisabled("Gong", true)
        widget:SetItemValue("Gong", true)
        widget:AddItem("Horn", "Interface\\Horn.ogg")
        widget.speaker:Click()
        widget.button:Click()
        assert.are.same({ "Bell", "Gong", "Horn", "None" }, shown(client.lib.popup))
        client.lib.popup.rows[1].speaker:Click()
        assert.are.same({ { 567, "Master" }, { "Interface\\Bell.ogg", "Master" } }, client.played)
        assert.is_false(client.lib.popup.rows[4].speaker.shown)
        client.lib.popup.rows[1]:Click()
        assert.are.equal("Bell", widget.picked)
        client.gui:Release(widget)
        assert.are.equal(widget, client.gui:Create("LSM30_Sound"), "from its own pool")
    end)

    it("has all there is without a list, and the names alone will do", function()
        client = NewClient()
        client.media:Register("statusbar", "Smooth", "Interface\\Smooth.tga")
        local widget = ofShared("LSM30_Statusbar", nil, "Smooth")
        assert.are.equal("Interface\\Smooth.tga", widget.bar.texture)
        widget.button:Click()
        assert.is_truthy(#shown(client.lib.popup) > 1)
        client.media:Register("font", "Slab", "Interface\\Slab.ttf", 255)
        assert.are.equal("Interface\\Slab.ttf", ofShared("LSM30_Font", { Slab = "Slab" }, "Slab").text.font)
    end)
end)

it("gives way to a copy that is as new", function()
    client = NewClient()
    local widgets = client.lib.widgets
    assert(loadfile("LibTakeYourPick-1.0.lua"))()
    assert.are.equal(widgets, LibStub("LibTakeYourPick-1.0").widgets)
end)
