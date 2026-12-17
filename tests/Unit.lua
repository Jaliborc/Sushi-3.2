--[[
Copyright 2008-2026 João Cardoso
Sushi is distributed under the terms of the GNU General Public License (or the Lesser GPL).
This file is part of Sushi.

Sushi is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Sushi is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Sushi. If not, see <http://www.gnu.org/licenses/>.
--]]

local Tests = WoWUnit and WoWUnit('Sushi-3.3')
if not Tests then return end

local Sushi = LibStub('Sushi-3.3')
local AreEqual, IsFalse, IsTrue = WoWUnit.AreEqual, WoWUnit.IsFalse, WoWUnit.IsTrue

function Tests:CallableReset()
	local c = Sushi.Callable:NewClass('Frame')
	c.default = 1

	local f = c()
	f.var = 2
	f.Static = 3
	f:Release()

	AreEqual(f.default, 1)
	AreEqual(f.var, nil)
	AreEqual(f.Static, 3)
end

function Tests:PopupCanAccept()
	local accepted, blocked
	local popup = Sushi.Popup {
		text = 'Name', editBox = '', button1 = OKAY,
		CanAccept = function(_, text) return not blocked and strlenutf8(text) >= 3 end,
		OnAccept = function(_, text) accepted = text end
	}

	IsFalse(popup.acceptButton:IsEnabled())
	popup.textInput:SetText('ab')
	popup.textInput:OnEnterPressed()
	AreEqual(accepted, nil)
	popup.textInput:SetText('abc')
	IsTrue(popup.acceptButton:IsEnabled())
	blocked = true
	popup:Accept()
	IsFalse(popup.acceptButton:IsEnabled())
	blocked = false
	popup:UpdateAccept()
	IsTrue(popup.acceptButton:IsEnabled())
	popup:Accept()
	AreEqual(accepted, 'abc')
end

function Tests:MoneyEditCalls()
	local text, input, updated
	local money = Sushi.MoneyEdit(UIParent, 0)
	money:SetCall('OnText', function(_, value) text = value end)
	money:SetCall('OnInput', function(_, value) input = value end)
	money:SetCall('OnUpdate', function() updated = true end)
	money.Gold:SetNumber(1)
	money.Silver:SetNumber(2)
	money.Copper:SetNumber(3)
	AreEqual(text, 10203)
	AreEqual(input, nil)
	AreEqual(updated, nil)
	money:OnEnterPressed(money.Copper)
	AreEqual(input, 10203)
	IsTrue(updated)
	money:Release()
end

function Tests:GroupAdd()
	local group = Sushi.Group()
	group:Add('HelpButton')
	group:Add(CreateFrame('Frame', nil, group))
end

function Tests:GroupResize()
	local group = Sushi.Group(nil, function(group)
		group:Add('HelpButton')
		group:AddBreak()

		IsTrue(group:GetWidth() > 0 and group:GetHeight() > 0)
	end)
end

function Tests:GroupContent()
	local group = Sushi.Group()

	AreEqual(group:GetContent(), group)
	group:Release()
end

function Tests:ScrollRange()
	local scroll = Sushi.Scroll(UIParent, function(scroll)
		for i = 1, 12 do
			scroll:Add('RedButton', 'Entry ' .. i)
		end
	end)
	scroll:SetSize(300, 200)
	scroll:Show()

	if scroll.ScrollFrame then
		AreEqual(scroll:GetWidth(), 300)
		AreEqual(scroll:GetHeight(), 200)
		IsTrue(scroll:GetScrollRange() > 0)
	end

	scroll:Release()
end

function Tests:ScrollClamp()
	local scroll = Sushi.Scroll(UIParent, function(scroll)
		for i = 1, 12 do
			scroll:Add('RedButton', 'Entry ' .. i)
		end
	end)
	scroll:SetSize(300, 200)
	scroll:Show()

	if scroll.ScrollFrame then
		scroll:ScrollTo(-50)
		AreEqual(scroll:GetScroll(), 0)

		scroll:ScrollTo(9999)
		AreEqual(scroll:GetScroll(), scroll:GetScrollRange())
	end

	scroll:Release()
end

function Tests:ScrollFit()
	local scroll = Sushi.Scroll(UIParent, function(scroll)
		scroll:Add('HelpButton')
	end)
	scroll:SetSize(300, 200)
	scroll:Show()

	if scroll.ScrollFrame then
		AreEqual(scroll:GetScrollRange(), 0)
	end

	scroll:Release()
end

function Tests:FauxScrollOffset()
	local scroll = Sushi.FauxScroll(UIParent, 3, 27)
	scroll:SetChildren(function()
		scroll:SetNumEntries(5)

		for i = scroll:First(), scroll:Last() do
			scroll:Add('RedButton', 'Entry ' .. i)
		end
	end)

	if scroll.Scroll then
		AreEqual(scroll:First(), 1)

		scroll.Scroll:SetVerticalScroll(27)
		AreEqual(scroll:First(), 2)
		AreEqual(scroll:Last(), 4)

		scroll.Scroll:SetVerticalScroll(54)
		AreEqual(scroll:First(), 3)
		AreEqual(scroll:Last(), 5)
	end

	scroll:Release()
end
