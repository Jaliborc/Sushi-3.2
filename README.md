![](https://cdn.jsdelivr.net/gh/Jaliborc/Sushi-3.2@web/preview/3.3/fishing-guide-westfall.webp)
[![News](http://img.shields.io/badge/news-patreon-ff424d)](https://www.patreon.com/jaliborc)
[![Donate](http://img.shields.io/badge/donate-paypal-0079C1)](https://www.paypal.me/jaliborc)
[![Community](http://img.shields.io/badge/community-discord-5865F2)](https://bit.ly/discord-jaliborc)

# Sushi-3.3 :sushi:
Sushi brings a React-like, declarative approach to building World of Warcraft interfaces. You describe which widgets to show based on your addon's current state. Whenever a [Group](https://jaliborc.github.io/Sushi-3.2/#Group) updates, Sushi creates, recycles and positions those widgets for you.

**[Explore the Sushi documentation](https://jaliborc.github.io/Sushi-3.2/)** to see the widgets in game, browse the class hierarchy, and find methods, callbacks and Lua examples.

:bulb: Requires [LibStub](https://www.wowace.com/projects/libstub) and [Poncho-2.0](https://github.com/jaliborc/poncho-2.0).

## Getting Started
As an example, the [Choice](https://jaliborc.github.io/Sushi-3.2/#DropChoice) widget lets the player choose one option from a list. Here's the home port selector from the fishing journal above:

```lua
local Sushi = LibStub('Sushi-3.3')
local port = Sushi.Choice(UIParent, 'Home port', 'ratchet')
port:SetPoint('LEFT')
port:AddChoices {
	{key = 'ratchet', text = 'Ratchet'},
	{key = 'bay', text = 'Booty Bay'},
	{key = 'harbor', text = 'Menethil Harbor'},
}

port:SetCall('OnInput', function(self, key)
	print('Home port:', self:GetText())
	print('Selected key:', key)
end)
```

The third argument, `'ratchet'`, selects the initial port. When the player chooses **Booty Bay**, the dropdown displays that name and passes `'bay'` to `OnInput`. You can store the key in your addon settings even if you translate the display text.

Use `SetCall` to register a callback; you can register several callbacks for the same event.  Lower-case properties (e.g. `.left = 5`) are safe to set: when you're done with a frame, calling `port:Release()` wipes those properties along with its callbacks and returns the widget to a shared pool for reuse.

## Building a Settings Panel
[Group](https://jaliborc.github.io/Sushi-3.2/#Group) is a powerfull class that automatically manages and arranges different frames.  
[ScrollingOptions](https://jaliborc.github.io/Sushi-3.2/#ScrollingOptions) is a  variant of `Group` that registers itself as a page under **Settings → AddOns** and displays a scrollbar when its controls no longer fit:

```lua
local Sushi = LibStub('Sushi-3.3')
local trackPools = true

Sushi.ScrollingOptions('Fishing Journal'):SetChildren(function(panel)
	local check = panel:Add('Check', 'Track fishing pools')
	check:SetCall('OnInput', function(_, checked) trackPools = checked end)
	check:SetChecked(trackPools)
end)
```

Each time Sushi renders the panel, it runs the function you passed to `SetChildren`. Here, `panel:Add` places a checkbox and `SetChecked` sets its state from `trackPools`. When the player toggles the checkbox, `OnInput` updates `trackPools` so the next time the panel opens, it remembers their choice.

You don't need to worry about positioning or managing frame states.

![](https://cdn.jsdelivr.net/gh/Jaliborc/Sushi-3.2@web/preview/3.3/dungeon-companion-westfall.webp)

## :warning: Reminder

If you use Sushi in your addon, please list it as a dependency on CurseForge. It's a big help! :+1:


