-- Copyright (c) 2026 AqueGen. All rights reserved. See LICENSE.
local lib = LibStub("LibVelvet-1.0")
if not lib.loading then return end

local T = lib.T
local GUTTER, BAR_W, MIN_THUMB, WHEEL = 14, 6, 24, 40

-- Measured on 12.2: a thumb laid out inside OnScrollRangeChanged stays undrawn until it is shown again on a later frame.
local function Redraw(bar)
    bar:SetScript("OnUpdate", nil)
    bar.thumb:Hide()
    bar.thumb:Show()
end

local function Setup(bar, visible, total, offset)
    local range = math.max(total - visible, 0)
    local track = bar:GetHeight()
    bar.updating = true
    bar:SetMinMaxValues(0, range)
    bar:SetValue(offset)
    bar.updating = nil
    bar.thumb:SetHeight(math.min(track, math.max(MIN_THUMB, total > 0 and track * visible / total or track)))
    if range > 0.5 and not bar:IsShown() then bar:SetScript("OnUpdate", Redraw) end
    bar:SetShown(range > 0.5)
end

function lib.ScrollBar(parent, onScroll)
    local bar = CreateFrame("Slider", nil, parent)
    bar:SetWidth(GUTTER)
    bar:SetOrientation("VERTICAL")
    bar:EnableMouse(true)
    bar.track = bar:CreateTexture(nil, "BACKGROUND")
    bar.track:SetPoint("TOP")
    bar.track:SetPoint("BOTTOM")
    bar.track:SetWidth(BAR_W)
    bar.track:SetColorTexture(unpack(T.track))
    bar.thumb = bar:CreateTexture(nil, "OVERLAY")
    bar.thumb:SetSize(BAR_W, MIN_THUMB)
    bar.thumb:SetColorTexture(unpack(T.scrollThumb))
    bar:SetThumbTexture(bar.thumb)
    bar:SetScript("OnValueChanged", function(self, value)
        if not self.updating then onScroll(value) end
    end)
    bar.Setup = Setup
    bar:Hide()
    return bar
end

local function Sync(scroll)
    local visible = scroll:GetHeight()
    scroll.bar:Setup(visible, visible + scroll:GetVerticalScrollRange(), scroll:GetVerticalScroll())
end

local function Wheel(scroll, delta)
    scroll:SetVerticalScroll(math.max(0, math.min(scroll:GetVerticalScrollRange(), scroll:GetVerticalScroll() - delta * WHEEL)))
end

function lib.ScrollFrame(parent)
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    scroll.bar = lib.ScrollBar(scroll, function(offset) scroll:SetVerticalScroll(offset) end)
    scroll.bar:SetPoint("TOPLEFT", scroll, "TOPRIGHT")
    scroll.bar:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT")
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", Wheel)
    scroll.bar:EnableMouseWheel(true)
    scroll.bar:SetScript("OnMouseWheel", function(_, delta) Wheel(scroll, delta) end)
    scroll:SetScript("OnScrollRangeChanged", function(self)
        local range = self:GetVerticalScrollRange()
        if self:GetVerticalScroll() > range + 0.01 then self:SetVerticalScroll(range) end
        Sync(self)
    end)
    scroll:SetScript("OnVerticalScroll", function(self)
        lib.CloseDropdown(self)
        Sync(self)
    end)
    local watch = CreateFrame("Frame", nil, scroll)
    watch:SetAllPoints()
    watch:SetScript("OnSizeChanged", function() Sync(scroll) end)
    return scroll
end
