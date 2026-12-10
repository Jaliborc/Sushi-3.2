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

local Keybinding = LibStub('Sushi-3.3').Labeled:NewSushi('Keybinding', 3, 'Frame', 'KeyBindingFrameBindingTemplate', true)
if not Keybinding then return end


--[[ Construct ]]--

function Keybinding:Construct()
	local f = self:Super(Keybinding):Construct()
	f.DefaultWidth, f.DefaultHeight = f:GetSize()
	f.ReparentBindingsToInputBlocker = nop
	f.ReleaseBindings = f.Release
	f.Release, f.OnEnter, f.OnLeave = nil

	f:SetScript('OnEvent', f.OnBindingEvent)
	f:SetScript('OnShow', f.OnBindingShow)
	f:SetScript('OnHide', f.OnBindingHide)
	f:SetScript('OnKeyDown', f.OnBindingInput)
	f:SetScript('OnGamePadButtonDown', f.OnBindingInput)

	for _, button in ipairs(f.Buttons) do
		button:SetScript('OnMouseWheel', function(_, delta)
			f:OnBindingInput(delta > 0 and 'MOUSEWHEELUP' or 'MOUSEWHEELDOWN')
		end)
	end

	f:SetCaptureSlot(nil)
	return f
end

function Keybinding:New(parent, action)
	local f
	if type(action) == 'table' then
		assert(type(action.label) == 'string' and type(action.get) == 'function' and type(action.set) == 'function',
			'Custom keybindings require label, get(slot), and set(slot, key)')

		f = self:Super(Keybinding):New(parent, action.label)
		f:InitCustom(action)
	else
		local index = assert(C_KeyBindings.GetBindingIndex(action), 'Unknown binding action: ' .. action)
		f = self:Super(Keybinding):New(parent)
		f:Init(CreateKeybindingEntryInitializer(index))
		f.action = action
	end
	if not f.CustomButton then
		for _, button in ipairs(f.Buttons) do
			button:SetScript('OnClick', function(...) f:OnBindingClick(...) end)
		end
	end

	f:UpdateFont()
	f:Show()
	return f
end

function Keybinding:Reset()
	self:Hide()
	if self.initializer then
		self:ReleaseBindings()
	end
	self:SetSize(self.DefaultWidth, self.DefaultHeight)
	self.Highlight:Hide()

	if self.highlightHandle then
		self.highlightHandle:Unregister()
	end

	local handles = self.cbrHandles -- template container we must save
	self:Super(Keybinding):Reset()
	self.cbrHandles = handles
end


--[[ Events ]]--

function Keybinding:OnEnter()
	if self.initializer then
		KeyBindingFrameBindingTemplateMixin.OnEnter(self)
	end
	self:Super(Keybinding):OnEnter()
end

function Keybinding:OnLeave()
	KeyBindingFrameBindingTemplateMixin.OnLeave(self)
	self:Super(Keybinding):OnLeave()
end

function Keybinding:OnBindingEvent(event)
	if event == 'UPDATE_BINDINGS' then
		self:RefreshBindings()
	end
end

function Keybinding:OnBindingShow()
	KeyBindingFrameBindingTemplateMixin.OnShow(self)
	self:RefreshBindings()
end

function Keybinding:OnBindingHide()
	KeyBindingFrameBindingTemplateMixin.OnHide(self)
	if self.captureSlot then
		Keybinding.StopCapture()
	end
end

function Keybinding:OnBindingInput(input)
	local slot = self.captureSlot
	if not slot then return end

	if input == 'ESCAPE' then
		return Keybinding.StopCapture()
	end

	local key = GetConvertedKeyOrButton(input)
	if not IsKeyPressIgnoredForBinding(key)
		and not (key:match('^PAD') and (key == GetCVar('GamePadEmulateAlt')
			or key == GetCVar('GamePadEmulateCtrl') or key == GetCVar('GamePadEmulateShift'))) then
		self:ApplyBinding(slot, CreateKeyChordStringUsingMetaKeyState(key))
	end
