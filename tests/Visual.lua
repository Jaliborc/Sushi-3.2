-- Feel free to use this file or copy and adapt any of these examples for your own addons!

if not WoWUnit or WoWUnit:HasGroup('Sushi-3.3') then return end

local Sushi = LibStub('Sushi-3.3')
local icons = 'Interface/Icons/'

-- OptionsGroup registers a page under Settings > AddOns.
local gallery = Sushi.OptionsGroup('Sushi-3.3')
gallery:SetTitle('Sushi-3.3  -  Widget gallery')
gallery:SetSubtitle('Try the controls here, then open the subcategories for more examples.')
gallery:SetFooter('Demo only. Changes last until you reload the UI.')


-- Buttons and feedback -------------------------------------------------------

-- Sushi widgets are frames. Create them with a parent and anchor them as usual.
local buttons = Sushi.Header(gallery, 'Buttons and popups', GameFontNormalLarge, true)
buttons:SetPoint('TOPLEFT', 12, -80)
buttons:SetPoint('TOPRIGHT', -12, -80)

local start = Sushi.RedButton(gallery, 'Start fishing')
start:SetPoint('TOPLEFT', buttons, 'BOTTOMLEFT', 0, -16)

local reset = Sushi.GrayButton(gallery, 'Reset catch')
reset:SetPoint('LEFT', start, 'RIGHT', 10, 0)

local help = Sushi.HelpButton(gallery)
help:SetPoint('LEFT', reset, 'RIGHT', 8, 0)
help:SetTooltip('HelpButton', 'Click to show or hide a Glowbox.')

local tip = Sushi.Glowbox(help, 'Start fishing adds a fish to your catch. Reset catch opens a confirmation popup.', 'LEFT', 24, 0)
help:SetCall('OnClick', function()
	tip:SetShown(not tip:IsShown())
end)

local count = 0
local catch = Sushi.OnyxButton(gallery, 'Fish caught: 0')
catch:SetPoint('TOPLEFT', start, 'BOTTOMLEFT', 0, -16)
catch:SetTooltip('OnyxButton', 'Click to toggle the gold focus border.')
catch:SetCall('OnClick', function(button)
	button:SetFocus(not button:IsFocused())
end)

local function setCatch(value)
	count = value
	catch:SetText('Fish caught: ' .. count)
end

start:SetCall('OnClick', function()
	setCatch(count + 1)
end)

reset:SetCall('OnClick', function()
	Sushi.Popup {
		text = 'Reset your catch of ' .. count .. ' fish?',
		icon = icons .. 'Trade_Fishing',
		button1 = RESET, button2 = CANCEL,
		OnAccept = function() setCatch(0) end,
	}
end)


-- Menus ----------------------------------------------------------------------

local menus = Sushi.Header(gallery, 'DropChoice and Dropdown', GameFontNormalLarge, true)
menus:SetPoint('TOPLEFT', buttons, 'BOTTOMLEFT', 0, -115)
menus:SetPoint('TOPRIGHT', buttons, 'BOTTOMRIGHT', 0, -115)

local port = Sushi.DropChoice(gallery, 'Home port', 'ratchet')
port:SetPoint('TOPLEFT', menus, 'BOTTOMLEFT', 0, -36)
port:AddChoices {
	{key = 'ratchet', text = 'Ratchet'},
	{key = 'bay', text = 'Booty Bay'},
	{key = 'harbor', text = 'Menethil Harbor'},
}

-- Each menu entry is a DropButton. Rebuild the menu with the current selection.
local quality = 'Rare'
local filter = Sushi.RedButton(gallery, 'Minimum quality: ' .. quality)
filter:SetPoint('LEFT', port, 'RIGHT', 24, 0)
filter:SetCall('OnClick', function(button)
	local menu = Sushi.Dropdown:Toggle(button)
	if menu then
		menu:SetPoint('TOPLEFT', button, 'BOTTOMLEFT', 0, -4)
		menu:SetChildren(function(group)
			group:Add('DropButton', {text = 'Minimum quality', isTitle = true})
			for _, name in ipairs({'Common', 'Uncommon', 'Rare', 'Epic'}) do
				group:Add('DropButton', {
					text = name, checked = name == quality,
					func = function()
						quality = name
						button:SetText('Minimum quality: ' .. name)
					end,
				})
			end
		end)
	end
end)


