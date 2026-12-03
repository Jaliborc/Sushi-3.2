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

local Canvas = LibStub('Sushi-3.3').Tipped:NewSushi('Canvas', 1, 'Frame')
if not Canvas then return end


--[[ Construct ]]--

function Canvas:Construct()
	local f = self:Super(Canvas):Construct()
	f.Textures, f.Strings, f.Regions, f.Frames = {}, {}, {}, {}
	return f
end

function Canvas:New(parent, art, width,height)
	local f = self:Super(Canvas):New(parent)
	f:SetSize(width or height or self.Size, height or width or self.Size)
	f:SetArt(art)
	return f
end

function Canvas:Reset()
	self:Super(Canvas):Reset()
	self:Clear()
end


--[[ API ]]--

function Canvas:SetArt(art)
	local atlas = type(art) == 'string' and not self.TemplateInfo(art) and self.AtlasInfo(art)
	if atlas then
		self:SetSize(atlas.width, atlas.height)
	end

	self:Clear()
	self:Draw(art)
	self.art = art
end

function Canvas:GetArt()
	return self.art
end

function Canvas:SetDesaturation(amount)
	self.desaturation = amount
	for _, region in ipairs(self.Regions) do
		if region.SetDesaturation then
			region:SetDesaturation(amount)
		end
	end
end

function Canvas:GetDesaturation()
	return self.desaturation or 1
end

function Canvas:Clear()
	for _, frame in ipairs(self.Frames) do
		frame.__pool:Release(frame)
	end

	for i, region in ipairs(self.Regions) do
		region:Hide()
	end

	self.numTextures, self.numStrings, self.art = nil
	wipe(self.Regions); wipe(self.Frames)
end


--[[ Regions ]]--

function Canvas:Draw(source, ...)
	if type(source) == 'function' then
		return source(self, ...)
	elseif type(source) == 'string' then
		if self.TemplateInfo(source) then
			source = {template = source}
		elseif self.AtlasInfo(source) then
			return self:Atlas(source, ...)
		elseif self.TextureInfo(source) then
			return self:Texture(source, ...)
		else
			return self:Text(source, ...)
		end
	end

	if type(source) == 'table' then
		local padding = source.padding or Canvas.None
		local right, bottom = -(padding.right or 0), -(padding.bottom or 0)
		local left, top = -(padding.left or 0), -(padding.top or 0)
		local region

		if source.atlas or source.texture then
			local r,g,b,a = (source.color or HIGHLIGHT_FONT_COLOR):GetRGBA()
			return (source.atlas and self.Atlas or self.Texture)(self, source.atlas or source.texture, left,top, right,bottom, nil, r,g,b,a, nil, source.margin);
		else
			return self:Template(source.template or 'BackdropTemplate', left,top, right,bottom, source)
		end
	end
end

function Canvas:Rect(left,top, right,bottom, rotation, r,g,b,a)
	local texture = self:NewTexture()
	texture:SetColorTexture(self:SourceColor(r,g,b,a))

	return self:ApplyRegion(texture, left,top, right,bottom, rotation)
end

function Canvas:Circle(left,top, right,bottom, r,g,b,a)
	local region = self:Rect(left,top, right,bottom, nil,nil,nil, r,g,b,a)
	region:AddMaskTexture(region.Disk)
	return region
end

function Canvas:Texture(path, left,top, right,bottom, coords, margins, rotation, r,g,b,a)
	local m = margins or Canvas.None
	local region = self:NewTexture()
	region:SetTextureSliceMargins(m.left or 0, m.top or 0, m.right or 0, m.bottom or 0)
	region:SetTexture(path)

	return self:ApplyRegion(region, left,top, right,bottom, rotation, coords, r,g,b,a)
end

function Canvas:Atlas(name, left,top, right,bottom, r,g,b,a, rotation)
	local region = self:NewTexture()
	region:SetAtlas(name, true)

	return self:ApplyRegion(region, left,top, right,bottom, rotation, nil, r,g,b,a)
end

