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

	local title = b:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
	local text = b:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
	text:SetTextColor(0.82, 0.82, 0.82)
	text:SetJustifyV('TOP')

	b.Wash, b.Art, b.Title, b.Text = wash, art, title, text
	b:SetScript('OnSizeChanged', b.Layout)
	b:SetScript('OnDisable', b.UpdateState)
	b:SetScript('OnEnable', b.UpdateState)
	b:SetFontString(title)
	return b
end

function Card:CreateIndicator()
	local anchor = CreateFrame('Frame', nil, self)
	anchor:SetSize(26, 26)
	anchor:EnableMouse(false)

	local path = 'Interface/Glues/Common/Glue-RightArrow-Button-'
	self:SetNormalTexture(path .. 'Up')
	self:SetPushedTexture(path .. 'Down')
	self:SetHighlightTexture(path .. 'Highlight', 'ADD')

	for _, texture in ipairs({self:GetNormalTexture(), self:GetPushedTexture(), self:GetHighlightTexture()}) do
		texture:ClearAllPoints()
		texture:SetAllPoints(anchor)
	end
	return anchor
end

function Card:New(parent, title, text, art, orientation)
	local b = self:Super(Card):New(parent)
	b.Wash:Hide()
	b:SetOrientation(orientation)
	b:SetWidth(b.orientation == 'VERTICAL' and 160 or 320)
	b:SetText(title or '')
	b:SetDescription(text)
	b:SetArt(art)
	b:Enable()
	return b
end


--[[ Events ]]--

function Card:OnEnter()
	self:Super(Card):OnEnter()
	self.Wash:Show()
	self:UpdateState()
end

function Card:OnLeave()
	self:Super(Card):OnLeave()
	self.Wash:Hide()
	self:UpdateState()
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
	local width = self:GetWidth()
	local artWidth, artHeight = self.Art:GetSize()
	self.Indicator = self.Indicator or self:CreateIndicator()
	local indicatorWidth, indicatorHeight = self.Indicator:GetSize()
	self.Indicator:ClearAllPoints()
	local isVertical = self:GetOrientation() == 'VERTICAL'
	local words = width - 24
	if not isVertical then
		words = words - artWidth - 14 * 2 - indicatorWidth
	end

	self.Title:SetWidth(max(40, words))
	self.Title:SetJustifyH(isVertical and 'CENTER' or 'LEFT')
	self.Text:SetJustifyH(isVertical and 'CENTER' or 'LEFT')
	self.Text:SetPoint('TOPLEFT', self.Title, 'BOTTOMLEFT', 0, -3)
	self.Text:SetWidth(max(40, words))

	self.Title:ClearAllPoints()
	self.Art:ClearAllPoints()

	local textHeight = self.Title:GetStringHeight() + 3 + self.Text:GetStringHeight()
	local height = isVertical and
	               artHeight + textHeight + indicatorHeight + 14 or
				   math.max(artHeight, textHeight, indicatorHeight)

	if isVertical then
		self.Title:SetPoint('TOP', self.Art, 'BOTTOM', 0, -14)
		self.Indicator:SetPoint('BOTTOM', 0, 6)
		self.Art:SetPoint('TOP', 0, -8)
	else
		self.Title:SetPoint('TOPLEFT', artWidth + 26, -floor((height - textHeight) / 2 + 8))
		self.Indicator:SetPoint('RIGHT', -12, 0)
		self.Art:SetPoint('LEFT', 12, 0)
	end

	self:SetHeight(floor(height + 17))
	self:FireCalls('OnResize')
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
