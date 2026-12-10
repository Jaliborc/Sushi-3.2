--[[
Copyright 2008-2026 João Cardoso
Sushi is distributed under the terms of the GNU General Public License (or the Lesser GPL).
This file is part of Sushi.

Sushi is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Sushi is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Sushi. If not, see <http://www.gnu.org/licenses/>.
--]]

local Lib = LibStub('Sushi-3.3')
local Icon = Lib.Check:NewSushi('IconCheck', 1, 'CheckButton')
if not Icon then return end

function Icon:Construct()
	local b = self:Super(Icon):Construct()
	local icon = Lib.Canvas(b)
	icon:SetFrameLevel(b:GetFrameLevel())
	icon:SetPoint('LEFT', 2, 2)

	local normal = b:GetNormalTexture()
	normal:ClearAllPoints()

	b.Icon = icon
	return b
end

function Icon:New(parent, art, text, width,height)
	local b = self:Super(Icon):New(parent, text)
	b:SetArt(art, width,height)
	return b
end

function Icon:SetArt(art, width,height)
	local icon = self.Icon
	icon:SetArt(art, width,height)

	local w,h = icon:GetSize()
	local x,y = max(10, 16 - w / 10), max(10, 16 - h / 10)
	icon:SetPoint('LEFT', 2, y / 2 - 3)

	self.WidthOff = w + x + 5
	self:GetFontString():SetPoint('LEFT', self.WidthOff, 1)
	self:GetNormalTexture():SetPoint('BOTTOMRIGHT', icon, x, -y)
	self:SetSize(max(self.MinWidth, self:GetTextWidth() + self.WidthOff), max(26, h + y - 2))
end

function Icon:GetArt()
	return self.Icon:GetArt()
end

Icon.bottom = 10
Icon.top = 2