function Canvas:Text(text, x,y, font, width, justifyH,justifyV)
	local string = self:NewFontString()
	string:SetText(text or '')
	string:SetPoint('TOPLEFT', self, 'TOPLEFT', x or 0, -(y or 0))
	string:SetFontObject(font or GameFontNormal)
	string:SetJustifyH(justifyH or 'CENTER')
	string:SetJustifyV(justifyV or 'MIDDLE')
	string:SetWidth(width or self:GetStringWidth())
	string:Show()

	tinsert(self.Regions, string)
	return string
end

function Canvas:Template(name, left,top, right,bottom, options)
	local pool = self.Pools[name] or CreateFramePool('Frame', UIParent, name)
	local region = pool:Acquire()
	region:SetParent(self)
	region:SetFrameLevel(self:GetFrameLevel())
	region.__pool = pool

	if name == 'BackdropTemplate' then
		region:SetBackdrop(options)
		region:SetBackdropColor((options and options.color or HIGHLIGHT_FONT_COLOR):GetRGBA())
		region:SetBackdropBorderColor((options and options.edgeColor or HIGHLIGHT_FONT_COLOR):GetRGBA())
	end
	
	self.Pools[name] = pool
	self:AnchorRegion(region, left,top, right,bottom)
	tinsert(self.Frames, region)
	return region
end


--[[ Helpers ]]--

function Canvas:NewTexture()
	self.numTextures = (self.numTextures or 0) + 1
	local texture = self.Textures[self.numTextures]
	if not texture then
		texture = self:CreateTexture()
		texture.Disk = self:CreateMaskTexture()
		texture.Disk:SetTexture([[Interface\CharacterFrame\TempPortraitAlphaMask]])
		texture.Disk:SetAllPoints(texture)

		self.Textures[self.numTextures] = texture
	end

	texture:SetDesaturation(self:GetDesaturation())
	texture:RemoveMaskTexture(texture.Disk)
	texture:SetTextureSliceMargins(0,0,0,0)
	texture:SetTexCoord(0,1,0,1)
	return texture
end

function Canvas:NewFontString()
	self.numStrings = (self.numStrings or 0) + 1
	local string = self.Strings[self.numStrings]
	if not string then
		string = self:CreateFontString()
		self.Strings[self.numStrings] = string
	end

	return string
end

function Canvas:ApplyRegion(region, left,top, right,bottom, rotation, coords, r,g,b,a)
	region:SetDrawLayer('BACKGROUND', max(-8, min(#self.Regions-8, 7)))

	if region.SetRotation then
		region:SetRotation(rotation and math.rad(rotation) or 0)
	end

	if coords and region.SetTexCoord then
		region:SetTexCoord(coords[1] or coords.left or 0, coords[2] or coords.right or 1,
		                   coords[3] or coords.top or 0, coords[4] or coords.bottom or 1)
	end

	if region.SetVertexColor then
		region:SetVertexColor(self:SourceColor(r,g,b,a))
	end

	tinsert(self.Regions, region)
	self:AnchorRegion(region, left,top, right,bottom)
	return region
end

function Canvas:AnchorRegion(region, left,top, right,bottom)
	region:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', -(right or 0), bottom or 0)
	region:SetPoint('TOPLEFT', self, 'TOPLEFT', left or 0, -(top or 0))
	region:Show()
end

function Canvas:GetBackdropArea()
	local bg = self.Frames[1]
	return bg and (bg.NineSlice and bg.NineSlice.Center or bg.Bg or bg) or self
end

function Canvas:SourceColor(r,g,b,a)
	if type(r) == 'table' then
		return r[1] or r.r or 1, r[2] or r.g or 1, r[3] or r.b or 1, r[4] or r.a or 1
	end
	return r or 1, g or 1, b or 1, a or 1
end


--[[ Properties ]]--

Canvas.SetBackdrop, Canvas.GetBackdrop = Canvas.SetArt, Canvas.GetArt
Canvas.AtlasInfo = C_Texture and C_Texture.GetAtlasInfo or nop
Canvas.TemplateInfo = C_XMLUtil and C_XMLUtil.GetTemplateInfo or nop
Canvas.TextureInfo = C_UIFileAsset and C_UIFileAsset.IsKnownFile or nop
Canvas.Pools, Canvas.Size = {}, 37