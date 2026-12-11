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

local Header = LibStub('Sushi-3.3').Clickable:NewSushi('Header', 1, 'Button')
if not Header then return end


--[[ Construct ]]--

function Header:Construct()
	local b = self:Super(Header):Construct()
	local string = b:CreateFontString()
	string:SetJustifyH('LEFT')
	string:SetPoint('TOPLEFT')

	b.Line = b:CreateTexture()
	b.Line:SetAtlas('Options_HorizontalDivider', true)
	b:SetScript('OnSizeChanged', b.OnResize)
	b:SetFontString(string)
	return b
end

function Header:New(parent, text, font, underlined)
	local b = self:Super(Header):New(parent)
	b:SetCall('OnResize', b.OnResize)
	b:SetNormalFontObject(font or GameFontNormal)
	b:SetUnderlined(underlined)
	b:SetJustifyH('LEFT')
	b:SetWidth(300)
	b:SetText(text)
	return b
end


--[[ Events ]]--

function Header:OnClick(mouse)
	if self:GetCalls('OnClick') or self:GetCalls('OnInput') then
		self:Super(Header):OnClick(mouse)
	end
end

function Header:OnResize()
	self:GetFontString():SetWidth(self:GetWidth())
	self:SetHeight(self:GetTextHeight() + (self:IsUnderlined() and 3 or 0))
	self:GetSize() -- not sure why, but prevents a client sizing bug
end


--[[ API ]]--

function Header:SetText(text)
	self:Super(Header):SetText(text)
	self:OnResize()
end

function Header:SetNormalFontObject(font)
	self:Super(Header):SetNormalFontObject(font or GameFontNormal)
	self:OnResize()
end

function Header:SetUnderlined(offset)
	local off = tonumber(offset) or 0

	self.Line:SetShown(offset)
	self.Line:SetPoint('BOTTOMLEFT', off, -off)
	self.Line:SetPoint('BOTTOMRIGHT', 0, -off)
	self:OnResize()
end

function Header:IsUnderlined()
	return self.Line:IsShown()
end

function Header:SetJustifyH(justify)
	self:GetFontString():SetJustifyH(justify)
end

function Header:GetJustifyH()
	return self:GetFontString():GetJustifyH()
end


--[[ Properties ]]--

Header.SetLabel = Header.SetText
Header.GetLabel = Header.GetText
Header.right, Header.left = 12, 12
Header.top, Header.bottom = 5, 5
Header.width = 1.0
