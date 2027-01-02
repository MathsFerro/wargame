--!strict
-- Menu de Settings: a janela (ver SettingsWindow) e os ajustes que entram nas categorias dela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsChoice = require(script.Parent.SettingsChoice)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsPages = require(script.Parent.SettingsPages)
local SettingsSlider = require(script.Parent.SettingsSlider)
local SettingsWindow = require(script.Parent.SettingsWindow)

local menu = SettingsConfig.Menu

type State = {
	_screen: ScreenGui,
	_pages: SettingsPages.SettingsPages,
	_closeButton: TextButton,
	_resetButton: TextButton,
	_sliders: { SettingsSlider.SettingsSlider },
	_choices: { SettingsChoice.SettingsChoice },
	_connections: { RBXScriptConnection },
}

local SettingsMenu = {}
SettingsMenu.__index = SettingsMenu

export type SettingsMenu = typeof(setmetatable({} :: State, SettingsMenu))

function SettingsMenu.new(playerGui: Instance): SettingsMenu
	local screen = Instance.new("ScreenGui")
	screen.Name = "SettingsMenu"
	screen.ResetOnSpawn = false
	screen.DisplayOrder = menu.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	screen.Enabled = false
	screen.Parent = playerGui

	local window = SettingsWindow.create(screen)

	return setmetatable({
		_screen = screen,
		_pages = window.pages,
		_closeButton = window.closeButton,
		_resetButton = window.resetButton,
		_sliders = {} :: { SettingsSlider.SettingsSlider },
		_choices = {} :: { SettingsChoice.SettingsChoice },
		_connections = window.connections,
	}, SettingsMenu)
end

-- Os ajustes aparecem na ordem em que são criados, de qualquer tipo
local function getNextOrder(self: SettingsMenu): number
	return #self._sliders + #self._choices + 1
end

function SettingsMenu.addSlider(
	self: SettingsMenu,
	category: string,
	text: SettingsConfig.Text,
	field: SettingsConfig.Field
): SettingsSlider.SettingsSlider
	local list = self._pages:get(category)
	local slider = SettingsSlider.new(list, {
		text = text,
		field = field,
		order = getNextOrder(self),
	})
	-- Sem isso, arrastar o controle no toque também rola a lista
	slider:onDragChanged(function(isDragging)
		list.ScrollingEnabled = not isDragging
	end)
	table.insert(self._sliders, slider)

	return slider
end

function SettingsMenu.addChoice(
	self: SettingsMenu,
	category: string,
	text: SettingsConfig.Text,
	options: { string }
): SettingsChoice.SettingsChoice
	local order = getNextOrder(self)
	local choice = SettingsChoice.new(self._pages:getChoiceStrip(category, order), {
		text = text,
		options = options,
		order = order,
	})
	table.insert(self._choices, choice)

	return choice
end

function SettingsMenu.setOpen(self: SettingsMenu, isOpen: boolean)
	if not isOpen then
		-- Fechar no meio do arraste ainda salva o valor
		for _, slider in self._sliders do
			slider:stopDrag()
		end
	end
	self._screen.Enabled = isOpen
end

function SettingsMenu.onClosePressed(self: SettingsMenu, callback: () -> ())
	table.insert(
		self._connections,
		self._closeButton.Activated:Connect(function()
			callback()
		end)
	)
end

function SettingsMenu.onResetPressed(self: SettingsMenu, callback: () -> ())
	table.insert(
		self._connections,
		self._resetButton.Activated:Connect(function()
			callback()
		end)
	)
end

function SettingsMenu.Destroy(self: SettingsMenu)
	for _, slider in self._sliders do
		slider:Destroy()
	end
	table.clear(self._sliders)

	for _, choice in self._choices do
		choice:Destroy()
	end
	table.clear(self._choices)

	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return SettingsMenu
