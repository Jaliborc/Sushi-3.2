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
if Lib.CardCheck and Lib.CardCheck.__version == 1 then
	Lib.CardCheck.__super = Lib.CardButton
end

local CardCheck = Lib.CardButton:NewSushi('CardCheck', 2, 'CheckButton')
if not CardCheck then return end


--[[ Construct ]]--

function CardCheck:Construct()
	local b = self:Super(CardCheck):Construct()

	local light = b:CreateTexture(nil, 'BACKGROUND')
	light:SetColorTexture(1,1,1,1)
	light:SetGradient('HORIZONTAL', CreateColor(1, 0.82, 0, 0.16), CreateColor(1, 0.82, 0, 0))
	light:SetAllPoints(b)

	local check = Lib.Check(b, '')
	check:SetSize(26, 26)
	check:EnableMouse(false)

	b.Light, b.Check = light, check
	return b
end

function CardCheck:New(parent, title, text, art, checked, orientation)
	local b = self:Super(CardCheck):New(parent, title, text, art, orientation)
	b:SetChecked(checked)
	return b
end


--[[ Events ]]--

function CardCheck:OnClick(mouse)
	self:SetChecked(self:GetChecked())
	self:FireCalls('OnCheck', mouse, self:GetChecked())
	self:Super(CardCheck):OnClick(mouse)
end


--[[ API ]]--

function CardCheck:SetChecked(checked)
	self:Super(CardCheck):SetChecked(checked)
	self.Check:SetChecked(checked)
	self:UpdateState()
end

function CardCheck:UpdateState()
	local checked = self:GetChecked()
	local alpha = (checked and 1) or (self.Wash:IsShown() and 0.85) or 0.55

	self.Title:SetTextColor(checked and 1 or .7, checked and .82 or .7, checked and 0 or .7)
	self.Art:SetDesaturation(checked and 0 or 1)
	self.Check:SetShown(checked)
	self.Light:SetShown(checked)
	self.Check:SetAlpha(alpha)
	self.Title:SetAlpha(alpha)
	self.Text:SetAlpha(alpha)
end

CardCheck.SetValue, CardCheck.GetValue = CardCheck.SetChecked, CardCheck.GetChecked
