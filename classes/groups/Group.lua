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
local Group = Lib.Canvas:NewSushi('Group', 1, 'Frame')
if not Group then return end


--[[ Construct ]]--

function Group:Construct()
	local f = self:Super(Group):Construct()
	f:SetScript('OnSizeChanged', f.OnSizeChanged)
	f:SetScript('OnHide', f.ReleaseChildren)
	f:SetScript('OnShow', f.UpdateChildren)
	f.Children, f.Metrics = {}, {}
	f.Content, f.Area = f,f
	return f
end

function Group:New(parent, children)
	local f = self:Super(Group):New(parent)
	f:SetSize(self.Size, self.Size)
	f:SetCall('OnResize', f.Layout)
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
		self:Layout(force)
	end
end

function Group:Add(object, ...)
	local kind = type(object)
	assert(kind == 'string' or kind == 'function' or kind == 'table', 'Bad argument #1 to `:Add` (string, function or frame expected)')

	if kind == 'string' then
		local class = Lib[object]
		assert(class, 'Sushi-3.3 class `' .. object .. '` was not found.')
		assert(type(class) == 'table', 'Sushi-3.3 class name `' .. object .. '` is a reserved keyword')
		object = class(self.Content, ...)
	elseif kind == 'function' then
		object = object(self.Content, ...)
	elseif object.SetParent then
		object:SetParent(self.Content)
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

	wipe(self.Metrics)
	wipe(self.Children)
end

function Group:IterateChildren()
	return ipairs(self.Children)
end

function Group:NumChildren()
	return #self.Children
end


--[[ Layout ]]--

function Group:Layout(force)
	if not self.layouting and (force or self:CanLayout()) then
		self.layouting = true
		local ok, err = pcall(self.LayoutChildren, self)
		self.layouting = nil
		if not ok then
			error(err, 0)
		end
	end
end

function Group:LayoutChildren()
	self.limit = self:GetLimit()

	local orientation, resizing, wrap = self:GetFlow()
	local setWidth = orientation == 'HORIZONTAL' and 'SetWidth' or 'SetHeight'
	local setHeight = orientation == 'HORIZONTAL' and 'SetHeight' or 'SetWidth'

	local areaWidth, areaHeight = self.Area:GetSize()
	local maxWidth, maxHeight = self:Orient(areaWidth, areaHeight)

	local separate = self.Content ~= self.Area
	local fixedHeight = separate or resizing == orientation or not resizing
	local fixedWidth = separate or resizing ~= 'BOTH' and resizing ~= orientation
	local allocateHeight = fixedHeight and not wrap and not self.limit

	local line, rowWidth, rowHeight = {}, 0, 0
	local totalWidth, totalHeight = 0, 0

	local function breakline(last)
		if #line == 0 then return end

		local heightForRow = last and totalHeight == 0 and fixedHeight and max(rowHeight, maxHeight) or rowHeight
		local rowX = 0

		for _, item in ipairs(line) do
			local child = item.child
			if item.fill then
				local _, before = self:Orient(child:GetSize())
				child[setHeight](child, max(item.minimum, heightForRow * item.fill - item.top - item.bottom))
				local _, after = self:Orient(child:GetSize())
				if before ~= after and child.FireCalls then
					child:FireCalls('OnResize')
				end
			end

			local width, height = child:GetSize()
			local w, h = self:Orient(width, height)
			local top = item.top + (item.center and (heightForRow - h) / 2 - item.bottom or 0)
			local x, y = self:Orient(rowX + item.left, totalHeight + top)

			child:ClearAllPoints()
			child:SetPoint('TOPLEFT', x, -y)

			rowX = rowX + w + item.left + item.right
			rowHeight = max(rowHeight, h + top + item.bottom)
			
			local metrics = self.Metrics[child]
			metrics.width, metrics.height = width, height
		end

		totalWidth, totalHeight = max(totalWidth, rowX), totalHeight + rowHeight
		rowWidth, rowHeight = 0, 0
		wipe(line)
	end

	for _, child in self:IterateChildren() do
		if child == self.Break then
			breakline(false)
		elseif not child.absolute then
			local left, top = self:Orient(child.left or 0, child.top or 0)
			local right, bottom = self:Orient(child.right or 0, child.bottom or 0)
			local widthFill, heightFill = self:Orient(child.width, child.height)
			local centerX, centerY = self:Orient(child.centered or child.centerX, child.centerY)
			local width, height = child:GetSize()

			local metrics = self.Metrics[child]
			if not metrics then
				metrics = {minWidth = width, minHeight = height}
				self.Metrics[child] = metrics
			else
				if width ~= metrics.width then
					metrics.minWidth = width
				end
				if height ~= metrics.height then
					metrics.minHeight = height
				end
			end
			local minWidth, minHeight = self:Orient(metrics.minWidth, metrics.minHeight)

			if child.CanLayout then
				local resizing = child:GetResizing()
				local sized = child.Content == child.Area
				local childFixedWidth, childFixedHeight = self:Orient(
					not sized or resizing == 'VERTICAL',
					not sized or resizing == 'HORIZONTAL')

				minWidth = widthFill and childFixedWidth and fixedWidth and 1 or minWidth
				minHeight = heightFill and childFixedHeight and allocateHeight and 1 or minHeight
			end

			if widthFill then
				child[setWidth](child, fixedWidth and max(minWidth, widthFill * maxWidth - left - right) or minWidth)
			end

			if heightFill and allocateHeight then
				child[setHeight](child, max(minHeight, heightFill * maxHeight - top - bottom))
			end

			local w, h = child:GetSize()
			if child.FireCalls and (widthFill or heightFill and allocateHeight) and (w ~= width or h ~= height) then
				child:FireCalls('OnResize')
				w, h = child:GetSize()
			end

			w, h = self:Orient(w, h)
			minHeight = heightFill and minHeight or h
			left = left + (centerX and (maxWidth - w) / 2 - right or 0)

			local occupiedWidth = w + left + right
			if (wrap and #line >= wrap) or (not wrap and self.limit and rowWidth + occupiedWidth > self.limit) then
				breakline(false)
			end

			tinsert(line, {
				minimum = minHeight, fill = heightFill, center = centerY,
				left = left, right = right,
				top = top, bottom = bottom,
				child = child,
			})

			rowWidth, rowHeight = rowWidth + occupiedWidth, max(rowHeight, minHeight + top + bottom)
		end
	end
	breakline(true)

	local width, height = self:Orient(totalWidth, totalHeight)
	if resizing == 'HORIZONTAL' then
		self.Content:SetSize(width, self.height and not separate and areaHeight or max(height, areaHeight))
	elseif resizing == 'VERTICAL' then
		self.Content:SetSize(self.width and not separate and areaWidth or max(width, areaWidth), height)
	elseif resizing == 'BOTH' then
		self.Content:SetSize(width, height)
	end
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
	return resizing ~= 'BOTH' and resizing ~= self:GetOrientation() and self:Orient(self.Area:GetSize())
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
