-- Copyright (c) 2026 AqueGen. All rights reserved. See LICENSE.
local helper = require("spec.helper")

describe("UI.ScrollBar", function()
  local UI, bar, moved
  before_each(function()
    UI = helper.load()
    moved = {}
    bar = UI.ScrollBar(UIParent, function(offset) moved[#moved + 1] = offset end)
    bar:SetHeight(200)
  end)

  it("paints without reporting a move and hides when everything fits", function()
    bar:Setup(100, 400, 50)
    assert.is_true(bar:IsShown())
    assert.equal(50, bar.offset)
    assert.equal(50, bar.thumb:GetHeight())
    bar:Setup(100, 100, 0)
    assert.is_false(bar:IsShown())
    assert.same({}, moved)
  end)

  it("keeps the thumb big enough to grab, but inside a short track", function()
    bar:Setup(10, 10000, 0)
    assert.equal(24, bar.thumb:GetHeight())
    bar:SetHeight(16)
    bar:Setup(10, 10000, 0)
    assert.equal(16, bar.thumb:GetHeight())
  end)

  it("follows the cursor both ways, for a long thumb and at any scale", function()
    bar:SetHeight(540)
    bar:Setup(540, 606, 0)
    local room = 540 - bar.thumb:GetHeight()
    helper.drag(bar, 100, 100 + room / 2)
    assert.near(33, bar.offset, 0.01)
    assert.same({ bar.offset }, moved)
    helper.drag(bar, 300, 700)
    assert.near(66, bar.offset, 0.01)
    helper.drag(bar, 300, -200)
    assert.equal(0, bar.offset)
    assert.equal(0, select(5, bar.thumb:GetPoint()))
  end)

  it("jumps to a press beside the thumb and stays put for a press on it", function()
    bar:Setup(100, 400, 0)
    helper.drag(bar, 30, 30)
    assert.same({}, moved)
    helper.drag(bar, 125, 125)
    assert.near(200, bar.offset, 0.01)
  end)

  it("ignores other mouse buttons and lets go when it is hidden", function()
    bar.scripts.OnMouseDown(bar, "RightButton")
    assert.is_nil(bar.scripts.OnUpdate)
    bar.scripts.OnUpdate = print
    bar.scripts.OnHide(bar)
    assert.is_nil(bar.scripts.OnUpdate)
  end)
end)

describe("UI.ScrollFrame", function()
  local UI, scroll
  before_each(function()
    UI = helper.load()
    scroll = UI.ScrollFrame(UIParent)
    scroll:SetHeight(100)
    scroll.range = 100
    scroll.scripts.OnScrollRangeChanged(scroll, 0, 100)
  end)

  it("scrolls by wheel within the range and moves the bar", function()
    scroll.scripts.OnMouseWheel(scroll, -1)
    assert.equal(40, scroll:GetVerticalScroll())
    assert.equal(40, scroll.bar.offset)
    for _ = 1, 3 do scroll.scripts.OnMouseWheel(scroll, -1) end
    assert.equal(100, scroll:GetVerticalScroll())
    for _ = 1, 4 do scroll.scripts.OnMouseWheel(scroll, 1) end
    assert.equal(0, scroll:GetVerticalScroll())
  end)

  it("keeps an offset set before the new range is known", function()
    scroll.range = 0
    scroll:SetVerticalScroll(250)
    scroll.range = 400
    scroll.scripts.OnScrollRangeChanged(scroll, 0, 400)
    assert.equal(250, scroll:GetVerticalScroll())
    assert.equal(250, scroll.bar.offset)
  end)

  it("takes the wheel over the bar", function()
    scroll.bar.scripts.OnMouseWheel(scroll.bar, -1)
    assert.equal(40, scroll:GetVerticalScroll())
  end)

  it("scrolls by the bar", function()
    scroll.bar:SetHeight(100)
    scroll.bar:Setup(100, 200, 0)
    helper.drag(scroll.bar, 10, 45)
    assert.equal(70, scroll:GetVerticalScroll())
  end)

  it("comes back into range when the content shrinks", function()
    scroll:SetVerticalScroll(90)
    scroll.range = 30
    scroll.scripts.OnScrollRangeChanged(scroll, 0, 30)
    assert.equal(30, scroll:GetVerticalScroll())
    scroll.range = 0
    scroll.scripts.OnScrollRangeChanged(scroll, 0, 0)
    assert.is_false(scroll.bar:IsShown())
  end)

  it("leaves OnSizeChanged to the caller", function()
    assert.is_nil(scroll:GetScript("OnSizeChanged"))
    scroll.range = 0
    helper.find(scroll, function(c) return c.scripts.OnSizeChanged end).scripts.OnSizeChanged()
    assert.is_false(scroll.bar:IsShown())
  end)
end)