end

function Keybinding:OnBindingClick(button, mouseButton)
	local slot = button.SlotIndex
	if mouseButton == 'LeftButton' then
		local wasSelected = self.captureSlot == slot
		Keybinding.StopCapture()

		if not wasSelected then
			KeybindListener:StopListening()
			Keybinding.ActiveRow = self
			self:SetCaptureSlot(slot)
		end
	elseif mouseButton == 'RightButton' then
		self:ApplyBinding(slot, nil)
	else
		self:OnBindingInput(mouseButton)
	end
end


--[[ API ]]--

function Keybinding:SetCaptureSlot(slot)
	local capturing = slot ~= nil
	self.captureSlot = slot
	self:EnableKeyboard(capturing)
	self:EnableGamePadButton(capturing)

	for _, button in ipairs(self.Buttons) do
		button:EnableMouseWheel(capturing)
		button:SetSelected(button.SlotIndex == slot)
	end
end

function Keybinding:SetEnabled(enabled)
	self:UpdateFont()
	self.Button1:SetEnabled(enabled)
	self.Button2:SetEnabled(enabled and not self.CustomButton)

	if self.CustomButton then
		self.CustomButton:SetEnabled(enabled)
	end
	if not enabled and self.captureSlot then
		Keybinding.StopCapture()
	end
end

function Keybinding:IsEnabled()
	return self.Button1:IsEnabled()
end


--[[ Utils ]]--

function Keybinding:InitCustom(binding)
	if self.NewFeature then
		self.NewFeature:Hide()
	end
	if self.ModifierWarning then
		self.ModifierWarning:Hide()
	end

	for _, button in ipairs(self.Buttons) do
		button:Show()
		button:Enable()
		button:SetCustomTooltipAnchoring(button, 'ANCHOR_RIGHT', 0, 0)
		button:SetTooltipFunc(function()
			local key = binding.get(button.SlotIndex)
			if key then
				Settings.InitTooltip(KEY_BINDING_NAME_AND_KEY:format(self:GetLabel(), GetBindingText(key)), KEY_BINDING_TOOLTIP)
			end
		end)
	end

	self.customBinding = binding
	self.Label:SetPoint('LEFT', 37, 0)
	self:RefreshBindings()
end

function Keybinding:ApplyBinding(slot, key)
	Keybinding.StopCapture()

	local binding = self.customBinding
	if binding then
		binding.set(slot, key)
		if self.customBinding == binding then
			self:RefreshBindings()
		end
	else
		local action = self.action
		local context = C_KeyBindings.GetBindingContextForAction and C_KeyBindings.GetBindingContextForAction(action)
		local first, second = GetBindingKey(action, nil, context)
		local old = select(slot, first, second)
		if old == key then return end
		if key and not SetBinding(key, action, context) then return end
		if old then
			SetBinding(old, nil, context)
		end
		-- WoW appends newly bound keys. Move the secondary key behind the new primary.
		if slot == 1 and key and second and second ~= key then
			SetBinding(second, nil, context)
			SetBinding(second, action, context)
		end
		SaveBindings(GetCurrentBindingSet())
		self:RefreshBindings()
	end
end

function Keybinding:RefreshBindings()
	local binding = self.customBinding
	if binding then
		for _, button in ipairs(self.Buttons) do
			BindingButtonTemplate_SetupBindingButton(binding.get(button.SlotIndex), button)
		end
	elseif self.initializer then
		self:RenewBindings()
	end
end

function Keybinding.StopCapture()
	local row = Keybinding.ActiveRow
	if row then
		Keybinding.ActiveRow = nil
		row:SetCaptureSlot(nil)
	end
end


--[[ Properties ]]--

Keybinding.LabelFont = 'GameFontHighlight'
Keybinding.left = -16
