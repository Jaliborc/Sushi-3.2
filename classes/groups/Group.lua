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
local Group = Lib.Backdrop:NewSushi('Group', 3, 'Frame')
if not Group then return end


--[[ Construct ]]--

function Group:Construct()
	local f = self:Super(Group):Construct()
	f:SetScript('OnSizeChanged', f.OnSizeChanged)
	f:SetScript('OnHide', f.ReleaseChildren)
	f:SetScript('OnShow', f.UpdateChildren)
	f.Children = {}
	return f
end

function Group:New(parent, children, backdrop)
	local f = self:Super(Group):New(parent, backdrop)
	f:SetSize(self.Size, self.Size)
	f:SetChildren(children)
	return f
end

function Group:Reset()
	self:ReleaseChildren()
	self:Super(Group):Reset()
end


--[[ Events ]]--

function Group:OnSizeChanged()
	if self:CanLayout() then
		self:Layout()
	end
end


--[[ Children ]]--

function Group:SetChildren(call, force)
	self:SetCall('OnChildren', call)
	self:UpdateChildren(force)
end

function Group:UpdateChildren(force)
	if self:CanLayout() or force then
		self:ReleaseChildren()
		self:FireCalls('OnChildren')
		self:Layout()
	end
end

function Group:Add(object, ...)
	local kind = type(object)
	assert(kind == 'string' or kind == 'function' or kind == 'table', 'Bad argument #1 to `:Add` (string, function or frame expected)')

	if kind == 'string' then
		local class = Lib[object]
		assert(class, 'Sushi-3.3 class `' .. object .. '` was not found.')
		assert(type(class) == 'table', 'Sushi-3.3 class name `' .. object .. '` is a reserved keyword')
		object = class(self, ...)
	elseif kind == 'function' then
		object = object(self, ...)
	end

	if object.SetParent then
		object:SetParent(self:GetContent())
	end

	if object.SetCall then
		object:SetCall('OnUpdate', function() self:Update(); self:FireCalls('OnUpdate') end)
	end

	tinsert(self.Children, object)
	return object
end

function Group:AddBreak()
	tinsert(self.Children, self.Break)
end

function Group:ReleaseChildren()
	for i, child in self:IterateChildren() do
		if child.Release then
			child:Release()
		end
	end

	wipe(self.Children)
end

function Group:IterateChildren()
	return ipairs(self.Children)
end

function Group:NumChildren()
	return #self.Children
end

function Group:GetContent()
	return self
end


--[[ Layout ]]--

function Group:Layout(force)
	if self.layingOut then return end
	if self:CanLayout() or force then
		self.limit = self:GetLimit()
	else
		return
	end

	self.layingOut = true

	local resizing, wrap = self:GetResizing(), self:GetWrap()
	local w, h, x, y, count = 0, 0, 0, 0, 0

	local function breakLine()
		y = y + h
		w = max(w, x)
		h, x, count = 0, 0, 0
	end

	for i, child in self:IterateChildren() do
		if child.relativeWidth or child.relativeHeight then
			child:UpdateSize()
		end

		if child == self.Break then
			breakLine()
		elseif not child.absolute then
			local top, left = child.top or 0, child.left or 0
			local bottom, right = child.bottom or 0, child.right or 0
			local width, height = child:GetSize()

			if child.centered or child.centerX then
				left = (self:GetWidth() - width) / 2
			end

			if child.centerY then
				top = (self:GetHeight() - height) / 2
			end

			width, height = self:Orient(width + left + right, height + top + bottom)
			top, left = self:Orient(top, left)

			if (not wrap and self.limit and x + width > self.limit) or (wrap and count >= wrap) then
				breakLine()
			end

			local a,b = self:Orient(x + left, y + top)
			child:ClearAllPoints()
			child:SetPoint('TOPLEFT', a, -b)

			h = max(h, height)
			x = x + width
			count = count + 1
		end
	end

	x, y = self:Orient(max(x, w), y + h)
	local content = self:GetContent()
	if resizing == 'BOTH' or resizing == 'HORIZONTAL' or resizing == 'VERTICAL' then
		if resizing == 'VERTICAL' then
			x = max(x, self:GetWidth())
		elseif resizing == 'HORIZONTAL' then
			y = max(y, self:GetHeight())
		end

		local width, height = content:GetSize()
		if content == self then
			if self.relativeWidth then x = width end
			if self.relativeHeight then y = height end
		end

		if x ~= width or y ~= height then
			UIParent.SetSize(content, x, y)
			for _, child in self:IterateChildren() do
				if child.relativeWidth or child.relativeHeight then
					child:UpdateSize()
				end
			end
		end
	end
	self.layingOut = nil
end

function Group:CanLayout()
	return self:GetCalls('OnChildren') and self:IsVisible()
end


--[[ Flow ]]--

function Group:SetFlow(orientation, resizing, wrap)
	self.orientation, self.resizing, self.wrap = orientation, resizing, wrap
	self:Layout()
end

function Group:GetFlow()
	return self.orientation, self.resizing, self.wrap
end

function Group:GetLimit()
	local resizing = self:GetResizing()
	return resizing ~= 'BOTH' and resizing ~= self:GetOrientation() and self:Orient(self:GetSize())
end


--[[ Orientation ]]--

function Group:SetOrientation(orientation)
	self.orientation = orientation
	self:Layout()
end

function Group:GetOrientation()
	return self.orientation
end

function Group:Orient(a, b)
	if self:GetOrientation() == 'HORIZONTAL' then
		return a,b
	end
	return b,a
end


--[[ Resizing ]]--

function Group:SetResizing(resizing)
	self.resizing = resizing
	self:Layout()
end

function Group:GetResizing()
	return self.resizing
end


--[[ Wrapping ]]--

function Group:SetWrap(count)
	self.wrap = count
	self:Layout()
end

function Group:GetWrap()
	return self.wrap
end


--[[ Properties ]]--

Group.orientation, Group.resizing = 'VERTICAL', 'VERTICAL'
Group.Update = Group.UpdateChildren
Group.Break = {}
Group.Size = 200