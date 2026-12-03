local Onyx = LibStub('Sushi-3.3').TextedClickable:NewSushi('OnyxButton', 1, 'Button')
if not Onyx then return end


--[[ Construct ]]--

function Onyx:Construct()
	local b = self:Super(Onyx):Construct()
	local text = b:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
	text:SetPoint('LEFT', 10, 0)
	text:SetPoint('RIGHT', -10, 0)
	text:SetJustifyH('CENTER')

	b.Focus = b:CreateLayer('BORDER', 0.638671875, 0.76953125, 0.830078125, true)
	b:SetNormalTexture(b:CreateLayer('BACKGROUND', 0.587890625, 0.873046875, 0.927734375))
	b:SetPushedTexture(b:CreateLayer('BACKGROUND', 0.587890625, 0.9296875, 0.984375))
	b:SetHighlightTexture(b:CreateLayer('HIGHLIGHT', 0.638671875, 0.70703125, 0.767578125, true), 'ADD')
	b:SetPushedTextOffset(-1, -1)
	b:SetFontString(text)
	b:SetHeight(30)

	return b
end

function Onyx:CreateLayer(layer, right, top, bottom, glow)
	local texture = self:CreateTexture(nil, layer)
	texture:SetTexture('Interface/PVPFrame/PvPMegaQueue')
	texture:SetTexCoord(0.001953125, right, top, bottom)
	texture:SetTextureSliceMargins(12, 12, 12, 12)

	if glow then
		texture:SetBlendMode('ADD')
		texture:SetPoint('TOPLEFT', 1.5, -2.7)
		texture:SetPoint('BOTTOMRIGHT', -1.5, 2.7)
	else
		texture:SetAllPoints()
	end

	return texture
end

function Onyx:New(parent, text, focused)
	local b = self:Super(Onyx):New(parent, text)
	b:SetFocus(focused)
	return b
end


--[[ API ]]--

function Onyx:SetFocus(focused)
	self.Focus:SetShown(focused)
end

function Onyx:IsFocused()
	return self.Focus:IsShown()
end


--[[ Properties ]]--

Onyx.top, Onyx.bottom, Onyx.left, Onyx.right = 2,2,2,2
Onyx.MinWidth, Onyx.WidthOff = 170, 20
Onyx.NormalFont = 'GameFontHighlight'