-- Inputs ---------------------------------------------------------------------

-- Groups rebuild their children on update. Keep the values outside the widgets.
local values = {
	name = 'The Wandering Koi', range = 12, budget = 1287530,
	volume = 65, color = CreateColor(.2, .94, .73),
	tracking = true, fishing = true, herbs = false,
}
local keys = {'M', 'SHIFT-M'}
local expanded, trackingOpen = true, true

local function save(key)
	return function(_, value)
		values[key] = value
	end
end

local inputs = Sushi.ScrollingOptions(gallery, 'Inputs')
inputs:SetChildren(function(panel)
	panel:Add('Header', 'Edit boxes', GameFontNormalLarge, true).top = 20
	panel:Add('BoxEdit', 'Boat name', values.name)
		:SetTooltip('BoxEdit', 'Press Enter to save your edit or Escape to cancel.')
		:SetCall('OnInput', save('name'))

	local range = panel:Add('DarkEdit', values.range, '%s yd')
	range:SetLabel('Casting range')
	range:SetTooltip('DarkEdit', 'Only the number is editable. The pattern adds the unit.')
	range:SetNumeric(true)
	range:SetKeys {left = 24, top = 18, bottom = 10}
	range:SetCall('OnInput', save('range'))

	panel:Add('Header', 'Bait budget')
	panel:Add('MoneyEdit', values.budget):SetKeys {left = 18}:SetCall('OnInput', save('budget'))

	panel:Add('Header', 'Sound and color', GameFontNormalLarge, true).top = 18
	panel:Add('Slider', 'Music volume', values.volume, 0, 100, 1, '%s%')
		:SetWidth(210):SetCall('OnInput', save('volume'))
	panel:Add('ColorPicker', 'Map pins', values.color):SetKeys {top = 12}:SetCall('OnInput', save('color'))

	local section = panel:Add('ExpandHeader', 'Minimap tracking')
	section:SetExpanded(expanded)
	section:SetCall('OnInput', function(_, open) expanded = open end)

	if expanded then
		local tracking = panel:Add('ExpandCheck', 'Gathering')
		tracking:SetChecked(values.tracking)
		tracking:SetExpanded(true, trackingOpen)
		tracking:SetCall('OnInput', save('tracking'))
		tracking:SetCall('OnExpand', function(_, open) trackingOpen = open end)

		if trackingOpen then
			local fish = panel:Add('IconCheck', icons .. 'Trade_Fishing', 'Fishing pools', 28, 28)
			fish.left = 48
			fish:SetChecked(values.fishing)
			fish:SetEnabled(values.tracking)
			fish:SetCall('OnInput', save('fishing'))

			local herbs = panel:Add('Check', 'Herbs')
			herbs.left = 48
			herbs:SetChecked(values.herbs)
			herbs:SetEnabled(values.tracking)
			herbs:SetCall('OnInput', save('herbs'))
		end
	end

	-- A custom binding only writes to our local table.
	panel:Add('Header', 'Keybinding', GameFontNormalLarge, true).top = 16
	panel:Add('Keybinding', {
		label = 'Open fishing map',
		get = function(slot) return keys[slot] end,
		set = function(slot, key) keys[slot] = key end,
	})
end)


-- Cards and Canvas -----------------------------------------------------------

-- Shape coordinates are insets from the left, top, right and bottom edges.
local function float(art)
	art:Circle(2, 60, 2, 2, .16, .72, .68)
	art:Circle(7, 63, 7, 5, .04, .2, .24)
	art:Rect(46, 8, 46, 56, nil, 1, .84, .55)
	art:Rect(46, 8, 46, 76, nil, 1, .32, .2)
	art:Circle(26, 28, 26, 24, 1, .36, .2)
	art:Rect(26, 46, 26, 42, nil, 1, .95, .8)
	art:Circle(37, 34, 49, 56, 1, .8, .6)
end

