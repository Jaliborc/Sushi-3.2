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
local Card = Lib.Clickable:NewSushi('Card', 1, 'Button')
if not Card then return end


--[[ Construct ]]--

function Card:Construct()
	local b = self:Super(Card):Construct()

	local title = b:CreateFontString(nil, 'ARTWORK')
	local text = b:CreateFontString(nil, 'ARTWORK', 'ObjectiveFont')
	text:SetPoint('TOPRIGHT', title, 'BOTTOMRIGHT', 0, -3)
	text:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', 0, -3)
	text:SetJustifyV('TOP')

	local art = Lib.Canvas(b)
	art:EnableMouse(false)

	local wash = b:CreateTexture(nil, 'BACKGROUND')
	wash:SetColorTexture(1,1,1, 0.06)
	wash:SetAllPoints()
	wash:Hide()

	b.Wash, b.Art, b.Title, b.Text = wash, art, title, text
	b.Indicator = b:ConstructIndicator()

	b:SetFontString(title)
	b:SetNormalFontObject(GameFontNormalLarge)
	b:SetHighlightFontObject(GameFontHighlightLarge)
	b:SetScript('OnDisable', b.UpdateState)
	b:SetScript('OnEnable', b.UpdateState)
	return b
end

function Card:ConstructIndicator()
	local anchor = CreateFrame('Frame', nil, self)
	anchor:EnableMouse(false)
	anchor:SetSize(26, 26)

	self:SetNormalTexture('Interface/Glues/Common/Glue-RightArrow-Button-Up')
	self:SetPushedTexture('Interface/Glues/Common/Glue-RightArrow-Button-Down')
	self:SetHighlightTexture('Interface/Glues/Common/Glue-RightArrow-Button-Highlight', 'ADD')

	for _, texture in ipairs{self:GetNormalTexture(), self:GetPushedTexture(), self:GetHighlightTexture()} do
		texture:SetAllPoints(anchor)
	end
	return anchor
end

function Card:New(parent, title, text, art, orientation, backdrop)
	local b = self:Super(Card):New(parent)
	b:UpdateState()
	b:SetOrientation(orientation)
	b:SetArt(art, backdrop)
	b:SetText(title or '')
	b:SetDescription(text)
	return b
end


--[[ Events ]]--

function Card:OnEnter()
	self:Super(Card):OnEnter()
	self.Wash:Show()
end

function Card:OnLeave()
	self:Super(Card):OnLeave()
	self.Wash:Hide()
end


--[[ API ]]--

function Card:SetText(text)
	self:Super(Card):SetText(text)
	self:Layout()
end

function Card:SetDescription(text)
	self.Text:SetText(text or '')
	self:Layout()
end

function Card:GetDescription()
	return self.Text:GetText()
end

function Card:SetArt(art, backdrop)
	self.art = art
	self.Art:SetArt(function(f)
		if backdrop ~= false then
			f:Template('BackdropTemplate', 0, 0, 0, 0, self.ArtBackdrop)
		end
		f:Draw(art)
	end)
	self:Layout()
end

function Card:GetArt()
	return self.art
end

function Card:SetOrientation(orientation)
	self.width = orientation == 'HORIZONTAL' and 1.0
	self.height = orientation == 'VERTICAL' and 1.0
	self.orientation = orientation
	self:Layout()
end

function Card:GetOrientation()
	return self.orientation
end


--[[ Update ]]--

function Card:UpdateState()
	local enabled = self:IsEnabled()
	self.Art:SetDesaturation(enabled and 0 or 1)
	self.Title:SetAlpha(enabled and 1 or 0.55)
	self.Text:SetAlpha(enabled and 1 or 0.55)
end

function Card:Layout()
	local artWidth, artHeight = self.Art:GetSize()
	local indicatorWidth, indicatorHeight = self.Indicator:GetSize()
	local isVertical = self:GetOrientation() == 'VERTICAL'
	local textWidth = max(40, isVertical and 140 or (292 - artWidth - indicatorWidth))
	local justify = isVertical and 'CENTER' or 'LEFT'

	self.Art:ClearAllPoints()
	self.Title:ClearAllPoints()
	self.Indicator:ClearAllPoints()

	self.Title:SetJustifyH(justify)
	self.Title:SetWidth(textWidth)
	self.Text:SetJustifyH(justify)
	self.Text:SetWidth(textWidth)

	local textHeight = self.Title:GetStringHeight() + 3 + self.Text:GetStringHeight()
	if isVertical then
		self:SetSize(160, artHeight + textHeight + indicatorHeight + 36)
		self.Title:SetPoint('TOP', self.Art, 'BOTTOM', 0, -14)
		self.Indicator:SetPoint('BOTTOM', 0, 6)
		self.Art:SetPoint('TOP', 0, -8)
	else
		self:SetSize(320, max(artHeight, textHeight, indicatorHeight) + 17)
		self.Title:SetPoint('RIGHT', self.Indicator, 'LEFT', -4, 8)
		self.Title:SetPoint('LEFT', self.Art, 'RIGHT', 8, 8)
		self.Indicator:SetPoint('RIGHT', -12, 0)
		self.Art:SetPoint('LEFT', 12, 0)
	end
end


--[[ Properties ]]--

Card.orientation = 'HORIZONTAL'
Card.SetLabel, Card.GetLabel = Card.SetText, Card.GetText
Card.ArtBackdrop = {
	bgFile = [[Interface\Buttons\WHITE8X8]],
	edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
	tile = true, tileSize = 16, edgeSize = 10,
	insets = { left = 2, right = 2, top = 2, bottom = 2 },
	edgeColor = CreateColor(0.5, 0.5, 0.5, 1),
	color = CreateColor(0, 0, 0, 0.55),
}
