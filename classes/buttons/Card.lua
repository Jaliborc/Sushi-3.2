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
local CardButton = Lib.Clickable:NewSushi('CardButton', 1, 'Button')
if not CardButton then return end


--[[ Construct ]]--

function CardButton:Construct()
	local b = self:Super(CardButton):Construct()

	local wash = b:CreateTexture(nil, 'BACKGROUND')
	wash:SetColorTexture(1,1,1, 0.06)
	wash:SetAllPoints(b)
	wash:Hide()

	local art = Lib.Canvas(b)
	art:SetBackdrop(b.ArtBackdrop)
	art:EnableMouse(false)

	local title = b:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')

	local text = b:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
	text:SetTextColor(0.82, 0.82, 0.82)
	text:SetJustifyV('TOP')

	b.Wash = wash
	b.Art, b.Title, b.Text = art, title, text
	b:SetFontString(title)
	b:SetScript('OnSizeChanged', b.Layout)
	b:SetScript('OnDisable', b.UpdateState)
	b:SetScript('OnEnable', b.UpdateState)
	return b
end

function CardButton:New(parent, title, text, art, orientation)
	local b = self:Super(CardButton):New(parent)
	b:SetOrientation(orientation)
	b:SetWidth(b.orientation == 'VERTICAL' and 160 or 320)
	b:SetText(title or '')
	b:SetDescription(text)
	b.Wash:Hide()
	b:UpdateState()
	b:SetArt(art)
	return b
end


--[[ Events ]]--

function CardButton:OnEnter()
	self:Super(CardButton):OnEnter()
	self.Wash:Show()
	self:UpdateState()
end

function CardButton:OnLeave()
	self:Super(CardButton):OnLeave()
	self.Wash:Hide()
	self:UpdateState()
end

--[[ API ]]--

function CardButton:SetText(text)
	self:Super(CardButton):SetText(text)
	self:Layout()
end

function CardButton:SetDescription(text)
	self.Text:SetText(text or '')
	self:Layout()
end

function CardButton:GetDescription()
	return self.Text:GetText()
end

function CardButton:SetArt(art)
	self.Art:SetSource(art)
	self:Layout()
end

function CardButton:GetArt()
	return self.Art:GetSource()
end

function CardButton:SetOrientation(orientation)
	self.orientation = orientation
	self:Layout()
end

function CardButton:GetOrientation()
	return self.orientation
end


--[[ Update ]]--

function CardButton:UpdateState()
	local enabled = self:IsEnabled()
	self.Art:SetDesaturation(enabled and 0 or 1)
	self.Title:SetAlpha(enabled and 1 or 0.55)
	self.Text:SetAlpha(enabled and 1 or 0.55)
end

function CardButton:Layout()
	local width = self:GetWidth()
	local artWidth, artHeight = self.Art:GetSize()
	local checkWidth, checkHeight = 0, 0
	if self.Check then
		checkWidth, checkHeight = self.Check:GetSize()
		self.Check:ClearAllPoints()
	end
	local isVertical = self:GetOrientation() == 'VERTICAL'
	local words = width - 24
	if not isVertical then
		words = words - artWidth - 14 * 2 - checkWidth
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
	               artHeight + textHeight + checkHeight + 14 or
				   math.max(artHeight, textHeight, checkHeight)

	if isVertical then
		self.Title:SetPoint('TOP', self.Art, 'BOTTOM', 0, -14)
		if self.Check then self.Check:SetPoint('BOTTOM', 0, 6) end
		self.Art:SetPoint('TOP', 0, -8)
	else
		self.Title:SetPoint('TOPLEFT', artWidth + 26, -floor((height - textHeight) / 2 + 8))
		if self.Check then self.Check:SetPoint('RIGHT', -12, 0) end
		self.Art:SetPoint('LEFT', 12, 0)
	end

	self:SetHeight(floor(height + 17))
	self:FireCalls('OnResize')
end


--[[ Properties ]]--

CardButton.orientation = 'HORIZONTAL'
CardButton.SetLabel, CardButton.GetLabel = CardButton.SetText, CardButton.GetText
CardButton.ArtBackdrop = {
	bgFile = [[Interface\Buttons\WHITE8X8]],
	edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
	tile = true, tileSize = 16, edgeSize = 10,
	insets = { left = 2, right = 2, top = 2, bottom = 2 },
	edgeColor = CreateColor(0.5, 0.5, 0.5, 1),
	color = CreateColor(0, 0, 0, 0.55),
}
