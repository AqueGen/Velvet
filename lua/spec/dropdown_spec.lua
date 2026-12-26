-- Copyright (c) 2026 AqueGen. All rights reserved. See LICENSE.
local helper = require("spec.helper")

describe("UI.Dropdown", function()
  local UI, drop, picks
  local COLOURS = { { text = "Warm", header = true }, { text = "Red", value = "r" }, { text = "Gold", value = "g" },
    { text = "None" } }

  local function make(options, parent)
    local d = UI.Dropdown(parent or UIParent, options, 120, 22, function(value) picks[#picks + 1] = value or "nil" end)
    d.top, d.bottom = 600, 578
    return d
  end
  local function list()
    return helper.find(UIParent, function(c) return c.rows and c.owner end)
  end
  local function rows()
    local shown = {}
    for _, row in ipairs(list().rows) do
      if row:IsShown() then shown[#shown + 1] = row end
    end
    return shown
  end
  local function many(n)
    local options = {}
    for i = 1, n do options[i] = { text = "Item " .. i, value = i } end
    return options
  end

  before_each(function()
    helper.stub.reset()
    UI = helper.load()
    UI.CloseDropdown()
    picks = {}
    drop = make(COLOURS)
  end)

  it("shows the placeholder until something is chosen", function()
    drop:SetPlaceholder("Pick one")
    assert.equal("Pick one", drop.label:GetText())
    drop:Select("g")
    assert.equal("Gold", drop.label:GetText())
    drop:Select("gone")
    assert.equal("Pick one", drop.label:GetText())
    assert.same({}, picks)
  end)

  it("matches a nil value to its own entry, never to a header", function()
    drop:Select(nil)
    assert.equal("None", drop.label:GetText())
  end)

  it("does not read the options when the text is given, and corrects it on opening", function()
    local reads = 0
    local d = make(function() reads = reads + 1 return COLOURS end)
    d:Select("r", "Old name")
    assert.equal(0, reads)
    assert.equal("Old name", d.label:GetText())
    d:Click()
    assert.equal(1, reads)
    assert.equal("Red", d.label:GetText())
  end)

  it("opens under the control, marks the choice and picks a row", function()
    drop:Select("g")
    drop:Click()
    local open = list()
    assert.equal("BOTTOMLEFT", select(3, open:GetPoint()))
    local shown = rows()
    assert.equal(4, #shown)
    assert.is_false(shown[1]:IsEnabled())
    assert.is_false(shown[2].fill:IsShown())
    assert.is_true(shown[3].fill:IsShown())
    shown[2]:Click()
    assert.same({ "r" }, picks)
    assert.equal("Red", drop.label:GetText())
    assert.is_false(open:IsShown())
    assert.same({}, open.events)
  end)

  it("puts the old choice back when onSelect returns false", function()
    drop:Select("g")
    drop.onSelect = function() return false end
    drop:Click()
    rows()[2]:Click()
    assert.equal("Gold", drop.label:GetText())
    assert.equal("g", drop.value)
  end)

  it("keeps a choice made inside onSelect", function()
    drop.onSelect = function() drop:Select("g") return false end
    drop:Click()
    rows()[2]:Click()
    assert.equal("g", drop.value)
  end)

  it("puts the old choice back under its new name when onSelect also replaces the options", function()
    drop:Select("g")
    drop.onSelect = function()
      drop:SetOptions({ { text = "Rouge", value = "r" }, { text = "Or", value = "g" } })
      return false
    end
    drop:Click()
    rows()[2]:Click()
    assert.equal("g", drop.value)
    assert.equal("Or", drop.label:GetText())
  end)

  it("shows the full text of a cut row in a tooltip", function()
    drop:Click()
    local row = rows()[2]
    GameTooltip:Hide()
    row.scripts.OnEnter(row)
    assert.is_false(GameTooltip:IsShown())
    row.label.truncated = true
    row.scripts.OnEnter(row)
    assert.is_true(GameTooltip:IsShown())
    assert.equal("Red", GameTooltip:GetText())
    row.scripts.OnLeave(row)
    assert.is_false(GameTooltip:IsShown())
    drop:Select("g")
    drop.label.truncated = true
    drop.scripts.OnEnter(drop)
    assert.equal("Gold", GameTooltip:GetText())
  end)

  it("closes a list opened by another copy of the library", function()
    local closed
    UI.openDropdown = { owner = drop, Close = function() closed = true UI.openDropdown = nil end }
    UI.CloseDropdown()
    assert.is_true(closed)
  end)

  it("opens above when there is more room there, with fewer rows when neither side fits", function()
    local d = make(many(30))
    d.top, d.bottom = 122, 100
    d:Click()
    assert.equal("TOPLEFT", select(3, list():GetPoint()))
    assert.equal(12, #rows())
    d:Click()
    UIParent.top = 260
    d:Click()
    assert.equal(6, #rows())
    d:Click()
    UIParent.top = 140
    d.top, d.bottom = 30, 8
    d:Click()
    assert.equal(5, #rows())
    d:Click()
    UIParent.top = 40
    d:Click()
    assert.is_nil(list())
    UIParent.top = 1080
  end)

  it("matches the scale of its window", function()
    drop.effScale = 0.5
    drop:Click()
    assert.equal(0.5, list():GetScale())
  end)

  it("brings the chosen row into view and scrolls by wheel and bar", function()
    local d = make(many(30))
    d:Select(20)
    d:Click()
    local open = list()
    assert.equal(14, open.offset)
    assert.is_true(open.bar:IsShown())
    open.scripts.OnMouseWheel(open, -10)
    assert.equal(18, open.offset)
    assert.equal(18, open.bar.offset)
    open.bar:SetHeight(240)
    open.bar:Setup(12, 30, 0)
    helper.drag(open.bar, 10, 30)
    assert.equal(2, open.offset)
    assert.equal("Item 3", rows()[1].label:GetText())
  end)

  it("is at least as wide as the control and at most 320 for long texts", function()
    drop:Click()
    assert.equal(120, list():GetWidth())
    local d = make({ { text = string.rep("x", 200), value = 1 } })
    d:Click()
    assert.equal(320, list():GetWidth())
    d:Click()
    d:SetWidth(400)
    d:Click()
    assert.equal(400, list():GetWidth())
  end)

  it("does not open without anything to pick", function()
    make({}):Click()
    assert.is_nil(list())
    make({ { text = "Only a title", header = true } }):Click()
    assert.is_nil(list())
  end)

  it("closes on a second click, a click elsewhere, combat, hiding, disabling and new options", function()
    drop:Click()
    drop:Click()
    assert.is_nil(list())

    drop:Click()
    local open = list()
    helper.stub.over[open] = true
    open.scripts.OnEvent(open, "GLOBAL_MOUSE_DOWN")
    assert.is_not_nil(list())
    helper.stub.over = {}
    open.scripts.OnEvent(open, "GLOBAL_MOUSE_DOWN")
    assert.is_nil(list())

    drop:Click()
    open.scripts.OnEvent(open, "PLAYER_REGEN_DISABLED")
    assert.is_nil(list())

    drop:Click()
    drop.scripts.OnHide(drop)
    assert.is_nil(list())

    drop:Click()
    drop:Disable()
    assert.is_nil(list())
    assert.equal(0.45, drop:GetAlpha())
    drop:Click()
    assert.is_nil(list())
    drop:Enable()

    drop:Select("r")
    drop:Click()
    drop:SetOptions({ { text = "Rouge", value = "r" } })
    assert.is_nil(list())
    assert.equal("Rouge", drop.label:GetText())
  end)

  it("moves to another dropdown", function()
    local other = make(many(3))
    drop:Click()
    other:Click()
    assert.equal(other, list().owner)
    assert.is_true(helper.near(UI.T.control, drop.backdropBorder))
  end)

  it("closes when its own scroll frame scrolls, and only then", function()
    local mine, foreign = UI.ScrollFrame(UIParent), UI.ScrollFrame(UIParent)
    local d = make(COLOURS, CreateFrame("Frame", nil, mine))
    d:Click()
    foreign:SetVerticalScroll(10)
    assert.is_not_nil(list())
    mine:SetVerticalScroll(10)
    assert.is_nil(list())
    d:Click()
    UI.CloseDropdown()
    assert.is_nil(list())
  end)

  it("takes only Escape from the keyboard", function()
    drop:Click()
    local open = list()
    assert.is_true(open.keyboardOn)
    open.scripts.OnKeyDown(open, "W")
    assert.is_true(open.propagate)
    assert.is_not_nil(list())
    open.scripts.OnKeyDown(open, "ESCAPE")
    assert.is_false(open.propagate)
    assert.is_false(open.keyboardOn)
    assert.is_nil(list())
  end)

  it("works in combat without touching the keyboard", function()
    helper.stub.combat = true
    drop:Click()
    rows()[2]:Click()
    assert.same({ "r" }, picks)
  end)

  it("still closes when combat has already locked the keyboard", function()
    drop:Click()
    local open = list()
    helper.stub.combat = true
    open.scripts.OnKeyDown(open, "ESCAPE")
    assert.is_not_nil(list())
    open.scripts.OnEvent(open, "PLAYER_REGEN_DISABLED")
    assert.is_nil(list())
    assert.is_false(open:IsShown())
    helper.stub.combat = false
    drop:Click()
    drop:Click()
    assert.is_false(open.keyboardOn)
  end)

  it("plays a preview without picking", function()
    local heard = {}
    drop:Click()
    assert.is_false(rows()[2].hear:IsShown())
    drop:Click()
    drop.onPreview = function(value) heard[#heard + 1] = value end
    drop:Click()
    assert.is_false(rows()[1].hear:IsShown())
    rows()[2].hear:Click()
    assert.same({ "r" }, heard)
    assert.same({}, picks)
    assert.is_not_nil(list())
  end)
end)
