local Header = LibStub('Sushi-3.3').Clickable:NewSushi('ExpandHeader', 1, 'Button', 'SettingsExpandableSectionTemplate')
if not Header then return end


--[[ Construct ]]--

function Header:Bind(b)
	return setmetatable(b.Button, self)
end

function Header:Construct()
	local b = self:Super(Header):Construct()
	b:SetFontString(b.Text)
	return b
end

function Header:New(parent, text, font)
	local b = self:Super(Header):New(parent)
	b:SetNormalFontObject(font or GameFontNormal)
	b:SetJustifyH('LEFT')
	b:SetWidth(200)
	b:SetText(text)
	return b
end

function Header:OnClick(mouse)
	self:SetChecked(not self:GetChecked())
	self:Super(Header):OnClick(mouse)
end


--[[ API ]]--

function Header:SetChecked(checked)
	self.Right:SetAtlas(checked and 'Options_ListExpand_Right_Expanded' or 'Options_ListExpand_Right', true)
end

function Header:GetChecked()
	return self.Right:GetAtlas() == 'Options_ListExpand_Right_Expanded'
end

function Header:SetJustifyH(justify)
	self:GetFontString():SetJustifyH(justify)
end

function Header:GetJustifyH()
	return self:GetFontString():GetJustifyH()
end


--[[ Properties ]]--

Header.width = 1.0
Header.left, Header.right, Header.bottom = 8, 16, 5
Header.SetValue, Header.GetValue = Header.SetChecked, Header.GetChecked
Header.SetExpanded, Header.IsExpanded = Header.SetChecked, Header.GetChecked