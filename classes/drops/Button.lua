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

local Sushi = LibStub('Sushi-3.3')
local Button = Sushi.Clickable:NewSushi('DropButton', 2, 'CheckButton', 'UIDropDownMenuButtonTemplate', true)
if not Button then return end

local Modern = LE_EXPANSION_LEVEL_CURRENT > LE_EXPANSION_WRATH_OF_THE_LICH_KING
local TitleFont = Modern and GameFontNormalLeft or GameFontNormalSmallLeft
local NormalFont = Modern and  GameFontHighlightLeft or GameFontHighlightSmallLeft
local DisableFont = Modern and GameFontDisableLeft or GameFontDisableSmallLeft


--[[ Construct ]]--

function Button:Construct()
	local b = self:Super(Button):Construct()
	local name = b:GetName()

	b.Arrow = _G[name .. 'ExpandArrow']
	b.Arrow:SetScript('OnEnter', nil)
	b.Arrow:SetScript('OnMouseDown', nil)
	b.Highlight:SetPoint('BOTTOMRIGHT', 2, 0)
	b.Icon = _G[name .. 'Icon']
	b.Icon:Show()

	b:SetScript('OnEnable', nil)
	b:SetScript('OnDisable', nil)
	b:SetHighlightTexture(b.Highlight)
	b:SetCheckedTexture(_G[name .. 'Check'])
	b:SetNormalTexture(_G[name .. 'UnCheck'])
	return b
end

function Button:New(parent, info)
	local info = info or {}
	local sublevel = info.menuTable or info.sublevel or info.children
	local font = info.fontObject or info.isTitle and TitleFont or NormalFont
	local b = self:Super(Button):New(parent)

	b:SetKeys(info)
	b:SetSublevel(sublevel)
	b:SetNormalFontObject(font)
	b:SetHighlightFontObject(font)
	b:SetDisabledFontObject(b.fontObject or b.isTitle and TitleFont or DisableFont)
	b:SetText(b.text)

	b:SetCall('OnClick', b.func)
	b:SetCheckable(not b.isTitle and not b.notCheckable, not b.isNotRadio)
	b:SetFletched(b.arrow or b.hasArrow or sublevel)
	b:SetEnabled(not b.disabled and not b.isTitle)
	b:SetTooltip(b.tooltipTitle, b.tooltipText)
	b:SetChecked(b.checked)
	b:SetIcon(b.icon)

	b:SetRelativeWidth(1)

	return b
end

function Button:Reset()
	self:SetSublevel(nil)
	self:Super(Button):Reset()
end


--[[ Events ]]--

function Button:OnClick()
	self.checked = self:GetChecked()
	self:Super(Button):OnClick()
end

function Button:OnUpdate()
	self.panel:SetShown(self.panel:IsMouseInteracting())
	self:SetHighlightLocked(self.panel:IsVisible())
end


--[[ API ]]--

function Button:SetText(text)
	self:Super(Button):SetText(text)
	self:UpdateSize()
end

function Button:SetEnabled(enabled)
	self:Super(Button):SetEnabled(enabled)
	self.Arrow:SetEnabled(enabled)
end

function Button:SetIcon(icon)
	if icon and C_Texture.GetAtlasInfo(icon) then
		self.Icon:SetAtlas(icon)
	else
		self.Icon:SetTexture(icon)
	end
end

function Button:GetIcon()
	return self.Icon:GetAtlas() or self.Icon:GetTexture()
end

function Button:SetCheckable(checkable, radio)
	local uv = radio and 0.5 or 0

	self.left = rawget(self, 'left') or (checkable and 10 or 16)
	self:GetNormalTexture():SetTexCoord(0.5, 1, uv, uv+0.5)
	self:GetNormalTexture():SetAlpha(checkable and 1 or 0)
	self:GetCheckedTexture():SetTexCoord(0, 0.5, uv, uv+0.5)
	self:GetCheckedTexture():SetAlpha(checkable and 1 or 0)
	self:GetFontString():SetPoint('LEFT', checkable and 20 or 0, 0)
	self:UpdateSize()
end

function Button:IsCheckable()
	local normal = self:GetNormalTexture()
	return normal:GetAlpha() > 0, select(3, normal:GetTexCoord()) > 0
end

function Button:SetSublevel(children)
	if self.panel then
		self.panel:Release()
	end

	self.panel = children and Sushi.Dropdown(self, children):SetPoint('TOPLEFT', self, 'RIGHT')
	self:SetScript('OnUpdate', self.panel and self.OnUpdate)
	self:SetHighlightLocked(false)
end

function Button:SetFletched(hasArrow)
	self.right = rawget(self, 'right') or (hasArrow and 10 or 16)
	self.Arrow:SetShown(hasArrow)
	self:UpdateSize()
end

function Button:IsFletched()
	return self.Arrow:IsShown()
end

function Button:ResolveWidth(parent)
	local width = self:Super(Button):ResolveWidth(parent)
	local content = self:GetTextWidth() + (self:IsCheckable() and 24 or 4) + (self:IsFletched() and 14 or 0)
	return min(max(width, content), self.maxWidth or math.huge)
end

function Button:UpdateSize()
	self:Super(Button):UpdateSize()
	if not self.relativeHeight then
		self:SetHeight(max(self:GetTextHeight(), 16))
	end
end


--[[ Properties ]]--

Button.SetLabel, Button.GetLabel = Button.SetText, Button.GetText
Button.left, Button.right = 16, 16
Button.top, Button.bottom = 1, 1