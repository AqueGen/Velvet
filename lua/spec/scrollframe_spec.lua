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
    assert.equal(50, bar:GetValue())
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

  it("shows the thumb again on the frame after the bar appears", function()
    local shown = 0
    bar.thumb.Show = function() shown = shown + 1 end
    bar:Setup(100, 400, 0)
    assert.equal(0, shown)
    bar:GetScript("OnUpdate")(bar)
    assert.equal(1, shown)
    assert.is_nil(bar:GetScript("OnUpdate"))
    bar:Setup(100, 400, 50)
    assert.is_nil(bar:GetScript("OnUpdate"))
  end)

  it("reports a drag", function()
    bar:Setup(100, 400, 0)
    bar:SetValue(120)
    assert.same({ 120 }, moved)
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
    assert.equal(40, scroll.bar:GetValue())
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
    assert.equal(250, scroll.bar:GetValue())
  end)

  it("takes the wheel over the bar", function()
    scroll.bar.scripts.OnMouseWheel(scroll.bar, -1)
    assert.equal(40, scroll:GetVerticalScroll())
  end)

  it("scrolls by the bar", function()
    scroll.bar:SetValue(70)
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
