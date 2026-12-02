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
local Card = Lib.Clickable:NewSushi('Card', 2, 'Button')
if not Card then return end


--[[ Construct ]]--

function Card:Construct()
	local b = self:Super(Card):Construct()

	local wash = b:CreateTexture(nil, 'BACKGROUND')
	wash:SetColorTexture(1,1,1, 0.06)
	wash:SetAllPoints(b)

	local art = Lib.Canvas(b)
	art:SetBackdrop(b.ArtBackdrop)
	art:EnableMouse(false)

	local title = b:CreateFontString(nil, 'ARTWORK')
	local text = b:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
	text:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', 0, -3)
	text:SetTextColor(0.82, 0.82, 0.82)
	text:SetJustifyV('TOP')

	b.Wash, b.Art, b.Title, b.Text = wash, art, title, text
	b.Indicator = b:ConstructIndicator()

	b:SetFontString(title)
	b:SetNormalFontObject(GameFontNormalLarge)
	b:SetHighlightFontObject(GameFontHighlightLarge)
	b:SetScript('OnDisable', b.UpdateState)
	b:SetScript('OnEnable', b.UpdateState)
	b:SetScript('OnSizeChanged', b.Layout)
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

function Card:New(parent, title, text, art, orientation)
	local b = self:Super(Card):New(parent)
	b:UpdateState()
	b:SetOrientation(orientation)
	b:SetText(title or '')
	b:SetDescription(text)
	b:SetArt(art)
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

function Card:SetArt(art)
	self.Art:SetSource(art)
	self:Layout()
end

function Card:GetArt()
	return self.Art:GetSource()
end

function Card:SetOrientation(orientation)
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

	self.Title:SetJustifyH(justify)
	self.Title:SetWidth(textWidth)
	self.Text:SetJustifyH(justify)
	self.Text:SetWidth(textWidth)

	self.Indicator:ClearAllPoints()
	self.Title:ClearAllPoints()
	self.Art:ClearAllPoints()

	local titleHeight = self.Title:GetStringHeight() + 3
	local textHeight = titleHeight + self.Text:GetStringHeight()

	if isVertical then
		self:SetSize(160, max(artHeight + textHeight + indicatorHeight + 31, self:GetParent():GetHeight()))
		self.Title:SetPoint('TOP', self.Art, 'BOTTOM', 0, -14)
		self.Indicator:SetPoint('BOTTOM', 0, 6)
		self.Art:SetPoint('TOP', 0, -8)
	else
		self:SetSize(max(320, self:GetParent():GetWidth()), max(artHeight, textHeight, indicatorHeight) + 17)
		self.Title:SetPoint('LEFT', self, 'LEFT', artWidth + 26, titleHeight / 2 - 8)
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
