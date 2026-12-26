--!strict
-- Dicas de teclas na borda direita, para quem joga com mouse e teclado. Medidas em pixels.

local LoadoutConfig = require(script.Parent.LoadoutConfig)
local MovementConfig = require(script.Parent.MovementConfig)
local SettingsConfig = require(script.Parent.SettingsConfig)

export type Line = {
	Text: string,
	RequiresAlive: boolean, -- a tecla não age com o jogador morto
}

-- Teclas exibidas com um nome diferente do KeyCode
local KEY_NAMES: { [Enum.KeyCode]: string } = {
	[Enum.KeyCode.LeftShift] = "Shift",
}

local function createLine(key: Enum.KeyCode, action: string, requiresAlive: boolean): Line
	local keyName = KEY_NAMES[key] or key.Name

	return table.freeze({ Text = `[{keyName}] {action}`, RequiresAlive = requiresAlive })
end

-- De cima para baixo
local LINES: { Line } = {
	createLine(LoadoutConfig.ToggleKey, "Loadout", false),
	createLine(MovementConfig.SprintKeys[1], "Sprint", true),
	createLine(SettingsConfig.Menu.ToggleKey, "Settings", false),
}

return table.freeze({
	Lines = table.freeze(LINES),

	Width = 160,
	LineHeight = 22,
	TextSize = 18,
	StrokeThickness = 1.5,
	MarginRight = 12,

	Font = SettingsConfig.Menu.Font,
	TextColor = SettingsConfig.Menu.TextColor,
	StrokeColor = SettingsConfig.Menu.BorderColor,
})
