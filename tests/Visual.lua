if not WoWUnit or WoWUnit:HasGroup('Sushi-3.3') then return end

local Sushi = LibStub('Sushi-3.3')
local Panel = CreateFrame('Frame', nil, SettingsPanel)
Panel:Hide()

Settings.RegisterAddOnCategory(
	Settings.RegisterCanvasLayoutCategory(Panel, 'Sushi-3.3'))

-- Header
local title = Sushi.Header(Panel, 'Widget Examples', GameFontHighlightHuge, true)
title:SetPoint('TOPRIGHT', -17, -22)
title:SetPoint('TOPLEFT', 7, -22)

-- Buttons
local helpButton = Sushi.HelpButton(Panel)
helpButton:SetTip('Help', 'An help button.')
helpButton:SetPoint('TOPLEFT', 10, -66)
helpButton:SetText('Hello')

local redButton = Sushi.RedButton(Panel, 'Red Button')
redButton:SetPoint('LEFT', helpButton, 'RIGHT', 5, 0)
redButton:SetCall('OnClick', function()
	Sushi.Popup {text = 'This Popup has an alert and an item.', item = 12784, button1 = OKAY, whileDead = 1, showAlert = 1, exclusive = 1}
	Sushi.Popup {
		id = 'Unit Test', text = 'This has money.', button1 = OKAY, button2 = CANCEL, whileDead = 1,
		moneyInput = 123456,
		OnAccept = function(_, value)
			print('Money popup accepted ' .. value .. ' copper')
		end
	}
end)

local grayButton = Sushi.GrayButton(Panel, 'Gray Button')
grayButton:SetPoint('LEFT', redButton, 'RIGHT', 5, 0)

-- Checks
local check = Sushi.Check(Panel, 'Check Button')
check:SetPoint('LEFT', grayButton, 'RIGHT', 5, 0)

local check2 = Sushi.Check(Panel)
check2:SetText('A really long disabled button')
check2:SetPoint('TOPLEFT', 10, -92)
check2:SetEnabled(false)
check2:SetChecked(true)

local color = Sushi.ColorPicker(Panel, 'Color Picker', CreateColor(1,0,0, 1))
color:SetPoint('TOPLEFT', check, 'BOTTOMLEFT', 0, -5)

local expand = Sushi.ExpandCheck(Panel, 'Expand Check')
expand:SetPoint('LEFT', check, 'RIGHT', 5, 0)

local icon = Sushi.IconCheck(Panel, 'Interface/Icons/ability_bullrush', 'Icon Check')
icon:SetPoint('TOPLEFT', color, 'TOPRIGHT', 5, 0)

-- Edits
local boxEdit = Sushi.BoxEdit(Panel, 'Box Edit', 'Some user text')
boxEdit:SetPoint('TOPLEFT', 20, -131)
boxEdit:SetCall('OnInput', function(boxEdit, value)
	print('Box edit changed value to ' .. value)
end)

local dark = Sushi.DarkEdit(Panel, 'More user text')
dark:SetPoint('LEFT', boxEdit, 'RIGHT', 10, 2)
dark:SetLabel('Dark Edits')

local dark2 = Sushi.DarkEdit(Panel, 5, '%s%')
dark2:SetPoint('LEFT', dark, 'RIGHT')

local dark3 = Sushi.DarkEdit(Panel, 3, '-%s')
dark3:SetPoint('LEFT', dark2, 'RIGHT', 15, 0)

local dark4 = Sushi.DarkEdit(Panel, 20, '[%s]')
dark4:SetPoint('LEFT', dark3, 'RIGHT', 5, 0)
dark4:SetEnabled(false)

-- Inputs
local slider = Sushi.Slider(Panel, 'Slider', 30)
slider:SetPoint('TOPLEFT', 20, -186)
slider:SetRange(0, 100, 'None')

local choice = Sushi.DropChoice(Panel, 'Dropdown Choice', 2)
choice:AddChoices{ {key = 1, text = 'Hi'}, {key = 2, text = 'Hey'}, {key = 3, text = 'Hello'} }
choice:SetPoint('TOPLEFT', slider, 'TOPRIGHT', 10, -2)

-- Groups
local group = Sushi.Group(Panel)
group:SetPoint('TOPLEFT', 20, -231)
group:SetChildren(function()
	for i = 1, 12 do
		group:Add('HelpButton').left = 0
		group:Add('HelpButton').left = 0
		group:AddBreak()
	end
end)

local expand2 = Sushi.ExpandHeader(group, 'Expandable Header')
expand2:SetPoint('TOPLEFT', group, 'BOTTOMLEFT', 0, -5)
expand2:SetChecked(true)

local header1 = Sushi.Header(group, 'This is a parent-resized header')
header1:SetPoint('TOPLEFT', expand2, 'BOTTOMLEFT', 0, -5)

local header2 = Sushi.Header(group, 'This is not')
header2:SetPoint('TOPLEFT', header1, 'BOTTOMLEFT', 0, -5)
header2:SetWidth(100)

local scroller = Sushi.Scroll(Panel)
scroller:SetSize(160, 220)
scroller:SetPoint('TOPLEFT', group, 'TOPRIGHT', 15, 0)
scroller:SetChildren(function(scroll)
	for i = 1, 12 do
		scroll:Add('RedButton', 'Scroll entry #' .. tostring(i))
	end
end)

local scrollerShort = Sushi.Scroll(Panel)
scrollerShort:SetSize(160, 60)
scrollerShort:SetPoint('TOPLEFT', group, 'TOPRIGHT', 15, -230)
scrollerShort:SetChildren(function(scroll)
	scroll:Add('RedButton', 'Fits, so no bar')
end)

local faux = Sushi.FauxScroll(Panel, 3, 27)
faux:SetPoint('TOPLEFT', scroller, 'TOPRIGHT', 5, 0)
faux:SetChildren(function()
	faux:SetNumEntries(5)

	for i = faux:First(), faux:Last() do
		faux:Add('RedButton', 'Faux scroll entry #' .. tostring(i))
	end
end)

Sushi.Glowbox(header2, 'This is a glow box.', 'TOP', 0,-30)


-- Options Panels
local demoKeys = {'CTRL-SHIFT-F10'}
local cwd = debugstack(1, 1, 0):gsub('\\', '/'):match('(Interface/AddOns/[^%]]-/)Visual%.lua')

local options = Sushi.OptionsGroup(Panel, 'Options Group')
options:SetSubtitle('Parented to an existing frame if you wish. Remove parent to create your own category.')
options:SetChildren(function(group)
	group:Add('RedButton', 'Say Hello')
	group:Add('Check', 'A demo check')

	local choice = group:Add('DropChoice', 'A demo choice', 1)
	choice:AddChoices{ {key = 1, text = 'First'}, {key = 2, text = 'Second'}, {key = 3, text = 'Third'} }
	choice:SetCall('OnInput', function(choice, key)
		print('Demo choice is now ' .. tostring(key))
	end)

	local slider = group:Add('Slider', 'A demo slider', 30)
	slider:SetRange(0, 100, 'None')
	slider:SetCall('OnInput', function(slider, value)
		print('Demo slider is now ' .. tostring(value))
	end)

	group:Add('Header', 'Canvas', GameFontHighlight, true):SetKeys {top = 20, bottom = 8}
	group:Add('Canvas', {
		flipbook = cwd .. 'BouncingMaki.tga',
		columns = 4, rows = 4, fps = 16,
	}, 64, 64):SetKeys {left = 10}


	group:Add('Header', 'Keybindings', GameFontHighlight, true):SetKeys {top = 20, bottom = 8}
	group:Add('Keybinding', 'TOGGLESHEATH')
	group:Add('Keybinding', {
		label = 'Custom demo binding',
		get = function(slot)
			return demoKeys[slot]
		end,
		set = function(slot, key)
			demoKeys[slot] = key
		end,
	})
end)

local cards = {
	{'Salmon Nigiri', 'Fresh salmon over rice.', function(art)
		art:SetSize(74, 64)
		art:Rect(20, 27, 20, 15, nil, .95, .94, .84)
		art:Circle(9, 27, 43, 15, .95, .94, .84)
		art:Circle(43, 27, 9, 15, .95, .94, .84)
		art:Rect(13, 19, 13, 29, nil, 1, .56, .36)

		for i = 0, 3 do
			art:Rect(19 + i * 10, 19, 53 - i * 10, 29, -25, 1, .86, .7)
		end
	end, true},
	{'Eel Maki', 'Conger eel and cucumber wrapped in nori.', function(art)
		art:SetSize(74, 64)
		art:Circle(12, 7, 12, 7, .24, .42, .31)
		art:Circle(17, 12, 17, 12, .95, .94, .84)
		art:Rect(28, 23, 28, 23, 15, .85, .28, .36)
		art:Rect(38, 27, 29, 25, 15, .62, .86, .42)
	end},
	{'Tamago Nigiri', 'Sweet Japanese omelette.', function(art)
		art:SetSize(74, 64)
		art:Rect(20, 27, 20, 15, nil, .95, .94, .84)
		art:Circle(9, 27, 43, 15, .95, .94, .84)
		art:Circle(43, 27, 9, 15, .95, .94, .84)
		art:Rect(13, 19, 13, 27, nil, 1, .83, .28)
		art:Rect(13, 23, 13, 39, nil, 1, .95, .55)
		art:Rect(32, 19, 32, 15, nil, .24, .42, .31)
	end},
}

Sushi.ScrollingOptions(Panel, 'Scrolling Options'):SetChildren(function(group)
	group:Add('Header', 'Header with GameFontNormalLarge', 'GameFontNormalLarge'):SetKeys {top = 30, bottom = 20}
	group:Add('RedButton', 'Say Hello')
	group:Add('Check', 'A demo check')

	local choice = group:Add('DropChoice', 'A demo choice', 1)
	choice:AddChoices{ {key = 1, text = 'First'}, {key = 2, text = 'Second'}, {key = 3, text = 'Third'} }
	choice:SetCall('OnInput', function(choice, key)
		print('Demo choice is now ' .. tostring(key))
	end)

	local slider = group:Add('Slider', 'A demo slider', 30)
	slider:SetRange(0, 100, 'None')
	slider:SetCall('OnInput', function(slider, value)
		print('Demo slider is now ' .. tostring(value))
	end)

	group:Add('Header', 'Horizontal Cards', 'GameFontNormalLarge'):SetKeys {top = 30, bottom = 20}
	
	for i, card in ipairs(cards) do
		group:Add('Card', card[1], card[2], card[3], 'HORIZONTAL')
	end

	group:Add('Header', 'Vertical Card Checks', 'GameFontNormalLarge'):SetKeys {top = 30, bottom = 20}
	
	local set = group:Add('Group')
	set:SetKeys {left = 10, bottom = 20}
	set:SetBackdrop {atlas='options_frame_child', padding={top=3,bottom=3,right=3,left=3}}
	set:SetFlow('HORIZONTAL', 'BOTH')
	set:SetChildren(function(set)
		for i, card in ipairs(cards) do
			set:Add('CardCheck', card[1], card[2], card[3], 'VERTICAL', card[4])
				:SetCall('OnInput', function(_, value)
					card[4] = value
				end)
		end
	end)
end)