local function skill(art)
	art:Rect(0, 0, 0, 0, nil, .04, .12, .14)
	art:Rect(0, 0, 247, 0, nil, .28, .88, .72)
	art:Texture(icons .. 'Trade_Fishing', 18, 16, 188, 16)
	art:Text('Fishing', 80, 12, GameFontNormalLarge)
	art:Text('225 / 300', 80, 34, GameFontHighlight)
	art:Rect(80, 54, 16, 15, nil, .1, .25, .26)
	art:Rect(80, 54, 54, 15, nil, .24, .84, .68)
end

local schools = {
	{name = 'Frost', text = 'Slow your foes.', icon = 'Spell_Frost_FrostBolt02', checked = true},
	{name = 'Fire', text = 'Ignite your foes.', icon = 'Spell_Fire_FlameBolt'},
}

-- Find the sample texture next to this file, even when Sushi is embedded.
local folder = debugstack(1, 1, 0):gsub('\\', '/'):match('(Interface/AddOns/.-/)Visual%.lua')

local artwork = Sushi.ScrollingOptions(gallery, 'Cards and Canvas')
artwork:SetChildren(function(panel)
	panel:Add('Header', 'Canvas', GameFontNormalLarge, true).top = 20
	local row = panel:Add('Group')
	row:SetFlow('HORIZONTAL', 'BOTH')
	row:SetChildren(function(group)
		group:Add('Canvas', float, 96, 96).left = 12
		group:Add('Canvas', skill, 250, 76):SetKeys {left = 20, top = 10}
	end)

	if folder then
		panel:Add('Header', 'Animated Canvas', GameFontNormalLarge, true).top = 16
		panel:Add('Canvas', {
			flipbook = folder .. 'BouncingMaki.tga',
			columns = 4, rows = 4, fps = 16,
		}, 72, 72).left = 12
	end

	panel:Add('Header', 'Card', GameFontNormalLarge, true).top = 16
	panel:Add('Card', 'Hearthstone', 'Return to the inn you call home.', icons .. 'INV_Misc_Rune_01', 'HORIZONTAL')
		:SetCall('OnClick', function()
			Sushi.Popup {text = 'There is no place like home.', item = 6948, button1 = OKAY}
		end)

	panel:Add('Header', 'CardCheck', GameFontNormalLarge, true):SetKeys {top = 16, bottom = 16}
	local cards = panel:Add('Group')
	cards.left = 20
	cards:SetFlow('HORIZONTAL', 'BOTH')
	cards:SetBackdrop {template = 'TooltipBackdropTemplate', padding = {left = 6, top = 6, right = 6, bottom = 6}}
	cards:SetChildren(function(group)
		for _, school in ipairs(schools) do
			group:Add('CardCheck', school.name, school.text, icons .. school.icon, 'VERTICAL', school.checked)
				:SetCall('OnInput', function(_, checked) school.checked = checked end)
		end
	end)
end)


-- Scroll and FauxScroll ------------------------------------------------------

local zones = {'Moonglade', 'Winterspring', 'Felwood', 'Ashenvale', 'Darkshore', 'Desolace', 'Feralas', 'Tanaris'}
local favorites = {Moonglade = true, Felwood = true}

local lists = Sushi.OptionsGroup(gallery, 'Lists')
lists:SetSubtitle('Two views of the same favorites. Check a zone in either list.')

local function addZone(group, name)
	local check = group:Add('Check', name)
	check:SetChecked(favorites[name])
	check:SetCall('OnInput', function(_, checked)
		favorites[name] = checked
	end)
end

lists:SetChildren(function(panel)
	panel:Add('Header', 'Scroll  -  All rows are created together.', GameFontNormalLarge, true)
	local scroll = panel:Add('Scroll')
	scroll:SetKeys {left = 12, top = 10}
	scroll:SetSize(220, 136)
	scroll:SetChildren(function(group)
		for _, name in ipairs(zones) do
			addZone(group, name)
		end
	end)

	panel:Add('Header', 'FauxScroll  -  Only visible rows are created.', GameFontNormalLarge, true).top = 24
	local faux = panel:Add('FauxScroll', 4, 34)
	faux:SetKeys {left = 12, top = 10}
	faux:SetWidth(220)
	faux:SetChildren(function(group)
		group:SetNumEntries(#zones)
		for i = group:First(), group:Last() do
			addZone(group, zones[i])
		end
	end)
end)
