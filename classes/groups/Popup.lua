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

local Popup, old = LibStub('Sushi-3.3').Group:NewSushi('Popup', 1)
if not Popup then return end

local Magnifier = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE or WOW_PROJECT_ID == 18) and 'communities-icon-searchmagnifyingglass' or 'shop-games-magnifyingglass'
local Locale, Go2Browser = GetLocale()

if Locale == 'deDE' then
    Go2Browser = 'Kopieren Sie diese URL in Ihren Browser'
elseif Locale == 'frFR' then
    Go2Browser = 'Copiez cette URL dans votre navigateur'
elseif Locale == 'esES' or Locale == 'esMX' then
    Go2Browser = 'Copia esta URL en tu navegador'
elseif Locale == 'ruRU' then
    Go2Browser = 'Скопируйте эту ссылку в ваш браузер'
elseif Locale == 'ptBR' then
    Go2Browser = 'Copie este URL no seu browser'
elseif Locale == 'itIT' then
    Go2Browser = 'Copia questo URL nel tuo browser'
elseif Locale == 'koKR' then
    Go2Browser = '이 URL을 브라우저에 복사하세요'
elseif Locale == 'zhCN' then
    Go2Browser = '复制此网址到您的浏览器'
elseif Locale == 'zhTW' then
    Go2Browser = '複製此網址到您的瀏覽器'
else
    Go2Browser = 'Copy this url into your browser'
end


--[[ Manage ]]--

function Popup:External(url)
	return self:New {id = url, icon = Magnifier, text = Go2Browser, editBox = url, button1 = OKAY}
end

function Popup:Toggle(input)
	return self:Cancel(input) or self:New(input)
end

function Popup:Cancel(input)
	local f = input and self:GetActive(input)
	return f and (f:Release('closed') or true)
end

function Popup:Organize()
	for i, f in self:IterateActive() do
		local anchor = i == 1 and self:LastNative() or self.Active[i-1]
		if anchor then
			f:SetPoint('TOP', anchor, 'BOTTOM', 0, -15)
		else
			f:SetPoint('TOP', UIParent, 'TOP', 0, -135)
		end
	end
end

function Popup:GetActive(target)
	for i, f in self:IterateActive() do
		if f == target or f.id == target then
			return f, i
		end
	end
end

function Popup:IterateActive()
	return ipairs(self.Active)
end

