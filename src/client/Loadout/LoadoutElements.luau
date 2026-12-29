--!strict
-- Peças visuais próprias da tela de loadout, sobre as do menu de Settings.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local LoadoutElements = {}

-- Botão sem texto, no estilo dos cartões do menu
function LoadoutElements.createCardButton(name: string, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.BackgroundColor3 = ui.CardColor
	button.BorderSizePixel = 0
	button.Text = ""
	button.Parent = parent
	SettingsElements.addCorner(button)

	return button
end

return table.freeze(LoadoutElements)
