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

local Callable = LibStub('Sushi-3.3').Base:NewSushi('Callable', 2)
if not Callable then return end

function Callable:New(...)
	local f = self:Super(Callable):New(...)
	f.calls = {}
	return f
end

function Callable:Reset()
	self:FireCalls('OnReset')
	self:Super(Callable):Reset()
	self:SetScale(1)
	self:SetAlpha(1)

	for k, v in pairs(self) do
		if type(k) == 'string' and k:sub(1, 1):find('%l') then
			self[k] = nil
		end
	end
end

function Callable:SetKeys(args)
	MergeTable(self, args)
end

function Callable:SetCall(event, method)
	self.calls[event] = self.calls[event] or {}
	tinsert(self.calls[event], method)
end

function Callable:GetCalls(event)
	return self.calls and self.calls[event]
end

function Callable:FireCalls(event, ...)
	local call = self:GetCalls(event)
	if call then
		for i, method in ipairs(call) do
			method(self, ...)
		end
	end
end


function Callable:SetRelativeWidth(width)
	self.relativeWidth = width
	self:UpdateSize()
end

function Callable:SetRelativeHeight(height)
	self.relativeHeight = height
	self:UpdateSize()
end

function Callable:SetRelativeSize(width, height)
	self.relativeWidth, self.relativeHeight = width, height
	self:UpdateSize()
end

function Callable:SetWidth(width)
	self:Super(Callable):SetWidth(width)
	self.relativeWidth = nil
end

function Callable:SetHeight(height)
	self:Super(Callable):SetHeight(height)
	self.relativeHeight = nil
end

function Callable:SetSize(width, height)
	self:Super(Callable):SetSize(width, height)
	self.relativeWidth, self.relativeHeight = nil, nil
end

function Callable:ResolveWidth(parent)
	return max(0, parent:GetWidth() * self.relativeWidth - (self.left or 0) - (self.right or 0))
end

function Callable:UpdateSize()
	local width, height = self.relativeWidth, self.relativeHeight
	if not (width or height) then return end

	local parent = self:GetParent()
	if not parent then return end

	if width then
		local value = self:ResolveWidth(parent)
		if self:GetWidth() ~= value then
			self:SetWidth(value)
			self.relativeWidth = width
		end
	end

	if height then
		local value = max(0, parent:GetHeight() * height - (self.top or 0) - (self.bottom or 0))
		if self:GetHeight() ~= value then
			self:SetHeight(value)
			self.relativeHeight = height
		end
	end
end