function Popup:LastNative()
	if StaticPopup_DisplayedFrames then
		return StaticPopup_DisplayedFrames[#StaticPopup_DisplayedFrames]
	end

	local i = 0
	while true do --> thanks blizz, very simple and efficient, great change making everything local
		local k = i+1
		local frame = _G['StaticPopup'..k]
		if not frame or not frame:IsShown() then
			return _G['StaticPopup'..i]
		end

		i = k
	end
end


--[[ Construct ]]--

function Popup:Construct()
	local f = self:Super(Popup):Construct()
	f:SetScript('OnKeyDown', f.OnKeyDown)
	f:EnableMouse(true)

	local icon = f:CreateTexture()
	icon:SetPoint('LEFT', 22,0)
	icon:SetSize(40,40)

	f.Icon = icon
	return f
end

function Popup:New(input)
	local info = type(input) == 'table' and input or CopyTable(StaticPopupDialogs[input])
	local id = info.id or info.text or input

	if UnitIsDeadOrGhost('player') and info.whileDead == false then
		return info.OnCancel and info.OnCancel('dead')
	elseif InCinematic() and not info.interruptCinematic then
		return info.OnCancel and info.OnCancel('cinematic')
	elseif id and self:GetActive(id) then
		return info.OnCancel and info.OnCancel('duplicate')
	elseif #self.Active >= self.Max then
		return info.OnCancel and info.OnCancel('overflow')
	elseif info.exclusive then
		for i, f in ipairs(CopyTable(self.Active, true)) do
			f:Release('override')
		end
	elseif info.cancels then
		local f = self:GetActive(info.cancels)
		if f then f:Release('override') end
	end

	local f = self:Super(Popup):New(UIParent)
	f.id, f.edit, f.money, f.item, f.stackCount, f.sound = id, info.editBox, info.moneyInput or info.money, info.item, info.stackCount, info.close
	f.button1, f.button2, f.moneyInput, f.hideOnEscape, f.canAccept = info.button1, info.button2, info.moneyInput, f.hideOnEscape, info.CanAccept
	f.text = (info.text or '') .. (not f.moneyInput and f.money and ('|n'..GetMoneyString(f.money, true)) or '')

	f:SetBackdrop{template = 'DialogBorderDarkTemplate', padding = {top = 10, bottom = 10}}
	f:SetCall('OnAccept', info.OnAccept)
	f:SetCall('OnCancel', info.OnCancel)
	f:SetChildren(self.Populate)
	f:SetFrameStrata('DIALOG')
	f:Show()

	local icon = info.icon or (info.showAlert and 357854) or (info.showAlertGear and 357855)
	if icon and C_Texture.GetAtlasInfo(icon) then
		f.Icon:SetAtlas(icon)
	else
		f.Icon:SetTexture(icon)
	end

	PlaySound(info.open or SOUNDKIT.IG_MAINMENU_OPEN)
	tinsert(self.Active, f)
	self:Organize()
	return f
end

function Popup:Populate()
	if self.text then
		self:Add('Header', self.text, GameFontHighlightLeft):SetJustifyH('CENTER')
	end

	if self.item then
		self:AddItem(self.item, tonumber(self.stackCount))
	end

	if self.edit then
		self.textInput = self:Add('BoxEdit', nil, self.edit):SetWidth(240):SetKeys{centered = true, top = -6, left = -3, right = -3, bottom = -3}
															:SetCall('OnInput', function() self:Accept() end)
	end

	if self.moneyInput then
		self.moneyEdit = self:Add('MoneyEdit', tonumber(self.money) or 0):SetKeys{centered = true}
																		 :SetCall('OnInput', function() self:Accept() end)
	end

	if self.canAccept then
		if self.textInput then self.textInput:SetCall('OnText', function() self:UpdateAccepted() end) end
		if self.moneyEdit then self.moneyEdit:SetCall('OnText', function() self:UpdateAccepted() end) end
	end

	if self.button1 or self.button2 then
		local buttons = self:Add('Group', function(group)
			if self.button1 then
				self.accept = group:Add('RedButton', self.button1):SetSize(118, 20):SetCall('OnClick', function() self:Accept() end):SetKeys{right = 0}
				self:UpdateAccepted()
			end

			if self.button2 then
				group:Add('RedButton', self.button2):SetSize(118, 20):SetCall('OnClick', function() self:Release('closed') end).right = 0
			end
		end)

		buttons.centered, buttons.top = true, 2
		buttons:SetWidth(136 * ((self.button1 and 1 or 0) + (self.button2 and 1 or 0)))
		buttons:SetOrientation('HORIZONTAL')
	end
end

function Popup:AddItem(item, count)
	local id, _, _, _, texture = (GetItemInfoInstant or C_Item.GetItemInfoInstant)(item)
	local canvas = self:Add('Canvas', nil, 160, 40)
	canvas.centered = true
	canvas:Texture([[Interface\QuestFrame\UI-QuestItemNameFrame]], 29, -10, -9, -10)
	canvas:SetCall('OnEnter', function()
		local _, link, _, _, _, _, _, _, _, _, price = (GetItemInfo or C_Item.GetItemInfo)(item)
		if link then
			GameTooltip:SetOwner(canvas, 'ANCHOR_BOTTOMRIGHT')

			if (price or 0) > 0 and (count or 1) > 1 then
				GameTooltip:SetHyperlink(link, nil, nil, true)
				GameTooltip:AddLine(SELL_PRICE .. ': ' .. GetMoneyString(price * count, true), 1, 1, 1)
				GameTooltip:Show()
			else
				GameTooltip:SetHyperlink(link)
			end
		end
	end)

	local calls = canvas.calls
	local icon = canvas:Texture(texture or 134400, 0, 1, 123, 2)
	local label = canvas:Text(RETRIEVING_ITEM_INFO, 46, 0, GameFontHighlight, 112, 'LEFT')
	label:SetPoint('BOTTOMLEFT', canvas, 'BOTTOMLEFT', 46, 0)

	if count ~= nil then
		local stack = canvas:Text(tostring(count), nil, nil, NumberFontNormal, nil, 'RIGHT')
		stack:ClearAllPoints()
		stack:SetPoint('BOTTOMRIGHT', icon, 'BOTTOMRIGHT', -3, 2)
	end

	if id then
		Item:CreateFromItemID(id):ContinueOnItemLoad(function()
			local name, _, quality, _, _, _, _, _, _, texture = (GetItemInfo or C_Item.GetItemInfo)(item)
			if name and canvas.calls == calls then
				label:SetText(ITEM_QUALITY_COLORS[quality].hex .. name .. '|r')
				icon:SetTexture(texture)
			end
		end)
	end
end


--[[ Actions ]]--

function Popup:Accept()
	self.edit, self.money = self:GetInput()
	self:FireCalls('OnAccept', self.edit or self.money)
	self:Release()
end

function Popup:Release(reason)
	local _, i = self:GetActive(self)
	if i then
		tremove(self.Active, i)
		PlaySound(self.sound or SOUNDKIT.IG_MAINMENU_CLOSE)

		if reason then
			self:FireCalls('OnCancel', reason)
		end

		self:Super(Popup):Release()
		self:Organize()
		self:Hide()
	end
end

function Popup:UpdateAccepted()
	if self.accept then
		local text, money = self:GetInput()
		local enabled = not self.canAccept or self:canAccept(text or money)

		self.accept:SetEnabled(enabled)
	end
end

function Popup:GetInput()
	return self.textInput and self.textInput:GetText(),
	       self.moneyEdit and self.moneyEdit:GetCopper() or self.money
end


--[[ Events ]]--

function Popup:OnKeyDown(key)
	if self.hideOnEscape ~= false and GetBindingFromClick(key) == 'TOGGLEGAMEMENU' then
		self:SetPropagateKeyboardInput(false)
		return self:Release('closed')
	elseif self.editBox or self.moneyInput and key == 'ENTER' then
		self:SetPropagateKeyboardInput(false)
		return self:Accept()
	end

	self:SetPropagateKeyboardInput(true)
end

if old == 0 then
	hooksecurefunc('StaticPopupSpecial_Hide', function() Popup:Organize() end)
	hooksecurefunc('StaticPopup_OnHide', function() Popup:Organize() end)
	hooksecurefunc('StaticPopup_Show', function() Popup:Organize() end)
end


--[[ Properties ]]--

Popup.Active = Popup.Active or {}
Popup.Size, Popup.Max = 420, 6
